// The music playing: title - artist. Click to pause, scroll for the previous or
// next one, right click for the player in the control center.
import QtQuick
import Quickshell.Services.Mpris
import qs.Common
import qs.Widgets

BarItem {
    id: root
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string full: [title, artist].filter(x => x).join(" - ")

    // stays a moment once paused, to start again with a click
    shown: title && (playing || paused.running)
    onPlayingChanged: playing ? paused.stop() : paused.restart()
    Timer {
        id: paused
        interval: 60000
    }

    icon: playing ? "music_note" : "play_arrow"
    tooltip: full
    onClicked: player.togglePlaying()
    onRightClicked: Ui.toggle("control-center", "", bar.screen)
    onScrolled: d => d > 0 ? player.previous() : player.next()
    Label {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, root.options.maxWidth ?? 300)
        text: root.options.artist ?? true ? root.full : root.title
        color: root.tint
    }
}
