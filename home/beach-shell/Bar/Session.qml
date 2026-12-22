import qs.Common

BarItem {
    icon: "power_settings_new"
    tint: Theme.tertiary
    tooltip: "Lock, log out, power off"
    onClicked: Ui.toggle("session", "", bar.screen)
}
