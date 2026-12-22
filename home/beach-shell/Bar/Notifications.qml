import QtQuick
import qs.Common
import qs.Services

BarItem {
    id: root
    icon: Ui.dnd ? "notifications_off" : "notifications"
    tooltip: Ui.dnd ? "Do not disturb" : `${Notifs.all.length} notifications`
    onClicked: Ui.toggle("control-center", "", bar.screen)
    onRightClicked: Ui.dnd = !Ui.dnd
    Rectangle {
        visible: Notifs.unread
        anchors.verticalCenter: parent.verticalCenter
        width: 8
        height: 8
        radius: Math.min(4, Theme.radius)
        color: Theme.tertiary
    }
}
