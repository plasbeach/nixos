import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.UPower
import qs.Common
import qs.Services
import qs.Widgets

Column {
    id: root
    spacing: 12

    // ── You ─────────────────────────────────────────────────────────────
    Item {
        width: parent.width
        height: 48
        Avatar {
            id: avatar
            width: visible ? 48 : 0
            height: 48
        }
        Column {
            anchors.left: avatar.right
            anchors.leftMargin: avatar.visible ? 12 : 0
            anchors.verticalCenter: parent.verticalCenter
            Label { text: Quickshell.env("USER") ?? ""; color: Theme.primary }
            Label {
                color: Theme.dim
                text: {
                    const m = Math.floor(Stats.uptime / 60), h = Math.floor(m / 60);
                    return `up ${h >= 24 ? Math.floor(h / 24) + "d " : ""}${h % 24}h ${m % 60}m`;
                }
            }
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Btn { icon: "monitoring"; onClicked: Ui.arg = "system" }
            Btn { icon: "settings"; onClicked: Ui.open("settings", "", Ui.screen) }
            Btn { icon: "power_settings_new"; onClicked: Ui.open("session", "", Ui.screen) }
        }
    }

    // ── Toggles ─────────────────────────────────────────────────────────
    Grid {
        columns: 2
        spacing: 8
        readonly property real cell: (root.width - spacing) / 2
        Tile {
            width: parent.cell
            icon: Net.icon
            title: "Wifi"
            sub: Net.label
            on: Networking.wifiEnabled
            more: true
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
            onDetails: Ui.arg = "wifi"
        }
        Tile {
            readonly property var adapter: Bluetooth.defaultAdapter
            width: parent.cell
            icon: "bluetooth"
            title: "Bluetooth"
            sub: Bluetooth.devices.values.find(d => d.connected)?.name ?? (on ? "on" : "off")
            on: adapter?.enabled ?? false
            more: true
            onClicked: if (adapter) adapter.enabled = !adapter.enabled
            onDetails: Ui.arg = "bluetooth"
        }
        Tile {
            width: parent.cell
            icon: Ui.dnd ? "notifications_off" : "notifications"
            title: "Quiet"
            sub: Ui.dnd ? "no popups" : "off"
            on: Ui.dnd
            onClicked: Ui.dnd = !Ui.dnd
        }
        Tile {
            width: parent.cell
            icon: "coffee"
            title: "Keep awake"
            sub: Ui.awake ? "never locks" : "off"
            on: Ui.awake
            onClicked: Ui.awake = !Ui.awake
        }
        Tile {
            width: parent.cell
            icon: "nightlight"
            title: "Night light"
            sub: NightLight.on ? "warmer screen" : NightLight.conf.auto ? `from ${NightLight.conf.from}:00` : "off"
            on: NightLight.on
            onClicked: NightLight.toggle()
        }
        Tile {
            width: parent.cell
            icon: Recorder.recording ? "stop_circle" : "videocam"
            title: Recorder.recording ? "Stop" : "Record"
            sub: Recorder.recording ? Recorder.time : "pick an area"
            on: Recorder.recording
            onClicked: {
                Ui.close();
                Recorder.toggle("region");
            }
        }
        Tile {
            width: parent.cell
            icon: "document_scanner"
            title: "Copy text"
            sub: "from the screen"
            onClicked: {
                Ui.close();
                Quickshell.execDetached(["beach", "ocr"]);
            }
        }
        Tile {
            visible: Phone.available
            width: parent.cell
            icon: "smartphone"
            title: Phone.name || "Phone"
            sub: !Phone.name ? "not connected" : Phone.charge >= 0 ? `${Phone.charge}%` : "connected"
            on: !!Phone.name
            onClicked: {
                Ui.launch(["kdeconnect-app"]);
                Ui.close();
            }
            Timer {
                running: Phone.available
                interval: 10000
                repeat: true
                triggeredOnStart: true
                onTriggered: Phone.refresh()
            }
        }
    }

    // ── Power profile ───────────────────────────────────────────────────
    Row {
        id: power
        spacing: 8
        readonly property var modes: [
            { icon: "eco", text: "Saver", value: PowerProfile.PowerSaver },
            { icon: "balance", text: "Normal", value: PowerProfile.Balanced },
            { icon: "rocket_launch", text: "Fast", value: PowerProfile.Performance }
        ].filter(m => m.value !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile)
        Repeater {
            model: power.modes
            Btn {
                required property var modelData
                width: (root.width - (power.modes.length - 1) * 8) / power.modes.length
                icon: modelData.icon
                text: modelData.text
                active: PowerProfiles.profile === modelData.value
                onClicked: PowerProfiles.profile = modelData.value
            }
        }
    }

    // ── Sliders ─────────────────────────────────────────────────────────
    Row {
        spacing: 8
        Btn { icon: Audio.icon; onClicked: Audio.toggleMute() }
        Slide {
            width: root.width - 34 * 2 - 16
            anchors.verticalCenter: parent.verticalCenter
            value: Audio.muted ? 0 : Audio.volume
            onMoved: v => Audio.set(v)
        }
        Btn { icon: "chevron_right"; onClicked: Ui.arg = "audio" }
    }
    Row {
        visible: Brightness.available
        spacing: 8
        Btn { icon: "brightness_6" }
        Slide {
            width: root.width - 34 - 8
            anchors.verticalCenter: parent.verticalCenter
            value: Brightness.value
            onMoved: v => Brightness.set(v)
        }
    }

    Player { width: parent.width }

    // ── Notifications ───────────────────────────────────────────────────
    Item {
        width: parent.width
        height: 34
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: Notifs.all.length ? "Notifications" : "No notifications"
            color: Notifs.all.length ? Theme.primary : Theme.dim
        }
        Btn {
            visible: Notifs.all.length > 0
            anchors.right: parent.right
            icon: "clear_all"
            text: "Clear"
            onClicked: Notifs.clear()
        }
    }
    ListView {
        width: parent.width
        height: Math.min(360, contentHeight)
        visible: count > 0
        clip: true
        spacing: 6
        model: ScriptModel { values: Notifs.all }
        delegate: NotifCard {
            required property var modelData
            width: ListView.view.width
            notif: modelData
            onClosed: modelData?.dismiss()
        }
    }
}
