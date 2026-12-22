import QtQuick
import qs.Common

Rectangle {
    id: root
    property string icon: ""
    property string text: ""
    property bool active: false
    property color tint: Theme.primary
    property int pad: text ? 10 : 6
    signal clicked

    implicitHeight: 34
    implicitWidth: Math.max(implicitHeight, row.implicitWidth + pad * 2)
    radius: Theme.radius * 0.6
    color: active ? tint : area.containsMouse ? Theme.hover : Theme.container
    opacity: enabled ? 1 : 0.4

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        Icon {
            visible: root.icon
            name: root.icon
            color: root.active ? Theme.primaryText : root.tint
            anchors.verticalCenter: parent.verticalCenter
        }
        Label {
            visible: root.text
            text: root.text
            color: root.active ? Theme.primaryText : Theme.text
            anchors.verticalCenter: parent.verticalCenter
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
