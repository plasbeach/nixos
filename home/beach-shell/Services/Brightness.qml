pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Singleton {
    id: root

    property bool available: false
    property real value: 1
    property bool showOsd: false
    property string pending: ""

    function set(v) {
        run(`${Math.max(1, Math.round(v * 100))}%`, false);
    }

    function step(delta) {
        const pct = Math.round(Math.abs(delta) * 100);
        run(delta > 0 ? `+${pct}%` : `${pct}%-`, true);
    }

    function run(what, osd) {
        showOsd = osd;
        if (ctl.running) {
            pending = what;
            return;
        }
        ctl.command = ["brightnessctl", "-c", "backlight", "-m", "-n1", "set", what];
        ctl.running = true;
    }

    // -m prints "device,class,current,percent%,max"
    function parse(line) {
        const pct = parseInt(line.split(",")[3]);
        if (isNaN(pct))
            return;
        available = true;
        value = pct / 100;
        if (showOsd)
            Ui.osd("brightness_6", value, `${pct}%`);
    }

    Process {
        id: ctl
        command: ["brightnessctl", "-c", "backlight", "-m", "info"]
        running: true
        stdout: SplitParser {
            onRead: line => root.parse(line)
        }
        onExited: {
            if (!root.pending)
                return;
            const next = root.pending;
            root.pending = "";
            root.run(next, root.showOsd);
        }
    }
}
