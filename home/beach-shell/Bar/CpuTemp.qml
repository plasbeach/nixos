import QtQuick
import qs.Common
import qs.Services

BarItem {
    id: root
    shown: Stats.cpuTemp >= 0
    icon: "local_fire_department"
    tint: Stats.cpuTemp >= (options.hot ?? 85) ? Theme.error : Theme.primary
    tooltip: `CPU ${Math.round(Stats.cpuTemp)} C, ${Math.round(Stats.cpu * 100)}% used`
    onClicked: Ui.toggle("control-center", "system", bar.screen)
    Gauge {
        value: Stats.cpuTemp / 100
        tint: root.tint
        anchors.verticalCenter: parent.verticalCenter
    }
}
