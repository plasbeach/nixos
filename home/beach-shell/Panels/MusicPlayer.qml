// The player opened by the song title on the bar. Space pauses, left and right
// change the song, up and down the volume.
import QtQuick
import Quickshell.Services.Mpris
import qs.Common
import qs.Services
import qs.Widgets

Panel {
    id: root
    place: "center"
    implicitWidth: 380
    implicitHeight: column.implicitHeight
    readonly property var player: Music.player
    readonly property real length: player?.lengthSupported ? player.length : 0

    function time(s) {
        const t = Math.max(0, Math.floor(s)), h = Math.floor(t / 3600);
        const two = n => String(n).padStart(2, "0");
        return (h ? `${h}:${two(Math.floor(t / 60) % 60)}` : Math.floor(t / 60)) + ":" + two(t % 60);
    }

    Keys.onPressed: e => {
        if (!player)
            return;
        if (e.key === Qt.Key_Space)
            player.togglePlaying();
        else if (e.key === Qt.Key_Left && player.canGoPrevious)
            player.previous();
        else if (e.key === Qt.Key_Right && player.canGoNext)
            player.next();
        else if (e.key === Qt.Key_Up || e.key === Qt.Key_Down)
            Music.setVolume(Music.volume + (e.key === Qt.Key_Up ? 0.05 : -0.05));
        else
            return;
        e.accepted = true;
    }

    Timer {
        // position only moves when asked for
        running: Music.playing
        interval: 500
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    Column {
        id: column
        width: parent.width
        spacing: 12

        Label {
            visible: !root.player
            text: "Nothing is playing"
            color: Theme.dim
        }
        Item {
            visible: root.player
            width: parent.width
            height: 96
            Rectangle {
                id: art
                width: 96
                height: 96
                color: Theme.container
                Icon {
                    anchors.centerIn: parent
                    name: "music_note"
                    size: 40
                    visible: cover.status !== Image.Ready
                }
                Image {
                    id: cover
                    anchors.fill: parent
                    source: root.player?.trackArtUrl ?? ""
                    sourceSize: Qt.size(192, 192)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }
            Column {
                anchors.left: art.right
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                Label {
                    width: parent.width
                    text: Music.title || root.player?.identity || ""
                    color: Theme.primary
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                }
                Label { width: parent.width; visible: text; text: Music.artist }
                Label { width: parent.width; visible: text; text: root.player?.trackAlbum ?? ""; color: Theme.dim }
            }
        }

        // ── Place in the song ───────────────────────────────────────────
        Item {
            visible: root.length > 0
            width: parent.width
            height: 40
            Slide {
                id: seek
                property real asked: -1 // where the mouse is, sent once it settles
                width: parent.width
                enabled: root.player?.canSeek ?? false
                value: asked >= 0 ? asked : (root.player?.position ?? 0) / Math.max(1, root.length)
                onMoved: v => {
                    asked = v;
                    jump.restart();
                }
                Timer {
                    id: jump
                    interval: 150
                    onTriggered: {
                        if (root.player)
                            root.player.position = seek.asked * root.length;
                        seek.asked = -1;
                    }
                }
            }
            Label { anchors.bottom: parent.bottom; text: root.time(seek.value * root.length); color: Theme.dim }
            Label { anchors.bottom: parent.bottom; anchors.right: parent.right; text: root.time(root.length); color: Theme.dim }
        }

        Row {
            visible: root.player
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10
            Btn {
                visible: root.player?.shuffleSupported ?? false
                icon: "shuffle"
                active: root.player?.shuffle ?? false
                onClicked: root.player.shuffle = !root.player.shuffle
            }
            Btn { icon: "skip_previous"; enabled: root.player?.canGoPrevious ?? false; onClicked: root.player.previous() }
            Btn {
                width: 64
                icon: Music.playing ? "pause" : "play_arrow"
                active: true
                onClicked: root.player.togglePlaying()
            }
            Btn { icon: "skip_next"; enabled: root.player?.canGoNext ?? false; onClicked: root.player.next() }
            Btn {
                // off, the whole list, this song
                readonly property var states: [MprisLoopState.None, MprisLoopState.Playlist, MprisLoopState.Track]
                readonly property int at: states.indexOf(root.player?.loopState ?? MprisLoopState.None)
                visible: root.player?.loopSupported ?? false
                icon: at === 2 ? "repeat_one" : "repeat"
                active: at > 0
                onClicked: root.player.loopState = states[(at + 1) % 3]
            }
        }

        // ── Volume of this app only ─────────────────────────────────────
        Item {
            visible: Music.hasVolume
            width: parent.width
            height: 24
            Icon {
                id: speaker
                anchors.verticalCenter: parent.verticalCenter
                name: Music.volume === 0 ? "volume_off" : Music.volume < 0.5 ? "volume_down" : "volume_up"
            }
            Slide {
                anchors.left: speaker.right
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                value: Music.volume
                onMoved: v => Music.setVolume(v)
            }
        }

        // ── Several players open ────────────────────────────────────────
        Flow {
            visible: Music.players.length > 1
            width: parent.width
            spacing: 6
            Repeater {
                model: Music.players
                Btn {
                    required property var modelData
                    text: modelData.identity
                    active: modelData === root.player
                    onClicked: Music.player = modelData
                }
            }
        }
    }
}
