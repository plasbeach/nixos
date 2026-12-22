// The installed cursor themes, each with its arrow. Click to use one.
import QtQuick
import qs.Common
import qs.Services
import qs.Widgets

Flow {
    id: root
    spacing: 6

    Component.onCompleted: Cursor.refresh()

    Repeater {
        model: Cursor.themes
        Rectangle {
            id: tile
            required property var modelData
            readonly property bool active: Cursor.theme === modelData.name
            width: Math.floor((root.width - 3 * root.spacing) / 4) - 1
            height: 84
            radius: Theme.radius * 0.6
            color: mouse.containsMouse ? Theme.hover : Theme.container
            border.width: active ? 3 : 1
            border.color: active ? Theme.primary : Theme.outline

            Image {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 8
                height: 44
                width: 44
                source: "file://" + encodeURI(tile.modelData.image)
                fillMode: Image.Pad
            }
            Label {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 6
                x: 6
                width: parent.width - 12
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: tile.modelData.name.replace(/^plasbeach-/, "").replace(/[-_]/g, " ")
                color: tile.active ? Theme.primary : Theme.text
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Config.set("cursor.theme", tile.modelData.name)
            }
        }
    }
}
