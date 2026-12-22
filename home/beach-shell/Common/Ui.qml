pragma Singleton
// What is open right now. A panel is a file in Panels/: Ui.toggle("launcher")
// opens Panels/Launcher.qml, so a new file there is a new panel.
import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    property string panel: ""
    property string arg: ""
    property var screen: null
    property var menu: null // tray menu shown by Panels/TrayMenu.qml
    property real pointX: 0 // where panels with place "point" open
    property bool dnd: false
    property bool awake: false

    signal again // the open panel's shortcut was pressed again
    signal tutorial // start Tutorial.qml
    signal osd(string icon, real value, string label)

    function focusedScreen() {
        const name = Hyprland.focusedMonitor?.name;
        return Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0];
    }

    function open(name, argument, onScreen) {
        screen = onScreen ?? focusedScreen();
        arg = argument ?? "";
        panel = name;
    }

    function close() {
        panel = "";
    }

    function toggle(name, argument, onScreen) {
        const a = argument ?? "";
        if (panel !== name || a !== arg)
            open(name, a, onScreen);
        else if (name === "windows")
            again();
        else
            close();
    }

    function showMenu(item, x, bar) {
        menu = item.menu;
        pointX = x + bar.gap;
        toggle("tray-menu", item.id, bar.screen);
    }

    // "control-center" -> "ControlCenter"
    function fileName(name) {
        return name.split("-").map(w => w.charAt(0).toUpperCase() + w.slice(1)).join("");
    }

    // Start a program the way the keybinds do (own systemd scope, right workspace)
    function launch(command) {
        Quickshell.execDetached(["hypr-launch"].concat(command));
    }

    function sh(command) {
        launch(["sh", "-c", command]);
    }
}
