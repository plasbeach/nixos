import qs.Common

BarItem {
    icon: "wallpaper"
    tooltip: "Wallpaper"
    onClicked: Ui.toggle("wallpaper", "", bar.screen)
}
