// One line of a list: icon or picture, title, small text on the right.
import QtQuick
import qs.Common

Rectangle {
    id: root
    property string icon: ""
    property string image: ""
    property string glyph: "" // a character shown as the icon (emoji)
    property string title: ""
    property string sub: ""
    property int titleSize: Theme.size
    property bool selected: false
    property bool strong: false
    default property alias extra: right.data
    signal clicked
    signal hovered

    implicitHeight: 40
    radius: Theme.radius * 0.6
    color: selected ? Theme.hover : area.containsMouse ? Theme.alpha(Theme.hover, 0.5) : "transparent"

    Rectangle {
        visible: root.selected
        width: 3
        height: parent.height - 16
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.tertiary
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: root.hovered()
        onClicked: root.clicked()
    }
    Item {
        id: pic
        x: 12
        width: 24
        height: 24
        anchors.verticalCenter: parent.verticalCenter
        Image {
            id: img
            anchors.fill: parent
            source: root.image
            sourceSize: Qt.size(48, 48)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
        }
        Icon {
            anchors.centerIn: parent
            visible: !root.glyph && img.status !== Image.Ready
            name: root.icon
        }
        Text {
            anchors.centerIn: parent
            visible: root.glyph
            text: root.glyph
            font.pixelSize: 22
        }
    }
    Label {
        id: name
        anchors.left: pic.right
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, right.x - x - 12)
        text: root.title
        font.pixelSize: root.titleSize
        color: root.selected || root.strong ? Theme.hoverText : Theme.text
    }
    Label {
        anchors.left: name.right
        anchors.leftMargin: 14
        anchors.right: right.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: root.sub
        color: Theme.dim
        opacity: 0.8
    }
    Row {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
    }
}
