// Small bars that move with the music, while it plays (`visualizer.bar`).
// Click for the player.
import QtQuick
import qs.Common
import qs.Services

BarItem {
    id: root
    readonly property int count: options.bars ?? 16

    shown: Cava.active && Config.data.visualizer.bar
    onClicked: Ui.toggle("music-player", "", bar.screen)
    Row {
        anchors.verticalCenter: parent.verticalCenter
        height: 20
        spacing: 2
        Repeater {
            model: root.count
            Rectangle {
                required property int index
                readonly property var levels: root.shown ? Cava.grouped(root.count) : []
                anchors.bottom: parent.bottom
                width: 3
                height: Math.max(2, 20 * (levels[index] ?? 0))
                radius: 1
                color: root.tint
            }
        }
    }
}
