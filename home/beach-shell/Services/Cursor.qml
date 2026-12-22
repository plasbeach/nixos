pragma Singleton
// The mouse cursor: "cursor" in config.json, put in place by scripts/cursor.py.
// The plasbeach ones follow the colour profile.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Singleton {
    id: root

    readonly property string theme: Config.data.cursor.theme
    readonly property int size: Config.data.cursor.size
    property var themes: [] // [{ name, image }, ...] for the settings

    onThemeChanged: soon.restart()
    onSizeChanged: soon.restart()

    // Also looks for themes added since last time
    function refresh() {
        if (lister.running)
            lister.again = true;
        else
            lister.running = true;
    }

    // Colours just changed
    function recolour() {
        if (theme.startsWith("plasbeach-"))
            soon.restart();
        if (themes.length)
            refresh();
    }

    Timer {
        id: soon // once, after the last move of the slider
        interval: 200
        running: true // and when the shell starts
        onTriggered: {
            if (setter.running)
                restart();
            else
                setter.running = true;
        }
    }
    Process {
        id: setter
        command: ["beach-cursor", "set", root.theme, String(root.size), Theme.file]
        stderr: SplitParser {
            onRead: line => console.warn(line)
        }
    }
    Process {
        id: lister
        property bool again: false
        command: ["beach-cursor", "list", Theme.file]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.themes = JSON.parse(text);
                } catch (e) {
                    console.warn("cursors:", e);
                }
            }
        }
        onExited: {
            if (again) {
                again = false;
                running = true;
            }
        }
    }
}
