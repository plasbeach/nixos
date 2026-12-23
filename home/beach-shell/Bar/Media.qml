// The title of the song, dimmed while paused (and the artist with
// `"media": { "artist": true }`). Click for the player, right click to pause,
// scroll for the previous or next song.
import QtQuick
import qs.Common
import qs.Services
import qs.Widgets

BarItem {
    id: root
    readonly property string full: [Music.title, Music.artist].filter(x => x).join(" - ")

    shown: Music.title
    tooltip: full
    onClicked: Ui.toggle("music-player", "", bar.screen)
    onRightClicked: Music.player.togglePlaying()
    onScrolled: d => d > 0 ? Music.player.previous() : Music.player.next()
    Label {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, root.options.maxWidth ?? 300)
        text: root.options.artist ? root.full : Music.title
        color: Music.playing ? root.tint : Theme.dim
    }
}
