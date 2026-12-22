pragma Singleton
// Calendars and to-dos, read and changed by scripts/agenda.py. Accounts are
// added in the calendar panel (Panels/pages/AccountsPage.qml).
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Singleton {
    id: root

    property var accounts: [] // { id, kind, name, error?, signIn? }
    property var calendars: [] // { id, name, account }
    property var events: [] // { title, start, end, allDay, location, calendar }, times in ms
    property var todos: [] // { ref, title, due, timed, tag, account }
    property var lists: [] // where to-dos can be added: { id, name, account }
    property var ticked: ({}) // done here, until the next reading
    property string problem: ""
    property date month: new Date() // the month that is loaded
    property real readAt: 0
    property string picked: "" // file chosen with pickFile()

    readonly property bool loading: reader.running
    readonly property bool working: worker.running || queue.length > 0
    readonly property string endotitre: Quickshell.env("BEACH_ENDOTITRE") || ""
    readonly property var open: todos.filter(t => !isTicked(t))
    readonly property var byDay: {
        const days = {};
        for (const e of events) {
            const d = new Date(e.start);
            d.setHours(0, 0, 0, 0);
            do {
                const k = key(d);
                days[k] = (days[k] ?? []).concat([e]);
                d.setDate(d.getDate() + 1);
            } while (d.getTime() < e.end);
        }
        return days;
    }
    readonly property var shades: [Theme.primary, Theme.tertiary, Theme.secondary, Theme.hoverText, Qt.tint(Theme.primary, Theme.alpha(Theme.tertiary, 0.5)), Theme.dim]

    property var queue: []
    property var job: null
    property bool stale: false

    function key(date) {
        return Qt.formatDate(date, "yyyy-MM-dd");
    }

    function shade(calendar) {
        return shades[Math.max(0, calendars.findIndex(c => c.id === calendar)) % shades.length];
    }

    function next(now) {
        return events.filter(e => !e.allDay && e.end > now).sort((a, b) => a.start - b.start)[0] ?? null;
    }

    function dueText(todo, now) {
        if (todo.due === null)
            return "";
        const due = new Date(todo.due), today = new Date(now);
        const days = Math.round((new Date(due).setHours(0, 0, 0, 0) - today.setHours(0, 0, 0, 0)) / 86400000);
        const en = Qt.locale("en_US");
        const day = days === 0 ? "today" : days === 1 ? "tomorrow" : days === -1 ? "yesterday" : en.toString(due, days > 1 && days < 7 ? "dddd" : "d MMM");
        return todo.timed ? `${day} ${en.toString(due, "HH:mm")}` : day;
    }

    function isLate(todo, now) {
        if (todo.due === null)
            return false;
        return todo.timed ? todo.due < now : todo.due < new Date(now).setHours(0, 0, 0, 0);
    }

    // ---- reading

    function cached() {
        reader.exec(["beach-agenda", script, "cached"]);
        stale = true; // then the real thing
    }

    // The weeks around `date`'s month, and the coming days for the bar
    function load(date) {
        month = date ?? month;
        if (reader.running) {
            stale = true;
            return;
        }
        const now = new Date();
        let from = new Date(month.getFullYear(), month.getMonth(), -6);
        let to = new Date(month.getFullYear(), month.getMonth() + 1, 15);
        const first = new Date(Math.min(from, now)), last = new Date(Math.max(to, now.getTime() + 8 * 86400000));
        if (last - first < 380 * 86400000) {
            from = first;
            to = last;
        }
        reader.exec(["beach-agenda", script, "fetch", key(from), key(to)]);
    }

    function take(text) {
        let got;
        try {
            got = JSON.parse(text);
        } catch (e) {
            got = { error: "The calendars can't be read, `beach log` has the details." };
        }
        problem = got.error ?? "";
        if (got.error)
            return;
        calendars = got.calendars;
        events = got.events;
        todos = got.todos;
        lists = got.lists;
        accounts = got.accounts;
        const kept = {};
        for (const t of todos)
            if (isTicked(t))
                kept[tickKey(t)] = true;
        ticked = kept;
        readAt = Date.now();
    }

    // ---- changing

    // done(error) is called with "" when it worked
    function run(command, form, done) {
        queue = queue.concat([{ command, form, done }]);
        nextJob();
    }

    function nextJob() {
        if (job || worker.running || queue.length === 0)
            return;
        job = queue[0];
        queue = queue.slice(1);
        worker.exec(["beach-agenda", script, job.command]);
    }

    function finished(text) {
        const j = job;
        let error;
        try {
            error = JSON.parse(text).error ?? "";
        } catch (e) {
            error = "That didn't work, `beach log` has the details.";
        }
        job = null;
        if (j.done)
            j.done(error);
        else
            problem = error;
        // a ticked to-do stays in sight until the panel is opened again
        if (j.command !== "todo-set")
            load();
        Qt.callLater(nextJob);
    }

    // a repeating to-do comes back with the same ref and a new date
    function tickKey(todo) {
        return `${todo.account} ${todo.ref} ${todo.due}`;
    }

    function isTicked(todo) {
        return ticked[tickKey(todo)] ?? false;
    }

    function mark(todo, done) {
        const t = Object.assign({}, ticked);
        if (done)
            t[tickKey(todo)] = true;
        else
            delete t[tickKey(todo)];
        ticked = t;
    }

    function tick(todo) {
        const done = !isTicked(todo);
        mark(todo, done);
        run("todo-set", { account: todo.account, ref: todo.ref, done }, error => {
            problem = error;
            if (error)
                mark(todo, !done);
        });
    }

    function addTodo(title, list, day) {
        run("todo-add", { title, account: list.account, list: list.id, due: day ? key(day) : null });
    }

    function removeTodo(todo) {
        run("todo-remove", { account: todo.account, ref: todo.ref });
    }

    // The panel is in front of everything: close it for the file chooser
    function pickFile() {
        Ui.close();
        chooser.running = true;
    }

    readonly property string script: Quickshell.shellPath("scripts/agenda.py")

    Process {
        id: reader
        stdout: StdioCollector { id: readOut }
        onExited: {
            root.take(readOut.text);
            if (root.stale) {
                root.stale = false;
                root.load();
            }
        }
    }
    Process {
        id: worker
        stdinEnabled: true // secrets never go on the command line
        onStarted: write(JSON.stringify(root.job.form) + "\n")
        stdout: StdioCollector { id: workOut }
        onExited: root.finished(workOut.text)
    }
    Process {
        id: chooser
        command: ["zenity", "--file-selection", "--title=Calendar file", "--file-filter=Calendars | *.ics", "--file-filter=All files | *"]
        stdout: StdioCollector { id: chosen }
        onExited: {
            root.picked = chosen.text.trim();
            Ui.open("calendar", "accounts");
        }
    }
    Timer {
        interval: 10 * 60000
        running: true
        repeat: true
        onTriggered: root.load()
    }
}
