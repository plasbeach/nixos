// Notifications on screen.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.Common
import qs.Services
import qs.Widgets

PanelWindow {
    id: root
    readonly property var conf: Config.data.notifications

    screen: Ui.focusedScreen()
    visible: Notifs.popups.length > 0
    WlrLayershell.namespace: "beach-notification"
    WlrLayershell.layer: WlrLayer.Overlay
    anchors {
        top: Config.data.bar.position !== "bottom"
        bottom: Config.data.bar.position === "bottom"
        right: root.conf.position === "right"
        left: root.conf.position === "left"
    }
    margins { top: 8; bottom: 8; left: 8; right: 8 }
    implicitWidth: conf.width
    implicitHeight: Math.max(1, column.implicitHeight)
    exclusiveZone: 0
    color: "transparent"

    Column {
        id: column
        width: parent.width
        spacing: 8
        Repeater {
            model: ScriptModel { values: Notifs.popups }
            Card {
                id: card
                required property var modelData
                width: column.width
                implicitHeight: inner.implicitHeight
                NotifCard {
                    id: inner
                    width: parent.width
                    framed: true
                    notif: card.modelData
                    onClosed: card.modelData?.dismiss()
                }
                HoverHandler { id: over }
                Timer {
                    // critical ones stay until clicked
                    running: !over.hovered && !inner.critical
                    interval: card.modelData?.expireTimeout > 0 ? card.modelData.expireTimeout : root.conf.timeout
                    onTriggered: card.modelData.transient ? card.modelData.expire() : Notifs.hide(card.modelData)
                }
                NumberAnimation on opacity { from: 0; to: 1; duration: Theme.anim }
            }
        }
    }
}
