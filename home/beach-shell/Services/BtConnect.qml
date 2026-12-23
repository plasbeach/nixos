pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io

// Pairs and connects a bluetooth device, one at a time. It lives here and not
// in the menu, so closing the menu doesn't stop it halfway.
//
// Pairing only opens a bare link. Without a connect right after it, bluetooth
// drops that link after about two seconds and headphones never get their audio.
Singleton {
    id: root

    property BluetoothDevice device: null // being paired or connected
    property BluetoothDevice failed: null // the last one that didn't work
    property int tries: 0

    function start(d) {
        if (device)
            return;
        failed = null;
        tries = 0;
        device = d;
        // Scanning gets in the way of connecting
        if (d.adapter?.discovering)
            d.adapter.discovering = false;
        // Trusted: the device may open its audio by itself, also later on
        d.trusted = true;
        if (d.paired)
            connect();
        else
            d.pair();
    }

    // Not device.connect(): it does nothing when the bare link is already up
    function connect() {
        tries++;
        caller.command = ["busctl", "--system", "--timeout=30", "call", "org.bluez", device.dbusPath, "org.bluez.Device1", "Connect"];
        caller.running = true;
    }

    function finish(ok) {
        if (!ok) {
            if (!device.paired)
                device.trusted = false;
            failed = device;
        }
        device = null;
    }

    Connections {
        target: root.device
        function onPairingChanged() {
            settle.restart();
        }
    }
    // Leaves a moment for "paired" to arrive after the answer to pair()
    Timer {
        id: settle
        interval: 300
        onTriggered: {
            if (!root.device || root.device.pairing)
                return;
            if (root.device.paired)
                root.connect();
            else
                root.finish(false);
        }
    }

    Process {
        id: caller
        stderr: StdioCollector { id: errors }
        onExited: code => {
            if (!root.device)
                return;
            if (code === 0 || /already.?connected/i.test(errors.text))
                root.finish(true);
            else if (root.tries < 3)
                again.restart();
            else {
                console.warn(`bluetooth: ${root.device.name}: ${errors.text.trim()}`);
                root.finish(false);
            }
        }
    }
    Timer {
        id: again
        interval: 2000
        onTriggered: if (root.device) root.connect()
    }
}
