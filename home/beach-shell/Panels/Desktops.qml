// Desktop menu (3-finger swipe down): the workspaces as small screens with their
// windows where they really are. The empty ones are left out. Click, arrows +
// Enter goes there, and a number goes to that workspace even if it is empty.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Common
import qs.Widgets

Panel {
    id: root
    readonly property var monitor: Hyprland.monitorFor(Ui.screen)
    readonly property int current: monitor?.activeWorkspace?.id ?? 1
    // The workspaces with windows; named ones (gaming) have negative ids: at the end
    readonly property var desktops: Hyprland.workspaces.values
        .filter(w => !w.name.startsWith("special") && (!w.monitor || w.monitor === monitor) && w.toplevels.values.length)
        .sort((a, b) => (a.id < 0) - (b.id < 0) || a.id - b.id)
    property int index: 0
    readonly property int columns: Math.min(4, Math.max(1, desktops.length))
    readonly property real cellWidth: Math.min(300, ((Ui.screen?.width ?? 1920) - 80) / columns - 10)
    readonly property real ratio: (Ui.screen?.height ?? 1200) / (Ui.screen?.width ?? 1920)

    implicitWidth: columns * (cellWidth + 10) - 10
    implicitHeight: desktops.length ? grid.implicitHeight : 40

    function select() {
        index = Math.max(0, desktops.findIndex(d => d.id === current));
    }
    function go(d) {
        Ui.close();
        if (d && d.id !== current)
            Hyprland.dispatch(`hl.dsp.focus({ workspace = ${d.id > 0 ? d.id : JSON.stringify("name:" + d.name)} })`);
    }

    onCurrentChanged: select() // swiping left or right with the menu open
    Component.onCompleted: {
        Hyprland.refreshWorkspaces();
        Hyprland.refreshToplevels(); // where the windows are
        select();
    }
    Keys.onPressed: e => {
        const n = desktops.length;
        if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9) {
            go({ id: e.key - Qt.Key_0 });
        } else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab)
            index = (index + 1) % Math.max(1, n);
        else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab)
            index = Math.max(0, index + n - 1) % Math.max(1, n);
        else if (e.key === Qt.Key_Down)
            index = Math.max(0, Math.min(n - 1, index + columns));
        else if (e.key === Qt.Key_Up)
            index = Math.max(0, index - columns);
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
            go(desktops[index]);
        else
            return;
        e.accepted = true;
    }

    Label {
        visible: !root.desktops.length
        anchors.centerIn: parent
        text: "No windows open"
        color: Theme.dim
    }
    Grid {
        id: grid
        columns: root.columns
        spacing: 10
        Repeater {
            model: root.desktops
            Rectangle {
                id: cell
                required property var modelData
                required property int index
                readonly property bool selected: index === root.index
                readonly property bool here: modelData.id === root.current
                readonly property var windows: modelData.toplevels.values
                width: root.cellWidth
                height: mini.height + 46
                radius: Theme.radius * 0.6
                color: selected ? Theme.hover : Theme.container
                border.width: selected ? Theme.border : 0
                border.color: Theme.tertiary

                Rectangle {
                    id: mini
                    readonly property real zoom: width / (Ui.screen?.width ?? 1920)
                    x: 8
                    y: 8
                    width: parent.width - 16
                    height: Math.round(width * root.ratio)
                    color: Theme.surface
                    clip: true
                    Repeater {
                        model: cell.windows
                        Rectangle {
                            id: win
                            required property var modelData
                            readonly property var info: modelData.lastIpcObject ?? ({})
                            // the list of apps loads in the background: look again once it is there
                            readonly property var entry: DesktopEntries.applications.values.length ? DesktopEntries.heuristicLookup(info.class ?? "") : null
                            x: ((info.at?.[0] ?? 0) - (root.monitor?.x ?? 0)) * mini.zoom
                            y: ((info.at?.[1] ?? 0) - (root.monitor?.y ?? 0)) * mini.zoom
                            z: info.fullscreen ? 2 : info.floating ? 1 : 0
                            width: Math.max(24, (info.size?.[0] ?? 0) * mini.zoom)
                            height: Math.max(24, (info.size?.[1] ?? 0) * mini.zoom)
                            color: Theme.container
                            border.width: 1
                            border.color: modelData.urgent ? Theme.error : Theme.secondary
                            clip: true
                            ScreencopyView {
                                id: view
                                anchors.fill: parent
                                anchors.margins: 1
                                captureSource: win.modelData.wayland
                            }
                            Image {
                                readonly property real side: Math.min(40, win.width - 6, win.height - 6)
                                anchors.centerIn: parent
                                width: side
                                height: side
                                sourceSize: Qt.size(80, 80)
                                source: Quickshell.iconPath(win.entry?.icon ?? "", "application-x-executable")
                            }
                        }
                    }
                }
                Label {
                    x: 12
                    y: mini.height + 8
                    height: 38
                    width: parent.width - 24
                    text: {
                        const names = cell.windows.map(w => w.title).filter(t => t);
                        return names.length ? `${cell.modelData.name}  ${names.join(", ")}` : cell.modelData.name;
                    }
                    color: cell.here ? Theme.primary : cell.selected ? Theme.hoverText : Theme.text
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: root.index = cell.index
                    onClicked: root.go(cell.modelData)
                }
            }
        }
    }
}
