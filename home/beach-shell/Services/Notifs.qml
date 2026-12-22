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

    // What an app sends as a picture is a file or the name of an icon. Files are
    // loaded as files: the icon loader draws a checkerboard for the missing ones.
    function source(name) {
        name = name.replace(/^image:\/\/icon\//, "");
        if (name.startsWith("/"))
            return "file://" + encodeURI(name);
        return name.includes("://") ? name : Quickshell.iconPath(name, true);
    }

    function appIcon(n) {
        const entry = DesktopEntries.heuristicLookup(n.desktopEntry || n.appName);
        return source(n.appIcon) || source(entry?.icon ?? "");
    }

    // Some apps delete the picture right after sending it (Satty when it closes).
    // It is loaded at once here, and stays in memory as long as the notification
    // does. NotifCard has to ask for the same size to get it.
    Instantiator {
        model: server.trackedNotifications
        Image {
            required property var modelData
            source: root.source(modelData.image)
            sourceSize: Qt.size(80, 80)
            fillMode: Image.PreserveAspectFit
        }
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
