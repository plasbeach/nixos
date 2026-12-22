import QtQuick
import Quickshell.Services.UPower
import qs.Common
import qs.Widgets

BarItem {
    id: root
    readonly property var dev: UPower.displayDevice
    readonly property real level: dev?.percentage ?? 0
    readonly property int percent: Math.round(level * 100)
    readonly property bool pink: percent === 93 // easter egg
    readonly property color pinkColor: "#ff2d95"
    readonly property bool charging: dev && [UPowerDeviceState.Charging, UPowerDeviceState.FullyCharged, UPowerDeviceState.PendingCharge].includes(dev.state)
    readonly property int remaining: dev ? (charging ? dev.timeToFull : dev.timeToEmpty) : 0

    shown: dev?.isLaptopBattery ?? false
    tint: !charging && level <= 0.15 ? Theme.error : pink ? pinkColor : Theme.primary
    tooltip: remaining > 0 ? `${Math.floor(remaining / 3600)}h${String(Math.floor(remaining % 3600 / 60)).padStart(2, "0")} ${charging ? "until full" : "left"}` : charging ? "Plugged in" : "Battery"
    onClicked: Ui.toggle("control-center", "system", bar.screen)
    gap: 2

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 38
        height: 20
        radius: Math.min(4, Theme.radius)
        color: Theme.outline
        clip: true
        Rectangle {
            width: parent.width * root.level
            height: parent.height
            radius: parent.radius
            color: root.level <= 0.15 && !root.charging ? Theme.error : root.pink ? root.pinkColor : Theme.secondary
        }
        Label {
            anchors.centerIn: parent
            text: root.percent
            color: "white"
        }
    }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 3
        height: 8
        color: root.pink ? root.pinkColor : Theme.outline
    }
    Icon {
        visible: root.charging
        anchors.verticalCenter: parent.verticalCenter
        name: "bolt"
        color: root.tint
        size: 18
    }
}
