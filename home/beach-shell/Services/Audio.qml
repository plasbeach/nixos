pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.Common

Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property bool micMuted: source?.audio?.muted ?? false
    readonly property var outputs: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var inputs: Pipewire.nodes.values.filter(n => n.audio && !n.isSink && !n.isStream)
    readonly property string icon: muted || volume === 0 ? "volume_off" : volume < 0.5 ? "volume_down" : "volume_up"

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    function set(v) {
        if (!sink?.audio)
            return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(1, v));
    }

    function step(delta) {
        set(Math.round((volume + delta) * 100) / 100);
        show();
    }

    function toggleMute() {
        if (sink?.audio)
            sink.audio.muted = !sink.audio.muted;
        show();
    }

    function toggleMic() {
        if (source?.audio)
            source.audio.muted = !source.audio.muted;
        Ui.osd(micMuted ? "mic_off" : "mic", -1, micMuted ? "Microphone off" : "Microphone on");
    }

    function show() {
        Ui.osd(icon, muted ? 0 : volume, muted ? "muted" : `${Math.round(volume * 100)}%`);
    }
}
