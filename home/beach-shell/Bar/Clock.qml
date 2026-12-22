// widgets.clock.format: https://doc.qt.io/qt-6/qml-qtqml-qt.html#formatDateTime-method
import Quickshell
import qs.Common

BarItem {
    id: root
    text: Qt.locale("en_US").toString(clock.date, options.format ?? "HH:mm")
    onClicked: Ui.toggle("calendar", "", bar.screen)

    SystemClock {
        id: clock
        precision: /s/.test(root.options.format ?? "") ? SystemClock.Seconds : SystemClock.Minutes
    }
}
