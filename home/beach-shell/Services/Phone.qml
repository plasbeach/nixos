pragma Singleton
// Phones reachable through KDE Connect (feature `phone`), read when the control
// center is open.
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property bool available: Quickshell.env("BEACH_PHONE") === "1"
    property string name: ""
    property int charge: -1 // -1: it doesn't say

    function refresh() {
        if (available)
            reader.running = true;
    }

    Process {
        id: reader
        command: ["beach", "phone-status"]
        stdout: StdioCollector {
            onStreamFinished: {
                const [name, charge] = text.split("\n")[0].split("\t");
                root.name = name;
                root.charge = charge ? Number(charge) : -1;
            }
        }
    }
}
