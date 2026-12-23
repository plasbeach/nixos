pragma Singleton
// Colours of the active profile (assets/palettes/<profile>.json, or the ones
// Services/Colours.qml writes for "custom" and "wallpaper") and sizes.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var p: ({})
    property var profiles: []

    readonly property color primary: p.primary ?? "#9d5cff"
    readonly property color primaryText: p.on_primary ?? "#0b0616"
    readonly property color secondary: p.secondary ?? "#6a2bff"
    readonly property color tertiary: p.tertiary ?? "#d936ff"
    readonly property color error: p.error ?? "#f87171"
    readonly property color surface: p.surface ?? "#0b0616"
    readonly property color text: p.on_surface ?? "#ece8f4"
    readonly property color container: p.surface_container ?? "#1a1230"
    readonly property color dim: p.on_surface_variant ?? "#a99cc9"
    readonly property color outline: p.outline_variant ?? "#3d2f63"
    readonly property color hover: p.hover ?? "#2a1d4a"
    readonly property color hoverText: p.on_hover ?? "#d4c2ff"

    // for the fractal wallpaper: background, three with the main one in the middle, light
    readonly property list<color> fractal: [surface, secondary, primary, tertiary, text]

    readonly property string font: Config.data.font.family
    // for the terminals; empty: the one of home/terminal.nix
    readonly property string terminalFont: Config.data.font.terminal && font !== Config.defaults.font?.family ? font : ""
    readonly property string iconFont: "Material Symbols Sharp"
    readonly property int size: Config.data.font.size
    readonly property int radius: Config.data.look.radius
    readonly property int border: Config.data.look.border
    readonly property int anim: Config.data.look.animations

    readonly property string profile: Config.data.profile
    readonly property bool isGenerated: profile === "custom" || profile === "wallpaper"
    readonly property string generated: `${Quickshell.env("XDG_STATE_HOME") || Config.home + "/.local/state"}/beach-shell/palette.json`
    readonly property string file: isGenerated ? generated : `${Config.palettes}/${profile}.json`

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    FileView {
        path: root.file
        blockLoading: true
        printErrors: !root.isGenerated // not written yet the first time
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.p = JSON.parse(text()).dark;
            } catch (e) {
                console.warn("palette:", e);
            }
        }
    }

    Process {
        running: true
        command: ["ls", Config.palettes]
        stdout: StdioCollector {
            onStreamFinished: root.profiles = text.split("\n").filter(f => f.endsWith(".json")).map(f => f.slice(0, -5))
        }
    }
}
