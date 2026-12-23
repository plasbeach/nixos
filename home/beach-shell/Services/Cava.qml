pragma Singleton
// The sound being played as 48 levels from 0 to 1, for the music visualizer.
// cava only runs while a player is playing and something shows it.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.Common

Singleton {
    id: root

    readonly property int count: 48 // `bars` in cava.conf
    readonly property var silence: Array(count).fill(0)
    property var levels: silence
    readonly property bool playing: Mpris.players.values.some(p => p.isPlaying)
    readonly property bool active: playing && (Config.data.visualizer.bar || Config.data.visualizer.desktop)

    // The same levels as n wider bars
    function grouped(n) {
        const size = count / n;
        return Array.from({ length: n }, (_, i) => Math.max(...levels.slice(Math.floor(i * size), Math.floor((i + 1) * size))));
    }

    onActiveChanged: if (!active) levels = silence

    Process {
        running: root.active
        command: ["cava", "-p", Quickshell.shellPath("cava.conf")]
        stdout: SplitParser {
            onRead: line => {
                const l = line.split(";").slice(0, root.count).map(v => v / 100);
                if (root.active && l.length === root.count)
                    root.levels = l;
            }
        }
    }
}
