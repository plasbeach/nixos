// "custom:NAME" in the bar lists: a button described in config.json, no QML.
//   "custom": { "NAME": { "icon", "text", "command", "interval", "onClick",
//                         "onRightClick", "tooltip" } }
// `command` runs every `interval` seconds and its first line is the text.
import QtQuick
import Quickshell.Io
import qs.Common

BarItem {
    id: root
    readonly property var spec: Config.data.custom[name.slice(7)] ?? ({ icon: "help", tooltip: `${name} is not in config.json` })
    property string output: ""

    icon: spec.icon ?? ""
    text: output || (spec.text ?? "")
    tooltip: spec.tooltip ?? ""
    onClicked: if (spec.onClick) Ui.sh(spec.onClick)
    onRightClicked: if (spec.onRightClick) Ui.sh(spec.onRightClick)

    Process {
        id: proc
        command: ["sh", "-c", root.spec.command ?? ""]
        stdout: StdioCollector {
            onStreamFinished: root.output = text.split("\n")[0]
        }
    }
    Timer {
        running: !!root.spec.command
        interval: Math.max(1, root.spec.interval ?? 60) * 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: proc.running = true
    }
}
