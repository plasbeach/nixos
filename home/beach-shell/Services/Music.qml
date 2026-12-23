pragma Singleton
// The music player shown on the bar, in its panel and in the control center.
// It stays the same one while paused, until another one starts playing.
import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var players: Mpris.players.values
    property var player: null
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist ?? ""

    // Volume of the app's own sound: Spotify and browsers ignore the volume
    // asked through MPRIS. That one is for when the app has no sound open.
    readonly property var sounds: Pipewire.nodes.values.filter(n => n.audio && n.isStream && n.isSink)
    readonly property var streams: {
        const names = [player?.identity, player?.desktopEntry, player?.dbusName?.split(".")[3]].filter(n => n).map(n => n.toLowerCase());
        return sounds.filter(n => {
            const keys = ["application.name", "application.process.binary"].map(k => String(n.properties[k] ?? "").toLowerCase());
            return keys.some(k => names.some(name => k.includes(name)));
        });
    }
    readonly property bool hasVolume: streams.length > 0 || ((player?.volumeSupported ?? false) && player.canControl)
    readonly property real volume: streams[0]?.audio?.volume ?? player?.volume ?? 0

    function setVolume(v) {
        const to = Math.max(0, Math.min(1, v));
        for (const s of streams) {
            s.audio.muted = false;
            s.audio.volume = to;
        }
        if (!streams.length && hasVolume)
            player.volume = to;
    }

    function pick() {
        if (!players.includes(player))
            player = players.find(p => p.isPlaying) ?? players[0] ?? null;
    }
    onPlayersChanged: pick()
    Component.onCompleted: pick()

    Instantiator {
        model: Mpris.players
        Connections {
            required property var modelData
            target: modelData
            function onIsPlayingChanged() {
                if (modelData.isPlaying && !root.playing)
                    root.player = modelData;
            }
        }
    }

    PwObjectTracker {
        objects: root.sounds
    }
}
