import qs.Common
import qs.Services

BarItem {
    icon: "memory"
    text: `${Stats.ramUsed.toFixed(1)} GiB`
    tooltip: `${Stats.ramUsed.toFixed(1)} of ${Stats.ramTotal.toFixed(1)} GiB used`
    onClicked: Ui.toggle("control-center", "system", bar.screen)
}
