// Volume / brightness indicator.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Common
import qs.Widgets

LazyLoader {
    id: root
    property string icon
    property real value
    property string label
    property Connections events: Connections {
        target: Ui
        function onOsd(icon, value, label) {
            root.icon = icon;
            root.value = value;
            root.label = label;
            root.active = true;
            root.hide.restart();
        }
    }
    property Timer hide: Timer {
        interval: 1400
        onTriggered: root.active = false
    }

    PanelWindow {
        screen: Ui.focusedScreen()
        WlrLayershell.namespace: "beach-osd"
        WlrLayershell.layer: WlrLayer.Overlay
        anchors.bottom: true
        margins.bottom: 90
        exclusiveZone: 0
        implicitWidth: 320
        implicitHeight: 56
        color: "transparent"
        mask: Region {}

        Card {
            anchors.fill: parent
            Icon {
                id: glyph
                x: 16
                anchors.verticalCenter: parent.verticalCenter
                name: root.icon
                size: 26
            }
            Slide {
                visible: root.value >= 0
                anchors.left: glyph.right
                anchors.leftMargin: 14
                anchors.right: label.left
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                value: root.value
            }
            Label {
                id: label
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                width: root.value >= 0 ? 48 : 240
                horizontalAlignment: Text.AlignRight
                text: root.label
            }
        }
    }
}
