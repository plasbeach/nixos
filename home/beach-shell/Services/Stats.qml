pragma Singleton
// CPU, memory and temperatures, read from /proc and /sys every 2 seconds.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property real cpu: 0
    property real ramUsed: 0 // GiB
    property real ramTotal: 1
    property real cpuTemp: -1 // -1: no sensor
    property real gpuTemp: -1
    property int uptime: 0
    property string cpuSensor: ""
    property string gpuSensor: ""
    property real lastTotal: 0
    property real lastIdle: 0

    function readStat(text) {
        const f = text.split("\n")[0].trim().split(/\s+/).slice(1).map(Number);
        const total = f.slice(0, 8).reduce((a, b) => a + b, 0);
        const idle = f[3] + f[4];
        if (lastTotal && total > lastTotal)
            cpu = 1 - (idle - lastIdle) / (total - lastTotal);
        lastTotal = total;
        lastIdle = idle;
    }

    function readMem(text) {
        const kb = key => Number((text.match(new RegExp(`^${key}:\\s+(\\d+)`, "m")) ?? [0, 0])[1]);
        ramTotal = kb("MemTotal") / 1048576;
        ramUsed = (kb("MemTotal") - kb("MemAvailable")) / 1048576;
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            stat.reload();
            mem.reload();
            up.reload();
            if (root.cpuSensor)
                cpuT.reload();
            if (root.gpuSensor)
                gpuT.reload();
        }
    }

    FileView { id: stat; path: "/proc/stat"; onLoaded: root.readStat(text()) }
    FileView { id: mem; path: "/proc/meminfo"; onLoaded: root.readMem(text()) }
    FileView { id: up; path: "/proc/uptime"; onLoaded: root.uptime = parseFloat(text()) }
    FileView { id: cpuT; path: root.cpuSensor; printErrors: false; onLoaded: root.cpuTemp = Number(text()) / 1000 }
    FileView { id: gpuT; path: root.gpuSensor; printErrors: false; onLoaded: root.gpuTemp = Number(text()) / 1000 }

    // hwmon numbers change between boots, so look the sensors up by name
    Process {
        running: true
        command: ["sh", "-c", `
            for d in /sys/class/hwmon/hwmon*; do
              [ -r "$d/temp1_input" ] || continue
              case "$(cat "$d/name")" in
                coretemp|k10temp|zenpower) echo "cpu $d/temp1_input" ;;
                amdgpu|nouveau|i915|xe) echo "gpu $d/temp1_input" ;;
              esac
            done`]
        stdout: SplitParser {
            onRead: line => {
                const [kind, path] = line.split(" ");
                if (kind === "cpu" && !root.cpuSensor)
                    root.cpuSensor = path;
                if (kind === "gpu" && !root.gpuSensor)
                    root.gpuSensor = path;
            }
        }
    }
}
