// Current keyboard layout, click to switch.
import qs.Common
import qs.Services

BarItem {
    icon: "keyboard"
    text: Layout.short
    onClicked: Layout.next()
}
