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
    // Middle of the bar widget the panel was opened from, it opens there.
    // -1: opened by a shortcut, it goes to its own `place`.
    property real pointX: -1
    property real clickX: -1 // set by the widget during a click
    property bool dnd: false
    property bool awake: false
    property bool barHidden: false // until the next login, see Bar/Bar.qml

    signal again // the open panel's shortcut was pressed again
    signal fractalHome // the fractal wallpaper goes back to its start
    signal tutorial // start Tutorial.qml
    signal osd(string icon, real value, string label)

    function focusedScreen() {
        const name = Hyprland.focusedMonitor?.name;
        return Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0];
    }

    function open(name, argument, onScreen) {
        // a panel changing its own page stays where it is
        if (clickX >= 0 || panel !== name)
            pointX = clickX;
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
        clickX = x + bar.gap;
        toggle("tray-menu", item.id, bar.screen);
        clickX = -1;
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
