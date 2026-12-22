// Dark box with the accent border and the scanlines: panels, popups, OSD.
import QtQuick
import qs.Common

Rectangle {
    default property alias content: inner.data

    radius: Theme.radius
    color: Theme.alpha(Theme.surface, Config.data.look.panelOpacity)

    Image {
        anchors.fill: parent
        anchors.margins: Theme.border
        visible: Config.data.look.scanlines
        source: Qt.resolvedUrl("../scanlines.svg")
        fillMode: Image.Tile
        smooth: false
    }
    Item {
        id: inner
        anchors.fill: parent
    }
    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: "transparent"
        border.width: Theme.border
        border.color: Theme.secondary
    }
}
