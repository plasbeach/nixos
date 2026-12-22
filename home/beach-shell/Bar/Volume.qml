import qs.Common
import qs.Services

BarItem {
    icon: Audio.icon
    text: `${Math.round(Audio.volume * 100)}%`
    tint: Audio.muted ? Theme.dim : Theme.primary
    tooltip: Audio.sink?.description ?? "No output"
    onClicked: Ui.toggle("control-center", "audio", bar.screen)
    onRightClicked: Audio.toggleMute()
    onScrolled: d => Audio.set(Audio.volume + d * 0.05)
}
