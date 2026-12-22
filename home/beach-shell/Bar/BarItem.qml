// Base of every bar widget: an icon and/or a text you can click and scroll.
// New widget: add Bar/MyThing.qml starting with BarItem { ... } and put
// "my-thing" in one of the bar lists of config.json.
import QtQuick
import Quickshell
import qs.Common
import qs.Widgets

Item {
    id: root
    property var bar // the bar window it is on
    property string name // "clock", "cpu-temp"...
    readonly property var options: Config.data.widgets[name] ?? ({})
    property bool shown: true // false takes it off the bar (no battery, nothing playing...)
    property string icon: ""
    property string text: ""
    property string tooltip: ""
    property color tint: Theme.primary
    property int gap: 6
    default property alias extra: row.data
    readonly property bool containsMouse: area.containsMouse
    signal clicked
    signal rightClicked
    signal scrolled(int direction)

    implicitWidth: row.implicitWidth + 8
    implicitHeight: bar ? bar.barHeight : 40

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 5
        anchors.bottomMargin: 5
        radius: Theme.radius * 0.6
        color: Theme.hover
        opacity: area.containsMouse ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.anim / 2 } }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: e => {
            // a panel opened by this click goes under the widget
            Ui.clickX = root.mapToItem(null, root.width / 2, 0).x + (root.bar?.gap ?? 0);
            e.button === Qt.RightButton ? root.rightClicked() : root.clicked();
            Ui.clickX = -1;
        }
        onWheel: w => root.scrolled(w.angleDelta.y > 0 ? 1 : -1)
    }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: root.gap
        Icon {
            visible: root.icon
            name: root.icon
            color: root.tint
            anchors.verticalCenter: parent.verticalCenter
        }
        Label {
            visible: root.text
            text: root.text
            color: root.tint
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    LazyLoader {
        active: root.tooltip && area.containsMouse && !Ui.panel
        PopupWindow {
            anchor.item: root
            anchor.edges: Config.data.bar.position === "bottom" ? Edges.Top : Edges.Bottom
            anchor.gravity: anchor.edges
            anchor.margins.bottom: -4
            visible: true
            color: "transparent"
            implicitWidth: tip.implicitWidth + 24
            implicitHeight: tip.implicitHeight + 16
            Card {
                anchors.fill: parent
                Label {
                    id: tip
                    anchors.centerIn: parent
                    text: root.tooltip
                }
            }
        }
    }
}
