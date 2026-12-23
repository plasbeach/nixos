import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Common

PanelWindow {
    id: root
    readonly property var conf: Config.data.bar
    readonly property int barHeight: conf.height
    readonly property bool bottom: conf.position === "bottom"
    readonly property int gap: conf.floating ? conf.margin : 0

    visible: !Ui.barHidden // the windows take its place
    WlrLayershell.namespace: "beach-bar"
    WlrLayershell.layer: WlrLayer.Top
    anchors {
        top: !root.bottom
        bottom: root.bottom
        left: true
        right: true
    }
    margins {
        top: root.bottom ? 0 : root.gap
        bottom: root.bottom ? root.gap : 0
        left: root.gap
        right: root.gap
    }
    implicitHeight: barHeight
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        radius: root.conf.radius
        color: Theme.alpha(Theme.surface, root.conf.opacity)

        Section {
            bar: root
            items: root.conf.left
            x: root.conf.padding
            height: parent.height
        }
        Section {
            bar: root
            items: root.conf.center
            x: Math.round(parent.width / 2 - middle)
            height: parent.height
        }
        Section {
            bar: root
            // "recording" takes no room until you record
            items: ["recording"].concat(root.conf.right)
            anchors.right: parent.right
            anchors.rightMargin: root.conf.padding
            height: parent.height
        }
    }
}
