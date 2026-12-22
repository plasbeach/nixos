import QtQuick
import qs.Common
import qs.Widgets

Panel {
    id: root
    place: "left"
    property int offset: 0 // months from now
    readonly property date today: new Date()
    readonly property date first: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    readonly property int lead: (first.getDay() + 6) % 7 // weeks start on Monday
    implicitWidth: 7 * 44
    implicitHeight: col.implicitHeight

    Keys.onLeftPressed: offset--
    Keys.onRightPressed: offset++

    Column {
        id: col
        spacing: 8
        Item {
            width: root.implicitWidth
            height: 34
            Btn { icon: "chevron_left"; onClicked: root.offset-- }
            Label {
                anchors.centerIn: parent
                text: Qt.locale("en_US").toString(root.first, "MMMM yyyy")
                color: Theme.primary
                MouseArea { anchors.fill: parent; onClicked: root.offset = 0 }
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
                    width: 44
                    height: 34
                    radius: Theme.radius * 0.6
                    color: now ? Theme.secondary : "transparent"
                    Label {
                        anchors.centerIn: parent
                        text: day.date.getDate()
                        color: day.now ? "white" : day.date.getMonth() === root.first.getMonth() ? Theme.text : Theme.outline
                    }
                }
            }
        }
    }
}
