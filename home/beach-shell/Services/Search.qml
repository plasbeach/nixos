pragma Singleton
// What the launcher finds. A result: { title, icon | image, run() }, and
// `sub` for a small text on the right (apps show only their name)
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Singleton {
    id: root

    property var usage: ({}) // app id -> times launched
    property var emojis: []

    readonly property var modes: [
        { prefix: "/bm", icon: "bookmark", title: "Firefox bookmarks" },
        { prefix: "/emo", icon: "mood", title: "Emoji" },
        { prefix: ">", icon: "terminal", title: "Run a command" }
    ]

    // Letters of `q` in order inside `s`; word starts and runs score higher.
    function score(q, s) {
        if (!s)
            return 0;
        s = s.toLowerCase();
        const at = s.indexOf(q);
        if (at === 0)
            return 100 + 20 * q.length / s.length;
        if (at > 0)
            return (/[^a-z0-9]/.test(s[at - 1]) ? 80 : 60) + 10 * q.length / s.length;
        let pos = -1, run = 0, total = 0;
        for (const c of q) {
            const next = s.indexOf(c, pos + 1);
            if (next < 0)
                return 0;
            run = next === pos + 1 ? run + 1 : 0;
            total += 1 + run * 2 + (next === 0 || /[^a-z0-9]/.test(s[next - 1]) ? 3 : 0);
            pos = next;
        }
        return Math.min(50, 30 * total / (q.length * 4));
    }

    function apps(q) {
        const out = [];
        for (const app of DesktopEntries.applications.values) {
            if (app.noDisplay)
                continue;
            const s = q === "" ? 1 : Math.max(score(q, app.name), 0.7 * score(q, app.genericName), 0.6 * Math.max(0, ...Array.from(app.keywords ?? [], k => score(q, k))));
            if (s < (q === "" ? 1 : 12))
                continue;
            out.push({
                title: app.name,
                image: Quickshell.iconPath(app.icon, true),
                icon: "apps",
                score: s + Math.min(15, usage[app.id] ?? 0),
                run: () => launchApp(app)
            });
        }
        return out.sort((a, b) => b.score - a.score || a.title.localeCompare(b.title));
    }

    function launchApp(app) {
        const next = Object.assign({}, usage);
        next[app.id] = (next[app.id] ?? 0) + 1;
        usage = next;
        usageFile.setText(JSON.stringify(next));
        const command = Array.from(app.command);
        Ui.launch(app.runInTerminal ? ["kitty", "-e"].concat(command) : command);
    }

    function bookmarks(q, max) {
        const out = [];
        for (const b of Bookmarks.list) {
            const s = q === "" ? 1 : Math.max(score(q, b.title), 0.6 * score(q, b.url));
            if (s < (q === "" ? 1 : 20))
                continue;
            const host = b.url.replace(/^[a-z-]+:\/\/([^/]+).*/, "$1");
            out.push({
                title: b.title,
                sub: b.folder ? `${b.folder} / ${host}` : host,
                icon: "bookmark",
                score: s,
                run: () => Ui.launch(["xdg-open", b.url])
            });
        }
        return out.sort((a, b) => b.score - a.score).slice(0, max);
    }

    function emoji(q) {
        const out = [];
        for (const e of emojis) {
            if (q !== "" && !q.split(" ").every(w => e.name.includes(w)))
                continue;
            out.push({
                title: e.name,
                sub: "copy",
                glyph: e.char,
                run: () => Quickshell.execDetached(["wl-copy", e.char])
            });
            if (out.length >= 60)
                break;
        }
        return out;
    }

    function calc(q) {
        if (!/^[-+*/%^().,\d\s]+$/.test(q) || !/\d\s*[-+*/%^]/.test(q))
            return [];
        try {
            // only digits and operators can get here
            const v = new Function(`return (${q.replace(/,/g, ".").replace(/\^/g, "**")})`)();
            if (!isFinite(v))
                return [];
            const shown = String(Math.round(v * 1e10) / 1e10);
            return [{ title: shown, sub: "copy the result", icon: "calculate", run: () => Quickshell.execDetached(["wl-copy", shown]) }];
        } catch (e) {
            return [];
        }
    }

    function query(text) {
        const raw = text.trim(), q = raw.toLowerCase();
        if (q.startsWith("/bm"))
            return bookmarks(q.slice(3).trim(), 100);
        if (q.startsWith("/emo"))
            return emoji(q.slice(4).trim());
        if (q.startsWith(">")) {
            const command = raw.slice(1).trim();
            return command ? [{ title: command, sub: "run", icon: "terminal", run: () => Ui.sh(command) }] : [];
        }
        if (q.startsWith("/"))
            return modes.map(m => ({ title: m.title, sub: m.prefix, icon: m.icon, fill: m.prefix + " " }));

        let out = calc(q).concat(apps(q));
        if (q !== "") {
            out = out.concat(bookmarks(q, 6));
            const web = Config.data.launcher.webSearch;
            if (web)
                out.push({ title: raw, sub: "search the web", icon: "travel_explore", run: () => Ui.launch(["xdg-open", web.replace("%s", encodeURIComponent(raw))]) });
        }
        return out;
    }

    FileView {
        id: usageFile
        path: Quickshell.statePath("launcher.json")
        printErrors: false
        onLoaded: {
            try {
                root.usage = JSON.parse(text());
            } catch (e) {}
        }
    }

    // Unicode's own list: "1F600 ; fully-qualified # 😀 E1.0 grinning face"
    FileView {
        path: Config.emoji
        printErrors: false
        onLoaded: {
            const out = [];
            for (const line of text().split("\n")) {
                const m = line.match(/; fully-qualified\s+# (\S+) E[\d.]+ (.+)$/);
                if (m && !m[2].includes("skin tone"))
                    out.push({ char: m[1], name: m[2].toLowerCase() });
            }
            root.emojis = out;
        }
    }
}
