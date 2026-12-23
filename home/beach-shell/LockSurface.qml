// What the lock screen looks like. `auth` is lock.qml.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.UPower
import qs.Common
import qs.Services
import qs.Widgets

WlSessionLockSurface {
    id: root
    required property var auth
    readonly property var conf: Config.data.lock
    color: Theme.surface

    // A tiny copy of the wallpaper stretched over the screen: a free blur
    Image {
        anchors.fill: parent
        source: Config.wallpaper ? "file://" + Config.wallpaper : ""
        sourceSize.width: 48
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }
    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.surface, 0.55)
    }
    Image {
        anchors.fill: parent
        visible: Config.data.look.scanlines
        source: Qt.resolvedUrl("scanlines.svg")
        fillMode: Image.Tile
        smooth: false
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 60
        spacing: 8
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.locale("en_US").toString(clock.date, root.conf.clockFormat)
            font.pixelSize: 96
            color: Theme.primary
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.locale("en_US").toString(clock.date, root.conf.dateFormat)
            font.pixelSize: 32
            color: Theme.dim
        }
    }
    Logo {
        id: logo
        visible: root.conf.logo && Config.logo
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -20
        width: Math.min(root.conf.logoSize, parent.height * 0.4)
        height: width
    }

    // What is playing: music, a video... (`lock.media`)
    Row {
        id: media
        visible: root.conf.media && Music.playing && Music.title
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: entry.top
        anchors.bottomMargin: 28
        spacing: 16
        Image {
            visible: status === Image.Ready
            // videos have wide pictures
            width: Math.min(128, implicitHeight ? height * implicitWidth / implicitHeight : height)
            height: 72
            source: media.visible ? Music.player?.trackArtUrl ?? "" : ""
            sourceSize.height: 144
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Label {
                width: Math.min(implicitWidth, 480)
                text: Music.title
                color: Theme.primary
                font.pixelSize: Math.round(Theme.size * 1.25)
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }
            Label {
                width: Math.min(implicitWidth, 480)
                visible: text
                text: [Music.artist, Music.player?.trackAlbum].filter(x => x).join(" - ")
                color: Theme.dim
            }
        }
    }

    Column {
        id: entry
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - 220
        spacing: 14
        Field {
            id: field
            anchors.horizontalCenter: parent.horizontalCenter
            width: 360
            height: 48
            password: true
            icon: root.auth.busy ? "hourglass_top" : "lock"
            hint: root.auth.busy ? "Checking..." : "Password"
            border.width: Theme.border
            border.color: root.auth.failed ? Theme.error : Theme.primary
            input.focus: true
            input.readOnly: root.auth.busy
            // the same password on every screen
            onTextChanged: root.auth.password = text
            onAccepted: root.auth.submit()
            Keys.onEscapePressed: text = ""
            Component.onCompleted: input.forceActiveFocus()
            Connections {
                target: root.auth
                function onPasswordChanged() {
                    if (field.text !== root.auth.password)
                        field.text = root.auth.password;
                }
                function onFailedChanged() {
                    if (root.auth.failed)
                        shake.restart();
                }
            }
            transform: Translate { id: shift }
            SequentialAnimation {
                id: shake
                loops: 3
                NumberAnimation { target: shift; property: "x"; to: 8; duration: 40 }
                NumberAnimation { target: shift; property: "x"; to: -8; duration: 80 }
                NumberAnimation { target: shift; property: "x"; to: 0; duration: 40 }
            }
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            height: 20
            text: root.auth.message
            color: Theme.error
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 24
            Label { text: Layout.short; visible: text; color: Theme.dim }
            Label {
                visible: UPower.displayDevice?.isLaptopBattery ?? false
                text: `${Math.round((UPower.displayDevice?.percentage ?? 0) * 100)}%`
                color: Theme.dim
            }
        }
    }
}
