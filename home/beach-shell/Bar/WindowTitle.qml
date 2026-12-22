import QtQuick
import Quickshell.Hyprland
import qs.Common
import qs.Widgets

BarItem {
    id: root
    shown: title.text
    onClicked: Ui.toggle("windows", "", bar.screen)
    Label {
        id: title
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, root.options.maxWidth ?? 400)
        text: Hyprland.activeToplevel?.title ?? ""
        color: root.tint
    }
}
