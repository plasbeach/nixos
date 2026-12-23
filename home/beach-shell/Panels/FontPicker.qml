// The fonts to choose from (font.choices in config.json), each written in itself.
// Click to use one. The ones that aren't installed are left out.
import QtQuick
import qs.Common
import qs.Widgets

Flow {
    id: root
    spacing: 6

    // Qt adds the maker in brackets when several fonts have the same name
    readonly property var installed: Qt.fontFamilies().map(f => f.replace(/ \[.*\]$/, ""))
    readonly property var choices: Config.data.font.choices.filter(f => installed.includes(f))

    Repeater {
        // yours too, if it was picked with `beach font` or in the file
        model: root.choices.includes(Theme.font) ? root.choices : [...root.choices, Theme.font]
        Rectangle {
            id: tile
            required property string modelData
            readonly property bool active: Theme.font === modelData
            width: Math.floor((root.width - 3 * root.spacing) / 4) - 1
            height: 72
            radius: Theme.radius * 0.6
            color: mouse.containsMouse ? Theme.hover : Theme.container
            border.width: active ? 3 : 1
            border.color: active ? Theme.primary : Theme.outline

            Label {
                y: 10
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                font.family: tile.modelData
                font.pixelSize: 24
                text: "Abc 123"
                color: tile.active ? Theme.primary : Theme.text
            }
            Label {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 8
                x: 6
                width: parent.width - 12
                horizontalAlignment: Text.AlignHCenter
                font.family: tile.modelData
                font.pixelSize: 14
                text: tile.modelData.replace(/ (Nerd Font|\(TTF\))$/, "")
                color: tile.active ? Theme.primary : Theme.dim
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Config.set("font.family", tile.modelData)
            }
        }
    }
}
