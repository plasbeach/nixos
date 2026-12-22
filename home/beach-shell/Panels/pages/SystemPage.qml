import QtQuick
import Quickshell.Services.UPower
import qs.Common
import qs.Services
import qs.Widgets

Page {
    title: "System"
    header: Btn {
        icon: "terminal"
        text: "btop"
        onClicked: {
            Ui.launch(["kitty", "-e", "btop"]);
            Ui.close();
        }
    }

    component Meter: Column {
        property alias name: label.text
        property alias shown: number.text
        property real value
        width: parent.width
        spacing: 6
        bottomPadding: 10
        Item {
            width: parent.width
            height: 20
            Label { id: label; color: Theme.dim }
            Label { id: number; anchors.right: parent.right }
        }
        Rectangle {
            width: parent.width
            height: 8
            radius: Math.min(4, Theme.radius)
            color: Theme.outline
            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, value))
                height: parent.height
                radius: parent.radius
                color: value > 0.85 ? Theme.error : Theme.primary
            }
        }
    }

    Meter { name: "CPU"; value: Stats.cpu; shown: `${Math.round(Stats.cpu * 100)}%` }
    Meter { name: "Memory"; value: Stats.ramUsed / Stats.ramTotal; shown: `${Stats.ramUsed.toFixed(1)} / ${Stats.ramTotal.toFixed(1)} GiB` }
    Meter { visible: Stats.cpuTemp >= 0; name: "CPU temperature"; value: Stats.cpuTemp / 100; shown: `${Math.round(Stats.cpuTemp)} C` }
    Meter { visible: Stats.gpuTemp >= 0; name: "GPU temperature"; value: Stats.gpuTemp / 100; shown: `${Math.round(Stats.gpuTemp)} C` }
    Label {
        visible: UPower.displayDevice?.isLaptopBattery ?? false
        text: `Battery ${Math.round(UPower.displayDevice.percentage * 100)}%, ${Math.abs(UPower.displayDevice.changeRate).toFixed(1)} W${UPower.displayDevice.healthSupported ? `, health ${Math.round(UPower.displayDevice.healthPercentage)}%` : ""}`
        color: Theme.dim
    }
}
