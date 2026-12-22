pragma Singleton
// Screen recording with the computer's sound: `beach record [region|full]`
// starts it, the same command (or a click on the bar) stops it.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Singleton {
    id: root

    property string file: "" // set once it really records, after the area is picked
    property real startedAt: 0
    property int seconds: 0
    readonly property bool recording: file !== ""
    readonly property string time: `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, "0")}`

    function toggle(mode) {
        if (recording) {
            proc.signal(2); // like Ctrl+C: it finishes the file
        } else if (!proc.running) {
            proc.command = ["beach", "record-run", mode || "region", Ui.focusedScreen().name];
            proc.running = true;
        }
    }

    Process {
        id: proc
        stdout: SplitParser {
            onRead: line => {
                if (!line.startsWith("beach-recording:"))
                    return;
                root.startedAt = Date.now();
                root.seconds = 0;
                root.file = line.slice(16);
            }
        }
        onExited: code => {
            if (root.file)
                Quickshell.execDetached(["beach", "record-done", root.file, String(code)]);
            root.file = "";
        }
    }
    Timer {
        running: root.recording
        interval: 1000
        repeat: true
        onTriggered: root.seconds = Math.round((Date.now() - root.startedAt) / 1000)
    }
}
