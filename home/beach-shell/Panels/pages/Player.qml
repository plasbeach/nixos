import QtQuick
import Quickshell.Services.Mpris
import qs.Common
import qs.Widgets

Rectangle {
    id: root
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    visible: player !== null
    implicitHeight: 96
    radius: Theme.radius * 0.6
    color: Theme.container

    Timer {
        // position only moves when asked for
        running: root.player?.isPlaying ?? false
        interval: 1000
        repeat: true
        onTriggered: root.player.positionChanged()
    }
    Image {
        id: art
        x: 10
        y: 10
        width: source.toString() ? 76 : 0
        height: 76
        source: root.player?.trackArtUrl ?? ""
        sourceSize: Qt.size(152, 152)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Column {
        anchors.left: art.right
        anchors.leftMargin: 12
        anchors.right: buttons.left
        anchors.rightMargin: 8
        y: 16
        spacing: 4
        Label { width: parent.width; text: root.player?.trackTitle || root.player?.identity || "" }
        Label { width: parent.width; text: root.player?.trackArtist ?? ""; color: Theme.dim }
        Rectangle {
            width: parent.width
            height: 4
            color: Theme.outline
            visible: (root.player?.length ?? 0) > 0
            Rectangle {
                width: parent.width * Math.min(1, (root.player?.position ?? 0) / Math.max(1, root.player?.length ?? 1))
                height: parent.height
                color: Theme.primary
            }
        }
    }
    Row {
        id: buttons
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
        Btn { icon: "skip_previous"; enabled: root.player?.canGoPrevious ?? false; onClicked: root.player.previous() }
        Btn { icon: root.player?.isPlaying ? "pause" : "play_arrow"; active: true; onClicked: root.player.togglePlaying() }
        Btn { icon: "skip_next"; enabled: root.player?.canGoNext ?? false; onClicked: root.player.next() }
    }
}
