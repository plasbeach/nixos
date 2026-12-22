#!/usr/bin/env python3
"""Calendars and to-dos for the calendar panel (Services/Agenda.qml).

  agenda.py cached                 what the last fetch returned, instantly
  agenda.py fetch START END        events between two days (YYYY-MM-DD) + to-dos
  agenda.py add | remove           accounts, details as JSON on stdin
  agenda.py todo-add | todo-set | todo-remove

Prints JSON; {"error": "..."} when something failed. Kinds of account:

  ics        a calendar link (Google, Outlook, school...) or an .ics file, read-only
  caldav     Nextcloud, iCloud, Infomaniak...: calendars and task lists
  endotitre  the calendar + to-do app of plasbea.ch
  local      a to-do list on this computer, used when no account has one

The list of accounts is in ~/.local/share/beach-shell/accounts.json. Passwords,
sessions and links (a private link is a password too) are in the keyring.
"""

import concurrent.futures
import datetime as dt
import json
import os
import pathlib
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid

HOME = pathlib.Path.home()
DATA = pathlib.Path(os.environ.get("XDG_DATA_HOME") or HOME / ".local/share") / "beach-shell"
CACHE = pathlib.Path(os.environ.get("XDG_CACHE_HOME") or HOME / ".cache") / "beach-shell/agenda"
ACCOUNTS = DATA / "accounts.json"
LOCAL_TODOS = DATA / "todos.json"
MAX_BYTES = 15 * 1024 * 1024
LINK_TTL = 15 * 60  # calendar links are downloaded again after this long


class Problem(Exception):
    """An error with a message made for the user."""


class SignInAgain(Problem):
    pass


# ---- files and secrets


def read_json(path, fallback):
    try:
        return json.loads(path.read_text())
    except (OSError, ValueError):
        return fallback


def write_private(path, text):
    path.parent.mkdir(parents=True, exist_ok=True, mode=0o700)
    tmp = path.with_name(f".{path.name}.{os.getpid()}")
    with open(os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), "w") as f:
        f.write(text)
    tmp.replace(path)


def accounts():
    return read_json(ACCOUNTS, [])


def secret_tool(action, account_id, *options, text=None):
    try:
        return subprocess.run(
            ["secret-tool", action, *options, "app", "beach-shell", "account", account_id],
            input=text, capture_output=True, text=True, timeout=60,
        )
    except (OSError, subprocess.TimeoutExpired) as e:
        raise Problem("The keyring doesn't answer.") from e


def save_secret(account, value):
    r = secret_tool("store", account["id"], f"--label=beach-shell: {account['name']}", text=value)
    if r.returncode:
        raise Problem(f"The keyring refused to save it. {r.stderr.strip()}")


def secret(account):
    r = secret_tool("lookup", account["id"])
    if r.returncode or not r.stdout:
        raise SignInAgain("Not in the keyring any more, add it again.")
    return r.stdout


# ---- dates: the shell gets milliseconds, all-day ones at local midnight


def ms(value):
    if not isinstance(value, dt.datetime):
        value = dt.datetime(value.year, value.month, value.day)
    return int(value.timestamp() * 1000)  # no time zone = local time


def is_day(value):
    return not isinstance(value, dt.datetime)


def make_event(calendar, title, start, end, location=""):
    all_day = is_day(start)
    return {
        "calendar": calendar,
        "title": title or "(no title)",
        "start": ms(start),
        "end": max(ms(end), ms(start)),  # not included in the event
        "allDay": all_day,
        "location": location or "",
    }


def make_todo(ref, title, due=None, tag=""):
    """`ref` is what todo-set and todo-remove need to find it again."""
    timed = due is not None and not is_day(due)
    return {"ref": ref, "title": title, "due": None if due is None else ms(due), "timed": timed, "tag": tag}


