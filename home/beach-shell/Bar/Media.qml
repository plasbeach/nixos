import QtQuick
import Quickshell.Services.Mpris
import qs.Common
import qs.Widgets

BarItem {
    id: root
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    shown: player && player.trackTitle
    icon: player?.isPlaying ? "pause" : "play_arrow"
    onClicked: player.togglePlaying()
    onRightClicked: Ui.toggle("control-center", "", bar.screen)
    onScrolled: d => d > 0 ? player.previous() : player.next()
    Label {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, root.options.maxWidth ?? 260)
        text: root.player ? [root.player.trackArtist, root.player.trackTitle].filter(x => x).join(" - ") : ""
        color: root.tint
    }
}
