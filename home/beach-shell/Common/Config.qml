pragma Singleton
// Settings: config.json (the defaults, in this folder) with your own
// ~/.config/beach-shell/config.json on top. Both are watched: save the file and
// the shell updates straight away. The Settings panel writes to the second one.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string userFile: `${Quickshell.env("XDG_CONFIG_HOME") || home + "/.config"}/beach-shell/config.json`

    property var defaults: ({})
    property var overrides: ({})
    readonly property var data: merge(defaults, overrides)
    property string error: ""

    // Set by the `beach` command (home/beach-shell.nix)
    readonly property string logo: Quickshell.env("BEACH_LOGO") || ""
    readonly property string logoSmall: Quickshell.env("BEACH_LOGO_SMALL") || ""
    readonly property string avatar: Quickshell.env("BEACH_AVATAR") || ""
    readonly property string defaultWallpaper: Quickshell.env("BEACH_WALLPAPER") || ""
    readonly property string palettes: Quickshell.env("BEACH_PALETTES") || Quickshell.shellPath("../../assets/palettes")
    readonly property string emoji: Quickshell.env("BEACH_EMOJI") || ""

    // Your user picture: its own setting, or else your own image of the bar
    readonly property string picture: expand(data.user.picture || data.widgets["control-center"].image)

    readonly property string wallpaper: expand(data.wallpaper.path) || defaultWallpaper
    // The zoomable fractal instead of the picture. wallpaper.mode: "picture",
    // "fractal", or empty for what this setup starts with
    readonly property bool fractal: data.wallpaper.mode ? data.wallpaper.mode === "fractal" : !!Quickshell.env("BEACH_FRACTAL")

    function expand(path) {
        return path ? path.replace(/^~(?=\/|$)/, home) : "";
    }

    function isObject(v) {
        return v !== null && typeof v === "object" && !Array.isArray(v);
    }

    function merge(a, b) {
        const out = Object.assign({}, a);
        for (const k in b)
            out[k] = isObject(a[k]) && isObject(b[k]) ? merge(a[k], b[k]) : b[k];
        return out;
    }

    // Config.set("bar.height", 36); undefined goes back to the default
    function set(key, value) {
        const next = JSON.parse(JSON.stringify(overrides));
        const path = key.split(".");
        const last = path.pop();
        let o = next;
        for (const p of path) {
            if (!isObject(o[p]))
                o[p] = {};
            o = o[p];
        }
        if (value === undefined)
            delete o[last];
        else
            o[last] = value;
        save(next);
    }

    function usePicture(path) {
        set("wallpaper", Object.assign({}, overrides.wallpaper, { mode: "picture", path: path }));
    }

    // One of the kinds of Panels/Fractal.qml, or as it was last
    function useFractal(kind) {
        set("wallpaper", Object.assign({}, overrides.wallpaper, { mode: "fractal" }, kind ? { fractal: kind } : {}));
    }

    function save(next) {
        overrides = next;
        user.setText(JSON.stringify(next, null, 2) + "\n");
    }

    function reset() {
        save({});
    }

    function parse(text, fallback) {
        try {
            const v = JSON.parse(text);
            error = "";
            return isObject(v) ? v : fallback;
        } catch (e) {
            // keep the last good settings while the file is being edited
            error = String(e);
            console.warn("config:", error);
            return fallback;
        }
    }

    FileView {
        id: base
        path: Quickshell.shellPath("config.json")
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.defaults = root.parse(text(), root.defaults)
    }

    FileView {
        id: user
        path: root.userFile
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.overrides = root.parse(text(), root.overrides)
        // the file has to exist to be watched
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                root.save({});
        }
        onSaved: reload()
    }

    Component.onCompleted: {
        defaults = parse(base.text(), {});
        if (user.text())
            overrides = parse(user.text(), {});
    }
}
