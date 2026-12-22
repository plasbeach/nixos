import qs.Common
import qs.Services as S

BarItem {
    shown: S.Brightness.available
    icon: "brightness_6"
    text: `${Math.round(S.Brightness.value * 100)}%`
    onClicked: Ui.toggle("control-center", "", bar.screen)
    onScrolled: d => S.Brightness.set(S.Brightness.value + d * 0.05)
}