def expand(ics, calendar, start, end):
    """Events of an iCalendar text between two days, repeating ones included."""
    import icalendar
    import recurring_ical_events

    out = []
    for cal in icalendar.Calendar.from_ical(ics, multiple=True):
        for e in recurring_ical_events.of(cal, skip_bad_series=True).between(start, end):
            first = e["DTSTART"].dt
            last = e["DTEND"].dt if "DTEND" in e else first + e["DURATION"].dt if "DURATION" in e else first
            if is_day(first) and last <= first:
                last = first + dt.timedelta(days=1)
            out.append(make_event(calendar, str(e.get("SUMMARY", "")), first, last, str(e.get("LOCATION", ""))))
    return out


# ---- http


def request(url, method="GET", body=None, headers=None):
    req = urllib.request.Request(url, method=method, headers={"User-Agent": "beach-shell", **(headers or {})})
    if body is not None:
        req.data = json.dumps(body).encode()
        req.add_header("Content-Type", "application/json")
    try:
        r = urllib.request.urlopen(req, timeout=20)
    except urllib.error.HTTPError:
        raise
    except (OSError, ValueError) as e:
        raise Problem(f"{urllib.parse.urlsplit(url).hostname or 'The server'} doesn't answer.") from e
    with r:
        data = r.read(MAX_BYTES + 1)
        if len(data) > MAX_BYTES:
            raise Problem("Too big (15 MB max).")
        return data, r.headers


# ---- calendar links and .ics files


class Ics:
    def __init__(self, account):
        self.account = account

    @staticmethod
    def add(account, form):
        url = form["url"].strip()
        for scheme in ("webcals://", "webcal://"):
            if url.lower().startswith(scheme):
                url = "https://" + url[len(scheme):]
        if not url.startswith(("https://", "http://")):
            path = pathlib.Path(url.removeprefix("file://")).expanduser()
            if not path.is_file():
                raise Problem("Not a link (https://, webcal://) or an .ics file.")
            url = str(path.resolve())
        text = Ics.load(url)
        name = next((l[13:].strip() for l in text.splitlines() if l.upper().startswith("X-WR-CALNAME:")), "")
        host = urllib.parse.urlsplit(url).hostname
        account["name"] = account["name"] or name or host or pathlib.Path(url).stem
        return url

    @staticmethod
    def load(url):
        if url.startswith("/"):
            try:
                text = pathlib.Path(url).read_text(errors="replace")
            except OSError as e:
                raise Problem(f"{url} can't be read.") from e
        else:
            try:
                text = request(url)[0].decode(errors="replace")
            except urllib.error.HTTPError as e:
                if e.code in (401, 403):
                    raise Problem("This calendar is private. For Google, use the \"Secret address in iCal format\".") from e
                raise Problem(f"The link answered {e.code}, copy it again from your calendar.") from e
        if "BEGIN:VCALENDAR" not in text:
            raise Problem("This isn't a calendar (.ics).")
        return text

    def fetch(self, start, end):
        copy = CACHE / f"{self.account['id']}.ics"
        if copy.exists() and time.time() - copy.stat().st_mtime < LINK_TTL:
            text = copy.read_text()
        else:
            url = secret(self.account)
            text = self.load(url)
            if not url.startswith("/"):
                write_private(copy, text)
        cal = self.account["id"]
        return {"calendars": [{"id": cal, "name": self.account["name"]}], "events": expand(text, cal, start, end)}


# ---- CalDAV


