pragma Singleton
// Windows, most recently used first (for the window switcher).
import QtQuick
import Quickshell
import Quickshell.Wayland

Singleton {
    id: root
    property var order: []
    readonly property var windows: {
        const all = ToplevelManager.toplevels.values;
        return order.filter(w => all.includes(w)).concat(all.filter(w => !order.includes(w)));
    }

    function note() {
        const w = ToplevelManager.activeToplevel;
        if (w)
            order = [w].concat(order.filter(x => x !== w && ToplevelManager.toplevels.values.includes(x)));
    }
    Connections {
        target: ToplevelManager
        function onActiveToplevelChanged() { root.note(); }
    }
    Component.onCompleted: note()
}
