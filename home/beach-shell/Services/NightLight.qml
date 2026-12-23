pragma Singleton
// Warmer screen in the evening, with hyprsunset. It follows the hours in
// config.json (`nightLight`); the button in the control center or
// `beach nightlight` overrides them until the next change.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Singleton {
    id: root

    readonly property var conf: Config.data.nightLight
    readonly property bool scheduled: {
        const h = clock.hours, from = conf.from, to = conf.to;
        return conf.auto && (from <= to ? h >= from && h < to : h >= from || h < to);
    }
    property var manual: null // true or false: you clicked
    readonly property bool on: manual ?? scheduled

    onScheduledChanged: manual = null

    function toggle() {
        manual = !on;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // the screen goes back to normal when it stops
    Process {
        running: root.on
        command: ["hyprsunset", "-t", String(root.conf.temperature)]
    }
    Connections {
        target: root
        function onConfChanged() {
            if (root.on)
                Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", String(root.conf.temperature)]);
        }
    }
}
