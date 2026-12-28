// Short keybind tutorial: a card in the corner that waits until you have really
// pressed the shortcut, then goes on. Opens by itself on the first login of a
// generic install (BEACH_TUTORIAL, set in home/beach-shell.nix), and any time
// from the settings (Super+Z) or with `beach tutorial`. The shortcuts are in
// home/hypr/config/binds.lua.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.Common
import qs.Widgets

LazyLoader {
    id: root

    property int step: 0
    property bool done: false // the shortcut of this step was pressed
    property string lastWindow: ""
    property string newWindow: ""
    readonly property var current: steps[step]
    readonly property bool last: step === steps.length - 1

    // keys: [shortcut, what it does]. A step with `event` (a Hyprland event) or
    // `panel` (one of the shell's panels) goes on when that happens.
    readonly property var steps: [
        {
            title: "Welcome!",
            text: "Almost everything here is done from the keyboard, with the Super key (the one with the Windows logo). Let's try the main shortcuts, it takes a minute.",
            keys: []
        },
        {
            title: "Open a terminal",
            text: "Try it now:",
            keys: [["Super Enter", "terminal"]],
            event: "openwindow"
        },
        {
            title: "Find any app",
            text: "Type a few letters, then Enter to open it. It also does maths and searches the web.",
            keys: [["Super Space", "launcher"]],
            panel: "launcher"
        },
        {
            title: "Move between windows",
            text: "Windows share the screen by themselves. Open a second one, then go from one to the other:",
            keys: [["Super Arrows", "go to a window"], ["Super Shift Arrows", "move the window"], ["Super D", "maximize on / off"], ["3-finger Up", "fullscreen, on a touchpad"]],
            event: "focus"
        },
        {
            title: "Close a window",
            text: "There is no X button, so:",
            keys: [["Super Q", "close the window"]],
            event: "closewindow"
        },
        {
            title: "Use workspaces",
            text: "They are like extra screens, shown in the middle of the bar. Go to another one:",
            keys: [["Super Alt 1-3", "go to workspace 1-3"], ["Super Shift 1-3", "send the window there"], ["3-finger Left/Right", "previous / next one"], ["3-finger Down", "see them all"]],
            event: "workspacev2"
        },
        {
            title: "Set a window aside",
            text: "The scratchpad is a hidden workspace that opens over the others. Put a window in it, then show or hide it:",
            keys: [["Super Shift S", "put the window in it"], ["Super S", "show or hide it"]],
            event: "activespecial"
        },
        {
            title: "Wifi, sound, notifications",
            text: "For the music player, click the song title on the bar. The rest is in the control center:",
            keys: [["Super A", "control center"]],
            panel: "control-center"
        },
        {
            title: "That's it!",
            text: "A few more to remember. To see this again: Tutorial, in the settings.",
            keys: [
                ["Super W", "Firefox"],
                ["Super E", "files"],
                ["Super V", "clipboard history"],
                ["Super Shift P", "screenshot (or Print)"],
                ["Super R", "record an area, or stop"],
                ["Super Shift R", "record the whole screen"],
                ["Super O", "copy text from the screen"],
                ["Super Z", "settings, colours"],
                ["Super F", "fractal wallpaper"],
                ["Super H", "hide or show the bar"],
                ["Super L", "lock"],
                ["Super Alt C", "power off, log out"],
                ["Ctrl Space", "keyboard US / Swiss"]
            ]
        }
    ]

    function start() {
        go(0);
        active = true;
    }

    function go(n) {
        advance.stop();
        done = false;
        step = n;
    }

    function next() {
        if (last)
            finish();
        else
            go(step + 1);
    }

    function finish() {
        active = false;
        marker.setText("done\n");
    }

    function success() {
        if (!active || done)
            return;
        done = true;
        advance.start();
    }

    property Timer advance: Timer {
        interval: 1200
        onTriggered: root.next()
    }

    // Exists once the tutorial was finished or skipped
    property FileView marker: FileView {
        path: `${Quickshell.env("XDG_STATE_HOME") || Config.home + "/.local/state"}/beach-shell/tutorial-done`
        printErrors: false
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound && Quickshell.env("BEACH_TUTORIAL") === "1")
                root.start();
        }
    }

    property Connections panels: Connections {
        target: Ui
        function onTutorial() { root.start(); }
        function onPanelChanged() {
            if (Ui.panel && Ui.panel === root.current.panel)
                root.success();
        }
    }

    property Connections windows: Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "openwindow")
                root.newWindow = event.data.split(",")[0];
            if (event.name === "activewindowv2") {
                const w = event.data;
                if (!w || w === root.lastWindow)
                    return;
                // a window that just opened takes the focus: that one doesn't count
                const opened = w === root.newWindow;
                const moved = root.lastWindow !== "" && !opened;
                root.lastWindow = w;
                root.newWindow = "";
                if (moved && root.current.event === "focus")
                    root.success();
            } else if (event.name === root.current.event) {
                root.success();
            }
        }
    }

    PanelWindow {
        screen: Ui.focusedScreen()
        WlrLayershell.namespace: "beach-tutorial"
        WlrLayershell.layer: WlrLayer.Overlay // stays visible over the panels
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        anchors { bottom: true; left: true }
        margins { bottom: 16; left: 16 }
        exclusiveZone: 0
        implicitWidth: 30 * Theme.size
        implicitHeight: column.implicitHeight + 40
        color: "transparent"

        Card {
            anchors.fill: parent
            color: Theme.surface // readable over any window

            Column {
                id: column
                x: 20
                y: 20
                width: parent.width - 40
                spacing: 14

                Item {
                    width: parent.width
                    height: 28
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.current.title
                        color: Theme.primary
                        font.pixelSize: Theme.size * 1.5
                    }
                    Label {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: `${root.step + 1}/${root.steps.length}`
                        color: Theme.dim
                    }
                }
                Label {
                    width: parent.width
                    text: root.current.text
                    wrapMode: Text.WordWrap
                    elide: Text.ElideNone
                }
                Column {
                    visible: root.current.keys.length > 0
                    width: parent.width
                    spacing: 8
                    Repeater {
                        model: root.current.keys
                        Item {
                            id: line
                            required property var modelData
                            width: parent.width
                            height: 28
                            Row {
                                spacing: 6
                                Repeater {
                                    model: line.modelData[0].split(" ")
                                    Rectangle {
                                        required property string modelData
                                        width: Math.max(height, cap.implicitWidth + 16)
                                        height: 28
                                        radius: Theme.radius * 0.5
                                        color: Theme.container
                                        border.width: 1
                                        border.color: Theme.primary
                                        Label {
                                            id: cap
                                            anchors.centerIn: parent
                                            text: parent.modelData
                                        }
                                    }
                                }
                            }
                            Label {
                                x: 14.5 * Theme.size
                                width: parent.width - x
                                height: parent.height
                                text: line.modelData[1]
                                color: Theme.dim
                            }
                        }
                    }
                }
                Item {
                    width: parent.width
                    height: 34
                    Row {
                        visible: root.done
                        height: parent.height
                        spacing: 8
                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "check_circle"
                        }
                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Nice!"
                            color: Theme.primary
                        }
                    }
                    Btn {
                        visible: !root.done && !root.last
                        text: "Skip tutorial"
                        onClicked: root.finish()
                    }
                    Row {
                        anchors.right: parent.right
                        spacing: 8
                        Btn {
                            visible: root.step > 0
                            text: "Back"
                            onClicked: root.go(root.step - 1)
                        }
                        Btn {
                            text: root.last ? "Done" : root.step === 0 ? "Start" : "Next"
                            active: true
                            onClicked: root.next()
                        }
                    }
                }
            }
        }
    }
}
