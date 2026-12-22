// Month, events of the day you click, and to-dos. The accounts page
// (`beach toggle calendar accounts`) is where calendars are added.
import QtQuick
import qs.Common
import qs.Panels.pages
import qs.Widgets
import qs.Services

Panel {
    id: root
    place: "left"
    readonly property bool onAccounts: Ui.arg === "accounts"
    property int offset: 0 // months from now
    property date today: new Date()
    property date selected: new Date()
    readonly property date first: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    readonly property int lead: (first.getDay() + 6) % 7 // weeks start on Monday
    readonly property var dayEvents: Agenda.byDay[Agenda.key(selected)] ?? []
    readonly property bool hasCalendar: Agenda.accounts.length > 0
    readonly property var en: Qt.locale("en_US")
    implicitWidth: onAccounts ? 560 : 308 + 24 + 400
    implicitHeight: onAccounts ? accounts.implicitHeight : 580

    function show(day) {
        selected = day;
        offset = (day.getFullYear() - today.getFullYear()) * 12 + day.getMonth() - today.getMonth();
    }
    function step(days) {
        show(new Date(selected.getFullYear(), selected.getMonth(), selected.getDate() + days));
    }
    function hours(e) {
        const at = ms => en.toString(new Date(ms), "HH:mm");
        const day = new Date(selected).setHours(0, 0, 0, 0);
        const nextDay = new Date(selected.getFullYear(), selected.getMonth(), selected.getDate() + 1).getTime();
        if (e.allDay || (e.start < day && e.end >= nextDay))
            return "all day";
        return e.start < day ? `until ${at(e.end)}` : e.end > nextDay ? `from ${at(e.start)}` : e.end === e.start ? at(e.start) : `${at(e.start)}-${at(e.end)}`;
    }

    onOffsetChanged: browse.restart()
    Component.onCompleted: if (Date.now() - Agenda.readAt > 60000) Agenda.load(first)
    // the bar needs the coming days
    Component.onDestruction: if (offset !== 0) Agenda.load(new Date())

    Timer {
        id: browse // not for every month you scroll past
        interval: 250
        onTriggered: Agenda.load(root.first)
    }

    Keys.onEscapePressed: onAccounts ? Ui.arg = "" : Ui.close()
    Keys.onLeftPressed: step(-1)
    Keys.onRightPressed: step(1)
    Keys.onUpPressed: step(-7)
    Keys.onDownPressed: step(7)

    AccountsPage {
        id: accounts
        visible: root.onAccounts
        anchors.fill: parent
    }

    Column {
        id: monthView
        visible: !root.onAccounts
        width: 7 * 44
        spacing: 8
        Item {
            width: parent.width
            height: 34
            Btn { icon: "chevron_left"; onClicked: root.offset-- }
            Label {
                anchors.centerIn: parent
                text: root.en.toString(root.first, "MMMM yyyy")
                color: Theme.primary
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.show(root.today)
                }
            }
            Btn { anchors.right: parent.right; icon: "chevron_right"; onClicked: root.offset++ }
        }
        Grid {
            columns: 7
            Repeater {
                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                Label {
                    required property string modelData
                    width: 44
                    height: 28
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: Theme.dim
                }
            }
            Repeater {
                model: 42
                Rectangle {
                    id: day
                    required property int index
                    readonly property date date: new Date(root.first.getFullYear(), root.first.getMonth(), index - root.lead + 1)
                    readonly property bool now: date.toDateString() === root.today.toDateString()
                    readonly property bool chosen: date.toDateString() === root.selected.toDateString()
                    // one dot per calendar that has something that day
                    readonly property var dots: [...new Set((Agenda.byDay[Agenda.key(date)] ?? []).map(e => e.calendar))].slice(0, 4)
                    width: 44
                    height: 40
                    radius: Theme.radius * 0.6
                    color: now ? Theme.secondary : area.containsMouse ? Theme.hover : "transparent"
                    border.width: chosen ? Theme.border : 0
                    border.color: Theme.primary
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 7
                        text: day.date.getDate()
                        color: day.now ? "white" : day.date.getMonth() === root.first.getMonth() ? Theme.text : Theme.outline
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 29
                        spacing: 3
                        Repeater {
                            model: day.dots
                            Rectangle {
                                required property string modelData
                                width: 5
                                height: 5
                                radius: Math.min(2.5, Theme.radius)
                                color: day.now ? "white" : Agenda.shade(modelData)
                            }
                        }
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selected = day.date
                    }
                }
            }
        }
        Column { // which colour is which calendar
            width: parent.width
            Repeater {
                model: Agenda.calendars.slice(0, 7)
                Item {
                    required property var modelData
                    width: parent.width
                    height: 24
                    Rectangle {
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        width: 8
                        height: 8
                        radius: Math.min(4, Theme.radius)
                        color: Agenda.shade(parent.modelData.id)
                    }
                    Label {
                        x: 34
                        width: parent.width - x
                        height: parent.height
                        text: parent.modelData.name
                        color: Theme.dim
                    }
                }
            }
        }
    }

    Item {
        visible: !root.onAccounts
        x: monthView.width + 24
        width: 400
        height: parent.height

        Label {
            height: 34
            text: root.en.toString(root.selected, "dddd d MMMM")
            color: Theme.primary
        }
        Row {
            anchors.right: parent.right
            spacing: 6
            Btn {
                visible: Agenda.accounts.some(a => a.kind === "endotitre")
                icon: "open_in_new"
                onClicked: {
                    Ui.launch(["xdg-open", Agenda.accounts.find(a => a.kind === "endotitre").url + "/endotitre/calendar"]);
                    Ui.close();
                }
            }
            Btn {
                icon: root.hasCalendar ? "manage_accounts" : "add"
                text: root.hasCalendar ? "Accounts" : "Add a calendar"
                onClicked: Ui.arg = "accounts"
            }
        }

        Column {
            id: events
            y: 42
            width: parent.width
            spacing: 6

            Label {
                visible: Agenda.problem
                width: parent.width
                text: Agenda.problem
                color: Theme.error
            }
            Repeater {
                model: Agenda.accounts.filter(a => a.error)
                ListRow {
                    required property var modelData
                    width: events.width
                    icon: modelData.signIn ? "login" : "cloud_off"
                    title: modelData.name
                    sub: modelData.error
                    onClicked: Ui.arg = "accounts"
                }
            }
            Label {
                visible: root.dayEvents.length === 0
                height: 34
                text: Agenda.loading && !Agenda.readAt ? "Reading..." : root.hasCalendar ? "Nothing planned" : "No calendar yet"
                color: Theme.dim
            }
            Flickable {
                width: parent.width
                height: Math.min(contentHeight, 230)
                contentHeight: eventList.implicitHeight
                clip: true
                Column {
                    id: eventList
                    width: parent.width
                    spacing: 6
                    Repeater {
                        model: root.dayEvents
                        Rectangle {
                            id: event
                            required property var modelData
                            width: eventList.width
                            height: 48
                            radius: Theme.radius * 0.6
                            color: Theme.container
                            opacity: modelData.end < root.today.getTime() ? 0.55 : 1
                            Rectangle {
                                x: 8
                                y: 8
                                width: 4
                                height: parent.height - 16
                                radius: Math.min(2, Theme.radius)
                                color: Agenda.shade(event.modelData.calendar)
                            }
                            Label {
                                x: 22
                                y: 5
                                width: parent.width - x - 10
                                text: event.modelData.title
                            }
                            Label {
                                x: 22
                                y: 25
                                width: parent.width - x - 10
                                text: root.hours(event.modelData) + (event.modelData.location ? `  ${event.modelData.location}` : "")
                                color: Theme.dim
                            }
                        }
                    }
                }
            }
        }

        Item {
            id: todoHead
            anchors.top: events.bottom
            anchors.topMargin: 12
            width: parent.width
            height: 34
            Label {
                height: parent.height
                text: "To-dos"
                color: Theme.primary
            }
            Label {
                anchors.right: parent.right
                height: parent.height
                text: Agenda.open.length || ""
                color: Theme.dim
            }
        }
        Flickable {
            anchors.top: todoHead.bottom
            anchors.topMargin: 4
            anchors.bottom: adding.top
            anchors.bottomMargin: 8
            width: parent.width
            contentHeight: todoList.implicitHeight
            clip: true
            Column {
                id: todoList
                width: parent.width
                Label {
                    visible: Agenda.todos.length === 0
                    height: 34
                    text: "Nothing to do"
                    color: Theme.dim
                }
                Repeater {
                    model: Agenda.todos
                    Rectangle {
                        id: todo
                        required property var modelData
                        readonly property bool done: Agenda.isTicked(modelData)
                        width: todoList.width
                        height: 36
                        radius: Theme.radius * 0.6
                        color: over.hovered ? Theme.alpha(Theme.hover, 0.5) : "transparent"
                        HoverHandler { id: over }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Agenda.tick(todo.modelData)
                        }
                        Icon {
                            id: box
                            x: 6
                            anchors.verticalCenter: parent.verticalCenter
                            name: todo.done ? "check_box" : "check_box_outline_blank"
                        }
                        Label {
                            anchors.left: box.right
                            anchors.leftMargin: 10
                            anchors.right: due.left
                            anchors.rightMargin: 10
                            height: parent.height
                            text: todo.modelData.title
                            font.strikeout: todo.done
                            color: todo.done ? Theme.dim : Theme.text
                        }
                        Label {
                            id: due
                            anchors.right: bin.left
                            anchors.rightMargin: 4
                            height: parent.height
                            text: Agenda.dueText(todo.modelData, root.today.getTime())
                            color: !todo.done && Agenda.isLate(todo.modelData, root.today.getTime()) ? Theme.error : Theme.dim
                        }
                        Btn {
                            id: bin
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            width: over.hovered ? implicitWidth : 4
                            visible: over.hovered
                            icon: "delete"
                            color: "transparent"
                            onClicked: Agenda.removeTodo(todo.modelData)
                        }
                    }
                }
            }
        }

        Column {
            id: adding
            anchors.bottom: parent.bottom
            width: parent.width
            spacing: 6
            property bool dated: false
            property int target: 0
            readonly property var list: Agenda.lists[target] ?? Agenda.lists[0] ?? null

            Field {
                id: title
                width: parent.width
                icon: "add"
                hint: "Add a to-do"
                enabled: adding.list !== null
                onAccepted: {
                    if (!text.trim())
                        return;
                    Agenda.addTodo(text.trim(), adding.list, adding.dated ? root.selected : null);
                    text = "";
                    adding.dated = false;
                }
            }
            Row {
                spacing: 6
                Btn {
                    icon: "event"
                    text: "Due " + root.en.toString(root.selected, "d MMM")
                    active: adding.dated
                    onClicked: {
                        adding.dated = !adding.dated;
                        title.input.forceActiveFocus();
                    }
                }
                Btn {
                    visible: Agenda.lists.length > 1
                    icon: "list"
                    text: adding.list?.name ?? ""
                    onClicked: adding.target = (adding.target + 1) % Agenda.lists.length
                }
            }
        }
    }
}
