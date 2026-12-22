// Slider, 0 to 1. `moved(v)` while dragging or scrolling.
import QtQuick
import qs.Common

Item {
    id: root
    property real value: 0
    property real wheelStep: 0.05
    signal moved(real v)

    implicitHeight: 22
    implicitWidth: 200

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 8
        radius: Math.min(4, Theme.radius)
        color: Theme.outline
        Rectangle {
            width: Math.max(height, parent.width * Math.max(0, Math.min(1, root.value)))
            height: parent.height
            radius: parent.radius
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Theme.secondary }
                GradientStop { position: 1; color: Theme.primary }
            }
        }
    }
    Rectangle {
        x: (parent.width - width) * Math.max(0, Math.min(1, root.value))
        anchors.verticalCenter: parent.verticalCenter
        width: 10
        height: 20
        radius: Math.min(3, Theme.radius)
        color: Theme.hoverText
    }
    MouseArea {
        anchors.fill: parent
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        function send(x) {
            root.moved(Math.max(0, Math.min(1, x / width)));
        }
        onPressed: e => send(e.x)
        onPositionChanged: e => send(e.x)
        onWheel: w => root.moved(Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? 1 : -1) * root.wheelStep)))
    }
}
