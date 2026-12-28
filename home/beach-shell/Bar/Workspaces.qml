// One dot per workspace of this screen, the current one is a pill.
// widgets.workspaces.count are always shown (on the screen they belong to),
// others appear while they are in use.
import QtQuick
import Quickshell.Hyprland
import qs.Common

BarItem {
    id: root
    readonly property var monitor: bar ? Hyprland.monitorFor(bar.screen) : null
    readonly property int current: monitor?.activeWorkspace?.id ?? 1
    readonly property var used: Hyprland.workspaces.values
    readonly property var ids: {
        const always = Array.from({ length: options.count ?? 3 }, (_, i) => i + 1);
        const elsewhere = used.filter(w => w.monitor && w.monitor !== monitor).map(w => w.id);
        const more = used.filter(w => w.id > always.length).map(w => w.id);
        return always.concat(more).filter(id => !elsewhere.includes(id)).concat(current > always.length ? [current] : []).filter((x, i, a) => a.indexOf(x) === i).sort((a, b) => a - b);
    }

    function go(target) {
        Hyprland.dispatch(`hl.dsp.focus({ workspace = ${JSON.stringify(target)} })`);
    }
    onScrolled: d => go(d > 0 ? "r-1" : "r+1")

    Row {
        spacing: 6
        anchors.verticalCenter: parent.verticalCenter
        Repeater {
            model: root.ids
            Rectangle {
                id: dot
                required property int modelData
                readonly property var ws: root.used.find(w => w.id === modelData) ?? null
                readonly property bool active: modelData === root.current
                width: active ? 34 : 14
                height: 14
                radius: Math.min(7, Theme.radius)
                color: ws?.urgent ? Theme.error : active ? Theme.primary : (ws?.toplevels.values.length ?? 0) > 0 ? Theme.secondary : Theme.outline
                Behavior on width { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: Theme.anim } }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.go(dot.modelData)
                }
            }
        }
    }
}
