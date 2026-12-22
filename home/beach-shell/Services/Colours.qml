pragma Singleton
// Colours that don't come from assets/palettes. Two extra profiles:
//   "custom"     the ones picked in the settings ("colors" in config.json)
//   "wallpaper"  taken from the wallpaper, again each time it changes
// The full palette (hover, borders, terminal...) is worked out from 5 colours
// and written to Theme.generated, which the lock screen and the apps read too.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Singleton {
    id: root

    readonly property bool active: Theme.isGenerated
    readonly property var base: Theme.profile === "wallpaper" ? fromWallpaper(quantizer.colors) : custom
    // what "custom" holds: missing colours are the plasbeach ones
    readonly property var custom: Object.assign({
        primary: "#9d5cff",
        secondary: "#6a2bff",
        tertiary: "#d936ff",
        background: "#0b0616",
        text: "#ece8f4"
    }, Config.data.colors)

    onBaseChanged: save.restart()
    onActiveChanged: save.restart()

    // First time on "custom": start from the colours on screen
    function useCustom() {
        if (!Object.keys(Config.data.colors).length)
            Config.set("colors", {
                primary: String(Theme.primary),
                secondary: String(Theme.secondary),
                tertiary: String(Theme.tertiary),
                background: String(Theme.surface),
                text: String(Theme.text)
            });
        Config.set("profile", "custom");
    }

    ColorQuantizer {
        id: quantizer
        source: Theme.profile === "wallpaper" && Config.wallpaper ? "file://" + encodeURI(Config.wallpaper) : ""
        depth: 5 // 32 colours
        rescaleSize: 128
    }

    FileView {
        id: file
        path: Theme.generated
        printErrors: false
    }
    Timer {
        id: save
        interval: 30
        onTriggered: {
            if (root.active && root.base)
                file.setText(JSON.stringify({ version: 2, base: Theme.profile, dark: root.full(root.base) }, null, 2) + "\n");
        }
    }

    // ── Colour helpers ──────────────────────────────────────────────────
    function rgb(c) {
        return Qt.color(c);
    }
    function mix(a, b, t) {
        const x = rgb(a), y = rgb(b);
        return String(Qt.rgba(x.r + (y.r - x.r) * t, x.g + (y.g - x.g) * t, x.b + (y.b - x.b) * t, 1));
    }
    function luminance(c) {
        const x = rgb(c);
        const f = v => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        return 0.2126 * f(x.r) + 0.7152 * f(x.g) + 0.0722 * f(x.b);
    }
    function contrast(a, b) {
        const x = luminance(a), y = luminance(b);
        return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
    }
    // Text on top of c
    function on(c, background) {
        return contrast(c, "#ffffff") >= 4.5 || contrast(c, "#ffffff") >= contrast(c, background) ? "#ffffff" : background;
    }
    // c moved towards the text colour until it can be read on the background
    function readable(c, b, min) {
        let out = c;
        for (let i = 1; i <= 10 && contrast(out, b.background) < min; i++)
            out = mix(c, b.text, i / 10);
        return out;
    }

    function full(b) {
        const dark = luminance(b.background) < 0.2;
        const tint = mix(b.background, b.primary, 0.4);
        const dim = mix(b.text, tint, 0.35);
        const error = dark ? "#f87171" : "#c0262d";
        const container = mix(b.background, tint, 0.28);
        const outline = mix(b.background, mix(b.primary, b.text, 0.3), 0.3);
        const ansi = {
            black: container,
            red: dark ? "#ff2e7e" : "#c2185b",
            green: readable(b.primary, b, 4.5),
            yellow: readable(mix(b.tertiary, b.text, 0.25), b, 4.5),
            blue: readable(mix(b.tertiary, b.text, 0.35), b, 6),
            magenta: readable(b.tertiary, b, 4.5),
            cyan: readable(mix(b.primary, b.text, 0.35), b, 6),
            white: mix(b.text, b.background, 0.15)
        };
        const bright = {};
        for (const k in ansi)
            bright[k] = mix(ansi[k], b.text, 0.25);
        bright.black = mix(b.background, b.text, 0.45);
        bright.white = b.text;
        return {
            primary: b.primary,
            on_primary: on(b.primary, b.background),
            secondary: b.secondary,
            on_secondary: on(b.secondary, b.background),
            tertiary: b.tertiary,
            on_tertiary: on(b.tertiary, b.background),
            error: error,
            on_error: on(error, b.background),
            surface: b.background,
            on_surface: b.text,
            surface_container: container,
            on_surface_variant: dim,
            outline_variant: outline,
            hover: mix(b.background, tint, 0.55),
            on_hover: mix(b.primary, b.text, 0.6),
            terminal: {
                background: b.background,
                foreground: b.text,
                cursor: b.primary,
                cursor_text: on(b.primary, b.background),
                selection_bg: outline,
                selection_fg: b.text,
                normal: ansi,
                bright: bright
            }
        };
    }

    // ── From the wallpaper ──────────────────────────────────────────────
    function fromWallpaper(colors) {
        if (!colors.length)
            return Config.wallpaper ? null : custom;
        const distance = (a, b) => Math.min(Math.abs(a - b), 1 - Math.abs(a - b));
        // the liveliest colours first; almost black or white ones don't count
        const lively = Array.from(colors).filter(c => c.hslHue >= 0).map(c => ({
            hue: c.hslHue,
            score: c.hsvSaturation * Math.sqrt(c.hsvValue) * (1 - Math.max(0, c.hslLightness - 0.7) * 2)
        })).sort((a, b) => b.score - a.score);
        const main = lively[0] ?? { hue: 0, score: 0 };
        const grey = main.score < 0.12; // black and white picture
        const others = lively.filter(c => c.score > main.score * 0.35);
        const second = others.find(c => distance(c.hue, main.hue) > 0.05);
        const third = second && others.find(c => distance(c.hue, main.hue) > 0.05 && distance(c.hue, second.hue) > 0.05);
        const h2 = second?.hue ?? main.hue;
        const h3 = third?.hue ?? (main.hue + 0.1) % 1;
        const s = v => grey ? 0 : v;
        const b = {
            background: String(Qt.hsla(main.hue, s(0.55), 0.055, 1)),
            text: String(Qt.hsla(main.hue, s(0.4), 0.93, 1))
        };
        b.primary = readable(String(Qt.hsla(main.hue, s(1), 0.66, 1)), b, 5);
        b.secondary = String(Qt.hsla(h2, s(0.85), 0.45, 1));
        b.tertiary = readable(String(Qt.hsla(h3, s(1), 0.62, 1)), b, 5);
        return b;
    }
}
