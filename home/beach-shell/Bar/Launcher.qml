import qs.Common

BarItem {
    icon: "search"
    tooltip: "Search (Super+Space)"
    onClicked: Ui.toggle("launcher", "", bar.screen)
}
