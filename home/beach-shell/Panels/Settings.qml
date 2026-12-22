// Edits ~/.config/beach-shell/config.json. Everything applies as you click;
// what isn't here is in that file (config.json in the repo lists it all).
import QtQuick
import Quickshell
import qs.Common
import qs.Widgets

Panel {
    id: root
    implicitWidth: 760
    implicitHeight: Math.min(col.implicitHeight, 960)

    // Everything that can go on the bar
    readonly property var allWidgets: ["launcher", "wallpaper", "clock", "workspaces", "window-title", "media", "cpu", "cpu-temp", "gpu-temp", "ram", "tray", "notifications", "network", "bluetooth", "volume", "brightness", "battery", "keyboard", "control-center", "settings", "session", "spacer"].concat(Object.keys(Config.data.custom).map(c => "custom:" + c))

    component Line: Item {
        id: line
        property string name
        default property alias content: slot.data
        width: parent.width
        height: 34
        Label {
            text: line.name
            height: parent.height
            color: Theme.dim
        }
        Row {
            id: slot
            x: 200
            width: parent.width - x
            height: parent.height
            spacing: 6
        }
    }
    component Number: Line {
        id: num
        property string key
        property real from: 0
        property real to: 100
        property real step: 1
        property string unit: ""
        readonly property real value: num.key.split(".").reduce((o, k) => o?.[k], Config.data) ?? 0
        property real live: value
        Slide {
            width: 380
            anchors.verticalCenter: parent.verticalCenter
            value: (num.live - num.from) / (num.to - num.from)
            wheelStep: num.step / (num.to - num.from)
            onMoved: v => {
                const n = Math.round((num.from + v * (num.to - num.from)) / num.step) * num.step;
                num.live = Math.round(n * 100) / 100;
                save.restart();
            }
        }
        Label {
            height: 34
            text: `${num.live}${num.unit}`
        }
        Timer {
            id: save
            interval: 60
            onTriggered: {
                Config.set(num.key, num.live);
                num.live = Qt.binding(() => num.value);
            }
        }
    }
    component Choice: Line {
        id: choice
        property string key
        property var options // [[text, value], ...]
        readonly property var value: choice.key.split(".").reduce((o, k) => o?.[k], Config.data)
        Repeater {
            model: choice.options
            Btn {
                required property var modelData
                text: modelData[0]
                active: choice.value === modelData[1]
                onClicked: Config.set(choice.key, modelData[1])
            }
        }
    }
    component Heading: Label {
        height: 34
        color: Theme.primary
    }

    Flickable {
        anchors.fill: parent
        contentHeight: col.implicitHeight
        clip: true

        Column {
            id: col
            width: parent.width
            spacing: 6

            Item {
                width: parent.width
                height: 34
                Heading { text: "Settings" }
                Row {
                    anchors.right: parent.right
                    spacing: 6
                    Btn {
                        icon: "edit_note"
                        text: "Edit file"
                        onClicked: {
                            // xdg-open needs a file that exists
                            Config.save(Config.overrides);
                            Ui.launch(["xdg-open", Config.userFile]);
                            Ui.close();
                        }
                    }
                    Btn {
                        icon: "restart_alt"
                        text: "Defaults"
                        onClicked: Config.reset()
                    }
                }
            }
            Label {
                visible: Config.error
                width: parent.width
                text: Config.error
                color: Theme.error
            }

            Line {
                name: "Colours"
                Repeater {
                    model: Theme.profiles
                    Btn {
                        required property string modelData
                        text: modelData.replace(/^plasbeach-/, "")
                        active: Theme.profile === modelData
                        onClicked: Config.set("profile", modelData)
                    }
                }
            }
            Number { name: "Text size"; key: "font.size"; from: 10; to: 24; unit: " px" }
            Number { name: "Rounding"; key: "look.radius"; from: 0; to: 24; unit: " px" }
            Number { name: "Border"; key: "look.border"; from: 0; to: 6; unit: " px" }
            Number { name: "Panel opacity"; key: "look.panelOpacity"; from: 0.5; to: 1; step: 0.01 }
            Choice { name: "Scanlines"; key: "look.scanlines"; options: [["On", true], ["Off", false]] }

            Heading { text: "Bar" }
            Choice { name: "Position"; key: "bar.position"; options: [["Top", "top"], ["Bottom", "bottom"]] }
            Choice { name: "Style"; key: "bar.floating"; options: [["Edge to edge", false], ["Floating", true]] }
            Number { name: "Height"; key: "bar.height"; from: 26; to: 60; unit: " px" }
            Number { name: "Bar rounding"; key: "bar.radius"; from: 0; to: 30; unit: " px" }
            Number { name: "Bar opacity"; key: "bar.opacity"; from: 0; to: 1; step: 0.01 }
            BarEditor { name: "Left"; key: "left"; all: root.allWidgets; width: parent.width }
            BarEditor { name: "Center"; key: "center"; all: root.allWidgets; width: parent.width }
            BarEditor { name: "Right"; key: "right"; all: root.allWidgets; width: parent.width }

            Heading { text: "Behaviour" }
            Number { name: "Lock after"; key: "idle.lock"; from: 0; to: 1800; step: 60; unit: " s" }
            Number { name: "Screen off after"; key: "idle.screenOff"; from: 0; to: 3600; step: 60; unit: " s" }
            Number { name: "Notifications stay"; key: "notifications.timeout"; from: 1000; to: 20000; step: 500; unit: " ms" }
            Choice { name: "Notifications side"; key: "notifications.position"; options: [["Left", "left"], ["Right", "right"]] }
        }
    }
}
