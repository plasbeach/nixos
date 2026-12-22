import qs.Common
import qs.Services

BarItem {
    icon: Net.icon
    text: Net.label
    onClicked: Ui.toggle("control-center", "wifi", bar.screen)
}
