// Edits ~/.config/beach-shell/config.json. Everything applies as you click;
// what isn't here is in that file (config.json in the repo lists it all).
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets

Panel {
    id: root
    implicitWidth: 760
    implicitHeight: Math.min(col.implicitHeight, 960)

    // Everything that can go on the bar
    readonly property var allWidgets: ["launcher", "wallpaper", "clock", "agenda", "todo", "workspaces", "window-title", "media", "visualizer", "cpu", "cpu-temp", "gpu-temp", "ram", "tray", "notifications", "network", "bluetooth", "volume", "brightness", "battery", "keyboard", "control-center", "settings", "session", "spacer"].concat(Object.keys(Config.data.custom).map(c => "custom:" + c))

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
    // One of the 5 colours of the custom profile
    property string colour: "primary"
    component Swatch: Rectangle {
        id: swatch
        property string name
        property string key
        width: 98
        height: 34
        radius: Theme.radius * 0.6
        color: Colours.custom[key]
        border.width: root.colour === key ? 3 : 1
        border.color: root.colour === key ? Theme.text : Theme.outline
        Label {
            anchors.centerIn: parent
            text: swatch.name
            color: Colours.on(String(swatch.color), "#000000")
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.colour = swatch.key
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
                        icon: "school"
                        text: "Tutorial"
                        onClicked: {
                            Ui.close();
                            Ui.tutorial();
                        }
                    }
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
            Line {
                name: ""
                Btn {
                    icon: "palette"
                    text: "Your own"
                    active: Theme.profile === "custom"
                    onClicked: Colours.useCustom()
                }
                Btn {
                    icon: "wallpaper"
                    text: "From the wallpaper"
                    active: Theme.profile === "wallpaper"
                    onClicked: Config.set("profile", "wallpaper")
                }
            }
            Line {
                visible: Theme.profile === "custom"
                name: "Your colours"
                Swatch { name: "Main"; key: "primary" }
                Swatch { name: "Second"; key: "secondary" }
                Swatch { name: "Third"; key: "tertiary" }
                Swatch { name: "Back"; key: "background" }
                Swatch { name: "Text"; key: "text" }
            }
            ColorPicker {
                visible: Theme.profile === "custom"
                x: 200
                width: parent.width - x - 20
                value: Colours.custom[root.colour]
                onPicked: c => {
                    pickSave.colour = c;
                    pickSave.start();
                }
                Timer {
                    id: pickSave
                    property string colour
                    interval: 40
                    onTriggered: Config.set(`colors.${root.colour}`, colour)
                }
            }
            Line {
                name: "Wallpaper"
                Btn {
                    icon: "all_inclusive"
                    text: "Fractal"
                    active: Config.fractal
                    onClicked: Ui.toggle("fractal")
                }
                Btn {
                    icon: "image"
                    text: "Picture"
                    active: !Config.fractal
                    onClicked: Ui.toggle("wallpaper")
                }
            }
            Number { name: "Rounding"; key: "look.radius"; from: 0; to: 24; unit: " px" }
            Number { name: "Border"; key: "look.border"; from: 0; to: 6; unit: " px" }
            Number { name: "Panel opacity"; key: "look.panelOpacity"; from: 0.5; to: 1; step: 0.01 }
            Choice { name: "Scanlines"; key: "look.scanlines"; options: [["On", true], ["Off", false]] }

            Heading { text: "Font" }
            FontPicker { width: parent.width }
            Number { name: "Text size"; key: "font.size"; from: 10; to: 24; unit: " px" }
            Choice { name: "Terminal"; key: "font.terminal"; options: [["Same font", true], ["Keep its own", false]] }

            Heading { text: "Mouse cursor" }
            CursorPicker { width: parent.width }
            Number { name: "Cursor size"; key: "cursor.size"; from: 16; to: 64; step: 4; unit: " px" }

            Heading { text: "Bar" }
            Choice { name: "Position"; key: "bar.position"; options: [["Top", "top"], ["Bottom", "bottom"]] }
            Choice { name: "Style"; key: "bar.floating"; options: [["Edge to edge", false], ["Floating", true]] }
            Number { name: "Height"; key: "bar.height"; from: 26; to: 60; unit: " px" }
            Number { name: "Bar rounding"; key: "bar.radius"; from: 0; to: 30; unit: " px" }
            Number { name: "Bar opacity"; key: "bar.opacity"; from: 0; to: 1; step: 0.01 }
            Line {
                name: "Logo"
                Btn {
                    icon: "image"
                    text: "Choose image"
                    active: !!Config.data.widgets["control-center"].image
                    onClicked: {
                        Ui.launch(["beach", "logo"]);
                        Ui.close();
                    }
                }
                Btn {
                    text: "plasbeach"
                    active: !Config.data.widgets["control-center"].image
                    onClicked: Config.set("widgets.control-center.image", undefined)
                }
            }
            Line {
                name: "Your picture"
                Btn {
                    icon: "image"
                    text: "Choose image"
                    active: !!Config.data.user.picture
                    onClicked: {
                        Ui.launch(["beach", "picture"]);
                        Ui.close();
                    }
                }
                Btn {
                    text: "Same as the logo"
                    active: !Config.data.user.picture
                    onClicked: Config.set("user.picture", undefined)
                }
            }
            Choice { name: "App icons"; key: "widgets.tray.themed"; options: [["Theme colours", true], ["Their own", false]] }
            Number { name: "Logo size"; key: "widgets.control-center.size"; from: 16; to: 56; unit: " px" }
            BarEditor { name: "Left"; key: "left"; all: root.allWidgets; width: parent.width }
            BarEditor { name: "Center"; key: "center"; all: root.allWidgets; width: parent.width }
            BarEditor { name: "Right"; key: "right"; all: root.allWidgets; width: parent.width }

            Heading { text: "Night light" }
            Choice { name: "Every evening"; key: "nightLight.auto"; options: [["On", true], ["Off", false]] }
            Number { name: "From"; key: "nightLight.from"; from: 0; to: 23; unit: ":00" }
            Number { name: "To"; key: "nightLight.to"; from: 0; to: 23; unit: ":00" }
            Number { name: "Warmth"; key: "nightLight.temperature"; from: 2500; to: 6000; step: 100; unit: " K" }

            Heading { visible: Leds.available; text: "Fan and case lights" }
            Choice { visible: Leds.available; name: "Lights"; key: "leds.style"; options: [["Gradient", "gradient"], ["One colour", "solid"], ["Off", "off"], ["OpenRGB app", "manual"]] }
            Number { visible: Leds.available; name: "Brightness"; key: "leds.brightness"; from: 5; to: 100; step: 5; unit: "%" }

            Heading { text: "Music visualizer" }
            Choice { name: "On the bar"; key: "visualizer.bar"; options: [["On", true], ["Off", false]] }
            Choice { name: "On the wallpaper"; key: "visualizer.desktop"; options: [["On", true], ["Off", false]] }

            Heading { text: "Behaviour" }
            Choice { name: "On the lock screen"; key: "lock.media"; options: [["Show what is playing", true], ["Hide it", false]] }
            Number { name: "Lock after"; key: "idle.lock"; from: 0; to: 1800; step: 60; unit: " s" }
            Number { name: "Screen off after"; key: "idle.screenOff"; from: 0; to: 3600; step: 60; unit: " s" }
            Number { name: "Sleep on battery"; key: "idle.sleep"; from: 0; to: 3600; step: 60; unit: " s" }
            Number { name: "Battery low at"; key: "battery.low"; from: 5; to: 50; unit: "%" }
            Number { name: "Notifications stay"; key: "notifications.timeout"; from: 1000; to: 20000; step: 500; unit: " ms" }
            Choice { name: "Notifications side"; key: "notifications.position"; options: [["Left", "left"], ["Right", "right"]] }
        }
    }
}
