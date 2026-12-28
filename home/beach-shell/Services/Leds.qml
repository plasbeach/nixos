pragma Singleton
// LEDs of the fans and the rest of the computer in the colours of the profile:
// "leds" in config.json, set by scripts/leds.py through OpenRGB. Only on hosts
// with modules/leds.nix.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Singleton {
    id: root

    readonly property bool available: !!Quickshell.env("BEACH_LEDS")
    // "gradient", "solid", "off", or "manual": leave them to the OpenRGB app
    readonly property string style: Config.data.leds.style
    readonly property int brightness: Config.data.leds.brightness

    onStyleChanged: apply()
    onBrightnessChanged: apply()

    function apply() {
        soon.restart();
    }

    Connections {
        target: Theme
        function onPChanged() { root.apply(); }
    }
    Timer {
        id: soon // once, after the last move of a slider or in the colour picker
        interval: 300
        running: true // and when the shell starts
        onTriggered: {
            if (!root.available || root.style === "manual")
                return;
            if (setter.running)
                restart();
            else
                setter.running = true;
        }
    }
    Timer {
        // again a bit after the login, for what OpenRGB was still looking for
        interval: 30000
        running: true
        onTriggered: root.apply()
    }
    Process {
        id: setter
        command: ["beach-leds", Theme.file, root.style, String(root.brightness)]
        stderr: SplitParser {
            onRead: line => console.warn("leds:", line)
        }
    }
}
