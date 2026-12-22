// Small vertical meter next to a temperature icon.
import QtQuick
import qs.Common

Rectangle {
    property real value: 0
    property color tint: Theme.primary
    width: 5
    height: 16
    radius: Math.min(2, Theme.radius)
    color: Theme.outline
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: Math.round(parent.height * Math.max(0, Math.min(1, parent.value)))
        radius: parent.radius
        color: parent.tint
    }
}