class CalDav:
    def __init__(self, account, password=None):
        import caldav

        self.account = account
        self.client = caldav.DAVClient(
            url=account["url"], username=account["user"], password=password or secret(account),
            timeout=20, enable_rfc6764=False,
        )

    @staticmethod
    def add(account, form):
        import caldav.lib.error as errors

        url = form["url"].strip().rstrip("/")
        if "://" not in url:
            url = "https://" + url
        account["user"] = form["user"].strip()
        refused = None
        # Nextcloud: the address you open in the browser is enough
        for candidate in (url + "/", url + "/remote.php/dav/"):
            account["url"] = candidate
            try:
                found = CalDav(account, form["password"]).calendars()
            except errors.AuthorizationError as e:
                refused = e  # some servers also say this about a wrong address
                continue
            except Exception:  # not a CalDAV address: try the next one
                continue
            if found:
                account["name"] = account["name"] or urllib.parse.urlsplit(url).hostname
                return form["password"]
        if refused:
            raise Problem("Wrong user name or password. With two-factor login, create an app password.")
        raise Problem("No calendar found at this address.")

    def calendars(self):
        """[(calendar, name, kinds)] where kinds has VEVENT and/or VTODO"""
        out = []
        for c in self.client.principal().calendars():
            try:
                kinds = c.get_supported_components()
            except Exception:
                kinds = ["VEVENT"]
            out.append((c, c.get_display_name() or "Calendar", kinds))
        return out

    def fetch(self, start, end):
        import caldav.lib.error as errors

        out = {"calendars": [], "events": [], "todos": [], "lists": []}
        try:
            for c, name, kinds in self.calendars():
                cal = str(c.url)
                if "VEVENT" in kinds:
                    out["calendars"].append({"id": cal, "name": name})
                    found = c.search(event=True, start=self.day(start), end=self.day(end), expand=False)
                    for o in found:
                        out["events"] += expand(o.data, cal, start, end)
                if "VTODO" in kinds:
                    todos = [self.todo(o, name) for o in c.search(todo=True, include_completed=False)]
                    # calendars often accept tasks without anyone using them for that
                    out["lists"].append({"id": cal, "name": name, "used": bool(todos) or "VEVENT" not in kinds})
                    out["todos"] += todos
        except errors.AuthorizationError as e:
            raise SignInAgain("The password is refused, add it again.") from e
        return out

    @staticmethod
    def day(d):
        return dt.datetime(d.year, d.month, d.day).astimezone()

    def todo(self, o, name):
        c = o.icalendar_component
        due = c["DUE"].dt if "DUE" in c else None
        return make_todo(str(o.url), str(c.get("SUMMARY", "(no title)")), due, name)

    def find(self, url):
        import caldav

        parent = self.client.calendar(url=url.rsplit("/", 1)[0] + "/")
        o = caldav.Todo(self.client, url=url, parent=parent)
        o.load()
        return o

    def todo_add(self, title, due, where):
        c = next((c for c, _, _ in self.calendars() if str(c.url) == where), None)
        if c is None:
            raise Problem("This list doesn't exist any more.")
        c.add_todo(summary=title, **({"due": due} if due else {}))

    def todo_set(self, url, done):
        o = self.find(url)
        if done:
            o.complete(handle_rrule="RRULE" in o.icalendar_component)
        else:
            o.uncomplete()

    def todo_remove(self, url):
        self.find(url).delete()


# ---- Endotitre: signs in like its login page (password + authenticator code)
# and keeps the "remember this device" session, never the password.


