import qs.Common

BarItem {
    icon: "settings"
    tooltip: "Settings (Super+Z)"
    onClicked: Ui.toggle("settings", "", bar.screen)
}
