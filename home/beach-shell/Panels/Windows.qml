// Window switcher: Super+Tab again (or Tab, arrows) moves, letting go of Super
// or Enter goes there.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Common
import qs.Services
import qs.Widgets

Panel {
    id: root
    property var windows: Recent.windows.slice() // fixed while the panel is open
    property int index: 0
    readonly property int columns: Math.min(4, Math.max(1, windows.length))
    implicitWidth: columns * 230 + (columns - 1) * 10
    implicitHeight: windows.length ? grid.implicitHeight : 40

    function move(d) {
        if (windows.length)
            index = (index + d + windows.length) % windows.length;
    }
    function go(w) {
        Ui.close();
        w?.activate();
    }

    Component.onCompleted: {
        windows = windows; // stop following
        move(1); // start on the previous window
    }
    Connections {
        target: Ui
        function onAgain() { root.move(1); }
    }
    Keys.onPressed: e => {
        if (e.key === Qt.Key_Tab || e.key === Qt.Key_Right)
            move(1);
        else if (e.key === Qt.Key_Backtab || e.key === Qt.Key_Left)
            move(-1);
        else if (e.key === Qt.Key_Down)
            move(columns);
        else if (e.key === Qt.Key_Up)
            move(-columns);
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
            go(windows[index]);
        else
            return;
        e.accepted = true;
    }
    Keys.onReleased: e => {
        if (e.key === Qt.Key_Super_L || e.key === Qt.Key_Super_R || e.key === Qt.Key_Meta)
            go(windows[index]);
    }

    Label {
        visible: root.windows.length === 0
        anchors.centerIn: parent
        text: "No windows"
        color: Theme.dim
    }
    Grid {
        id: grid
        columns: root.columns
        spacing: 10
        Repeater {
            model: root.windows
            Rectangle {
                id: cell
                required property var modelData
                required property int index
                readonly property bool current: index === root.index
                readonly property var entry: DesktopEntries.heuristicLookup(modelData.appId)
                width: 230
                height: 180
                radius: Theme.radius * 0.6
                color: current ? Theme.hover : Theme.container
                border.width: current ? Theme.border : 0
                border.color: Theme.tertiary

                ScreencopyView {
                    id: view
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 8
                    constraintSize: Qt.size(214, 130)
                    captureSource: cell.modelData
                }
                Image {
                    visible: !view.hasContent
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -16
                    width: 64
                    height: 64
                    sourceSize: Qt.size(128, 128)
                    source: Quickshell.iconPath(cell.entry?.icon ?? "", "application-x-executable")
                }
                Label {
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 10
                    x: 10
                    width: parent.width - 20
                    horizontalAlignment: Text.AlignHCenter
                    text: cell.modelData.title || cell.modelData.appId
                    color: cell.current ? Theme.hoverText : Theme.text
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.go(cell.modelData)
                }
            }
        }
    }
}
