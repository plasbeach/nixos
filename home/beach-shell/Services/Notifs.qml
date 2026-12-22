pragma Singleton
// Notification server. `all` is the history shown in the control center,
// `popups` the ones on screen.
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.Common

Singleton {
    id: root

    readonly property var all: server.trackedNotifications.values.slice().reverse()
    property var popups: []
    property bool unread: false

    function hide(n) {
        popups = popups.filter(x => x !== n);
    }

    function clear() {
        popups = [];
        for (const n of server.trackedNotifications.values.slice())
            n.dismiss();
        unread = false;
    }

    function icon(n) {
        if (n.image)
            return n.image;
        const entry = DesktopEntries.heuristicLookup(n.desktopEntry || n.appName);
        return Quickshell.iconPath(n.appIcon || entry?.icon || "", true);
    }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true;
            n.closed.connect(() => root.hide(n));
            if (n.lastGeneration)
                return;
            root.unread = true;
            if (!Ui.dnd || n.urgency === NotificationUrgency.Critical)
                root.popups = [n].concat(root.popups).slice(0, Config.data.notifications.max);
        }
    }
}
