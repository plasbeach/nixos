pragma Singleton
// Keyboard layout, from Hyprland.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root
    property string full: ""
    // "French (Switzerland)" -> "fr", "English (US)" -> "us"
    readonly property string short: /\(US/.test(full) ? "us" : /Swi/.test(full) ? "ch" : full.slice(0, 2).toLowerCase()

    function next() {
        Quickshell.execDetached(["hyprctl", "switchxkblayout", "current", "next"]);
    }

    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (e.name === "activelayout")
                root.full = e.data.slice(e.data.indexOf(",") + 1);
        }
    }
    Process {
        running: true
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const all = JSON.parse(text).keyboards;
                    root.full = (all.find(k => k.main) ?? all[0]).active_keymap;
                } catch (e) {}
            }
        }
    }
}
