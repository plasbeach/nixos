import qs.Common
import qs.Services

BarItem {
    icon: "speed"
    text: `${Math.round(Stats.cpu * 100)}%`
    onClicked: Ui.toggle("control-center", "system", bar.screen)
}
