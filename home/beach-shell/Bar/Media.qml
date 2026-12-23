// The title of the music playing (and the artist with
// `"media": { "artist": true }`). Click to pause, scroll for the previous or
// next one, right click for the player in the control center. Small bars move with
// the sound (`visualizer.bar`).
import QtQuick
import Quickshell.Services.Mpris
import qs.Common
import qs.Services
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

    readonly property bool bars: Cava.active && Config.data.visualizer.bar
    icon: bars ? "" : playing ? "music_note" : "play_arrow"
    tooltip: full
    onClicked: player.togglePlaying()
    onRightClicked: Ui.toggle("control-center", "", bar.screen)
    onScrolled: d => d > 0 ? player.previous() : player.next()
    Row {
        visible: root.bars
        anchors.verticalCenter: parent.verticalCenter
        height: 20
        spacing: 2
        Repeater {
            model: 8
            Rectangle {
                required property int index
                readonly property var levels: root.bars ? Cava.grouped(8) : []
                anchors.bottom: parent.bottom
                width: 3
                height: Math.max(2, 20 * (levels[index] ?? 0))
                radius: 1
                color: root.tint
            }
        }
    }
    Label {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, root.options.maxWidth ?? 300)
        text: root.options.artist ? root.full : root.title
        color: root.tint
    }
}
