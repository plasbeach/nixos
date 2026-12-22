// How many to-dos are open, in red when one is late.
import Quickshell
import qs.Common
import qs.Services

BarItem {
    id: root
    readonly property int late: Agenda.open.filter(t => Agenda.isLate(t, clock.date.getTime())).length
    icon: "checklist"
    text: Agenda.open.length || ""
    tint: late ? Theme.error : Theme.primary
    tooltip: late ? `${late} late` : Agenda.open.length ? Agenda.open[0].title : "Nothing to do"
    onClicked: Ui.toggle("calendar", "", bar.screen)

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
