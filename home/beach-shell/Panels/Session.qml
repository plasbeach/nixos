import QtQuick
import Quickshell
import qs.Common
import qs.Widgets

Panel {
    id: root
    property int index: 0
    readonly property var entries: [
        { icon: "lock", text: "Lock", key: Qt.Key_L, command: ["beach", "lock"] },
        { icon: "logout", text: "Log out", key: Qt.Key_O, command: ["uwsm", "stop"] },
        { icon: "bedtime", text: "Sleep", key: Qt.Key_S, command: ["systemctl", "suspend"] },
        { icon: "restart_alt", text: "Restart", key: Qt.Key_R, command: ["systemctl", "reboot"] },
        { icon: "power_settings_new", text: "Power off", key: Qt.Key_P, command: ["systemctl", "poweroff"] }
    ]
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    function go(e) {
        Ui.close();
        Quickshell.execDetached(e.command);
    }
    Keys.onPressed: e => {
        const hit = entries.find(x => x.key === e.key);
        if (hit)
            go(hit);
        else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab)
            index = (index + 1) % entries.length;
        else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab)
            index = (index + entries.length - 1) % entries.length;
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
            go(entries[index]);
        else
            return;
        e.accepted = true;
    }

    Row {
        id: row
        spacing: 10
        Repeater {
            model: root.entries
            Rectangle {
                id: cell
                required property var modelData
                required property int index
                readonly property bool current: index === root.index
                width: 130
                height: 130
                radius: Theme.radius * 0.6
                color: current ? Theme.secondary : Theme.container
                Icon {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -14
                    name: cell.modelData.icon
                    size: 44
                    color: cell.current ? "white" : Theme.primary
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 16
                    text: cell.modelData.text
                    color: cell.current ? "white" : Theme.text
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: root.index = cell.index
                    onClicked: root.go(cell.modelData)
                }
            }
        }
    }
}
