// The next event of the coming days, when there is one.
import Quickshell
import qs.Common
import qs.Services

BarItem {
    id: root
    readonly property var event: Agenda.next(clock.date.getTime())
    readonly property bool now: event !== null && event.start <= clock.date.getTime()

    function when(ms) {
        const d = new Date(ms), en = Qt.locale("en_US");
        return en.toString(d, d.toDateString() === clock.date.toDateString() ? "HH:mm" : "ddd HH:mm");
    }

    shown: event !== null
    icon: "event"
    text: {
        if (!event)
            return "";
        const max = options.maxLength ?? 28;
        const title = event.title.length > max ? event.title.slice(0, max - 3) + "..." : event.title;
        return now ? `${title} until ${when(event.end)}` : `${when(event.start)} ${title}`;
    }
    tooltip: event?.location ?? ""
    onClicked: Ui.toggle("calendar", "", bar.screen)

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
