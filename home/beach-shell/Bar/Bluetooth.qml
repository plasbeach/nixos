import Quickshell.Bluetooth as B
import qs.Common

BarItem {
    readonly property var device: B.Bluetooth.devices.values.find(d => d.connected) ?? null
    shown: B.Bluetooth.defaultAdapter !== null
    icon: device ? "bluetooth_connected" : B.Bluetooth.defaultAdapter?.enabled ? "bluetooth" : "bluetooth_disabled"
    text: device?.name ?? ""
    onClicked: Ui.toggle("control-center", "bluetooth", bar.screen)
}
