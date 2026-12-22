import QtQuick
import qs.Common
import qs.Services

BarItem {
    id: root
    shown: Stats.gpuTemp >= 0
    icon: "monitor"
    tint: Stats.gpuTemp >= (options.hot ?? 85) ? Theme.error : Theme.primary
    tooltip: `GPU ${Math.round(Stats.gpuTemp)} C`
    onClicked: Ui.toggle("control-center", "system", bar.screen)
    Gauge {
        value: Stats.gpuTemp / 100
        tint: root.tint
        anchors.verticalCenter: parent.verticalCenter
    }
}
