pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property var networks: wifi ? wifi.networks.values.filter(n => n.name).sort((a, b) => (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength)) : []
    readonly property var active: networks.find(n => n.connected) ?? null
    readonly property string label: active ? active.name : wired ? "wired" : Networking.wifiEnabled ? "offline" : "wifi off"
    readonly property string icon: active ? signalIcon(active.signalStrength) : wired ? "lan" : "wifi_off"

    function signalIcon(s) {
        return s > 0.7 ? "wifi" : s > 0.35 ? "wifi_2_bar" : "wifi_1_bar";
    }

    function isOpen(n) {
        return n.security === WifiSecurityType.Open || n.security === WifiSecurityType.Owe;
    }

    // eduroam and friends need more than a password
    function isEnterprise(n) {
        return [WifiSecurityType.Wpa2Eap, WifiSecurityType.WpaEap, WifiSecurityType.Wpa3SuiteB192].includes(n.security);
    }
}
