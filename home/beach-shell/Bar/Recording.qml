// On the bar only while the screen is recorded. Click to stop.
import qs.Common
import qs.Services

BarItem {
    shown: Recorder.recording
    icon: "stop_circle"
    text: Recorder.time
    tint: Theme.error
    tooltip: "Recording the screen, click to stop"
    onClicked: Recorder.toggle()
}
