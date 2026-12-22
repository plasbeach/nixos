// Quick toggle of the control center: click = on/off, arrow = details page.
import QtQuick
import qs.Common

Rectangle {
    id: root
    property string icon: ""
    property string title: ""
    property string sub: ""
    property bool on: false
    property bool more: false
    signal clicked
    signal details

    implicitHeight: 56
    radius: Theme.radius * 0.6
    color: on ? Theme.secondary : area.containsMouse ? Theme.hover : Theme.container

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
    Icon {
        id: glyph
        x: 12
        name: root.icon
        color: root.on ? "white" : Theme.primary
        anchors.verticalCenter: parent.verticalCenter
    }
    Column {
        anchors.left: glyph.right
        anchors.leftMargin: 10
        anchors.right: arrow.left
        anchors.verticalCenter: parent.verticalCenter
        Label {
            width: parent.width
            text: root.title
            color: root.on ? "white" : Theme.text
        }
        Label {
            width: parent.width
            text: root.sub
            color: root.on ? Theme.hoverText : Theme.dim
        }
    }
    Item {
        id: arrow
        anchors.right: parent.right
        width: root.more ? 36 : 6
        height: parent.height
        Icon {
            visible: root.more
            anchors.centerIn: parent
            name: "chevron_right"
            color: root.on ? "white" : Theme.dim
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.more
            cursorShape: Qt.PointingHandCursor
            onClicked: root.details()
        }
    }
}