class Endotitre:
    COOKIE = "__Host-plasbeach_auth"

    def __init__(self, account):
        self.account = account
        self.token = secret(account)

    @staticmethod
    def add(account, form):
        server = form["url"].rstrip("/")
        account.update(url=server, user=form["user"].strip(), name=account["name"] or "Endotitre")

        def post(path, body, token=None):
            headers = {"Origin": server}
            if token:
                headers["Cookie"] = f"{Endotitre.COOKIE}={token}"
            try:
                data, answer = request(f"{server}/auth/api/{path}", "POST", body, headers)
            except urllib.error.HTTPError as e:
                raise Problem(Endotitre.message(e)) from e
            for line in answer.get_all("Set-Cookie") or []:
                name, _, value = line.split(";")[0].partition("=")
                if name == Endotitre.COOKIE:
                    return json.loads(data), value
            raise Problem("The server didn't open a session.")

        step, token = post("login", {"username": account["user"], "password": form["password"], "remember": True})
        if step.get("next") != "code":
            raise Problem(f"Set up your authenticator app first, on {server}/login")
        return post("code", {"code": form.get("code", "").strip()}, token)[1]

    @staticmethod
    def message(e):
        try:
            return json.loads(e.read())["error"]
        except (ValueError, KeyError, TypeError):
            return f"The server answered {e.code}."

    def api(self, path, method="GET", body=None):
        url = f"{self.account['url']}/endotitre/api/{path}"
        try:
            data, _ = request(url, method, body, {"Cookie": f"{self.COOKIE}={self.token}"})
        except urllib.error.HTTPError as e:
            if e.code == 401:
                raise SignInAgain("Signed out, sign in again.") from e
            raise Problem(self.message(e)) from e
        return json.loads(data) if data else None

    @staticmethod
    def time(text, all_day=False):
        t = dt.datetime.fromisoformat(text)
        return t.date() if all_day else t

    def fetch(self, start, end):
        query = urllib.parse.urlencode({"start": CalDav.day(start).isoformat(), "end": CalDav.day(end).isoformat()})
        me = self.account["id"]
        events = self.api(f"events?{query}")["events"]
        todos = []
        for t in self.api("todos")["todos"]:
            if t["done"]:
                continue
            due = self.time(t["dueAt"]).astimezone() if t.get("dueAt") else None
            if due and (due.hour, due.minute) == (23, 59):  # how it writes "that day"
                due = due.date()
            todos.append(make_todo(t["id"], t["title"], due, (t.get("tags") or [""])[0]))
        return {
            "calendars": [{"id": c["id"], "name": c["name"]} for c in self.api("calendars")["calendars"]],
            "events": [
                make_event(
                    e["calendarId"], e["title"], self.time(e["start"], e.get("allDay")),
                    self.time(e["end"], e.get("allDay")), e.get("location"),
                )
                for e in events
            ],
            "todos": todos,
            "lists": [{"id": me, "name": self.account["name"], "used": True}],
        }

    def todo_add(self, title, due, where):
        body = {"title": title}
        if due:
            body["dueAt"] = dt.datetime(due.year, due.month, due.day, 23, 59).astimezone().isoformat()
        self.api("todos", "POST", body)

    def todo_set(self, ref, done):
        self.api(f"todos/{urllib.parse.quote(ref, safe='')}", "PATCH", {"done": done})

    def todo_remove(self, ref):
        self.api(f"todos/{urllib.parse.quote(ref, safe='')}", "DELETE")


# ---- to-dos on this computer


class Local:
    ACCOUNT = {"id": "local", "kind": "local", "name": "This computer"}

    def __init__(self, account=None):
        self.todos = read_json(LOCAL_TODOS, [])

    def fetch(self, start, end):
        todos = [
            make_todo(t["id"], t["title"], dt.date.fromisoformat(t["due"]) if t["due"] else None)
            for t in self.todos
            if not t["done"]
        ]
        return {"todos": todos, "lists": [{"id": "local", "name": self.ACCOUNT["name"], "used": bool(todos)}]}

    def save(self):
        write_private(LOCAL_TODOS, json.dumps(self.todos, indent=2, ensure_ascii=False))

    def todo_add(self, title, due, where):
        self.todos.append({"id": uuid.uuid4().hex, "title": title, "due": due and due.isoformat(), "done": False})
        self.save()

    def todo_set(self, ref, done):
        for t in self.todos:
            if t["id"] == ref:
                t["done"] = done
        self.save()

    def todo_remove(self, ref):
        self.todos = [t for t in self.todos if t["id"] != ref]
        self.save()


KINDS = {"ics": Ics, "caldav": CalDav, "endotitre": Endotitre, "local": Local}


# ---- commands


