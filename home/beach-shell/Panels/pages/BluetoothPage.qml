import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.Common
import qs.Services
import qs.Widgets

Page {
    id: root
    title: "Bluetooth"
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: Bluetooth.devices.values.filter(d => d.name && (d.paired || adapter?.discovering || d === BtConnect.device || d === BtConnect.failed)).sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))

    header: [
        Btn {
            icon: "search"
            text: root.adapter?.discovering ? "Stop" : "Scan"
            enabled: root.adapter?.enabled ?? false
            onClicked: root.adapter.discovering = !root.adapter.discovering
        },
        Btn {
            text: active ? "On" : "Off"
            active: root.adapter?.enabled ?? false
            onClicked: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
        }
    ]
    Component.onDestruction: if (adapter?.discovering) adapter.discovering = false

    Label {
        visible: root.devices.length === 0
        height: 40
        text: !root.adapter ? "No bluetooth adapter" : root.adapter.discovering ? "Looking for devices..." : "No paired devices, press Scan"
        color: Theme.dim
    }
    Repeater {
        model: root.devices
        ListRow {
            required property var modelData
            width: parent.width
            image: Quickshell.iconPath(modelData.icon, true)
            icon: "bluetooth"
            title: modelData.name
            sub: {
                if (modelData === BtConnect.device)
                    return modelData.paired ? "connecting..." : "pairing...";
                if (modelData.connected)
                    return modelData.batteryAvailable ? `${Math.round(modelData.battery * 100)}%` : "connected";
                if (modelData === BtConnect.failed)
                    return modelData.paired ? "couldn't connect" : "couldn't pair";
                return modelData.paired ? "" : "new";
            }
            selected: modelData.connected
            onClicked: {
                if (modelData === BtConnect.device)
                    return;
                if (modelData.connected && modelData.paired)
                    modelData.disconnect();
                else
                    BtConnect.start(modelData);
            }
            Btn {
                visible: modelData.paired && !modelData.connected
                icon: "delete"
                color: "transparent"
                onClicked: modelData.forget()
            }
        }
    }
}