def fetch_account(account, start, end):
    """What an account has; its last copy and an error when it can't be reached."""
    copy = CACHE / f"{account['id']}.json"
    status = {k: account.get(k, "") for k in ("id", "kind", "name", "url", "user")}
    try:
        got = KINDS[account["kind"]](account).fetch(start, end)
        write_private(copy, json.dumps(got))
    except Exception as e:
        got = read_json(copy, {})
        status["error"] = str(e) if isinstance(e, Problem) else "Can't be reached."
        status["signIn"] = isinstance(e, SignInAgain)
        if not isinstance(e, Problem):
            print(f"{account['name']}: {type(e).__name__}: {e}", file=sys.stderr)
    return status, got


def cached_account(account):
    status = {k: account.get(k, "") for k in ("id", "kind", "name", "url", "user")}
    return status, read_json(CACHE / f"{account['id']}.json", {})


def together(results):
    out = {"accounts": [], "calendars": [], "events": [], "todos": [], "lists": []}
    for status, got in results:
        if status["kind"] != "local":
            out["accounts"].append(status)
        for key in ("calendars", "events", "todos", "lists"):
            out[key] += [{**x, "account": status["id"]} for x in got.get(key, [])]
    # this computer's list is only shown when it is the one in use
    if any(l["used"] for l in out["lists"] if l["account"] != "local"):
        out["lists"] = [l for l in out["lists"] if l["account"] != "local" or l["used"]]
    out["lists"].sort(key=lambda l: (not l["used"], l["account"] == "local"))
    out["events"].sort(key=lambda e: (not e["allDay"], e["start"], e["title"]))
    out["todos"].sort(key=lambda t: (t["due"] is None, t["due"] or 0))
    return out


def fetch(start, end):
    start, end = dt.date.fromisoformat(start), dt.date.fromisoformat(end)
    everything = [*accounts(), Local.ACCOUNT]
    with concurrent.futures.ThreadPoolExecutor(8) as pool:
        return together(pool.map(lambda a: fetch_account(a, start, end), everything))


def add(form):
    kind = form["kind"]
    if kind not in ("ics", "caldav", "endotitre"):
        raise Problem("Unknown kind of account.")
    known = accounts()
    # signing in again keeps the account
    old = next((a for a in known if a["id"] == form.get("id")), None)
    account = {"id": old["id"] if old else uuid.uuid4().hex[:12], "kind": kind}
    account["name"] = form.get("name", "").strip() or (old or {}).get("name", "")
    save_secret(account, KINDS[kind].add(account, form))
    known = [account if a is old else a for a in known] if old else [*known, account]
    write_private(ACCOUNTS, json.dumps(known, indent=2))


def remove(form):
    secret_tool("clear", form["id"])
    write_private(ACCOUNTS, json.dumps([a for a in accounts() if a["id"] != form["id"]], indent=2))
    for copy in CACHE.glob(f"{form['id']}.*"):
        copy.unlink()


def owner(form):
    account = next((a for a in [*accounts(), Local.ACCOUNT] if a["id"] == form["account"]), None)
    if account is None:
        raise Problem("This account was removed.")
    return KINDS[account["kind"]](account)


def todo_add(form):
    due = dt.date.fromisoformat(form["due"]) if form.get("due") else None
    owner(form).todo_add(form["title"].strip(), due, form.get("list"))


COMMANDS = {
    "add": add,
    "remove": remove,
    "todo-add": todo_add,
    "todo-set": lambda form: owner(form).todo_set(form["ref"], form["done"]),
    "todo-remove": lambda form: owner(form).todo_remove(form["ref"]),
}


def main():
    command, *args = sys.argv[1:] or ["help"]
    try:
        if command == "fetch":
            out = fetch(*args)
        elif command == "cached":
            out = together(cached_account(a) for a in [*accounts(), Local.ACCOUNT])
        elif command in COMMANDS:
            # one line: the shell keeps stdin open
            out = COMMANDS[command](json.loads(sys.stdin.readline())) or {}
        else:
            sys.exit(__doc__)
    except Problem as e:
        out = {"error": str(e)}
    except Exception as e:
        print(f"{command}: {type(e).__name__}: {e}", file=sys.stderr)
        out = {"error": "That didn't work, `beach log` has the details."}
    print(json.dumps(out))


main()
