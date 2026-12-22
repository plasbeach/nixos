import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.Common
import qs.Widgets

Row {
    id: root
    property var bar
    property string name
    readonly property bool themed: Config.data.widgets.tray?.themed ?? true
    readonly property bool shown: SystemTray.items.values.length > 0
    height: bar ? bar.barHeight : 40
    spacing: 8
    leftPadding: 4
    rightPadding: 4

    Repeater {
        model: SystemTray.items
        Item {
            id: item
            required property var modelData
            width: 22
            height: root.height
            TintedIcon {
                visible: root.themed
                anchors.centerIn: parent
                width: 20
                height: 20
                source: root.themed ? item.modelData.icon : ""
                // its icon is the sync state itself
                statusIcon: /nextcloud/i.test(item.modelData.id + item.modelData.title)
            }
            Image {
                visible: !root.themed
                anchors.centerIn: parent
                width: 20
                height: 20
                sourceSize: Qt.size(40, 40)
                source: item.modelData.icon
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor
                onClicked: e => {
                    if (e.button === Qt.MiddleButton)
                        item.modelData.secondaryActivate();
                    else if (item.modelData.hasMenu && (e.button === Qt.RightButton || item.modelData.onlyMenu))
                        Ui.showMenu(item.modelData, item.mapToItem(null, 11, 0).x, root.bar);
                    else
                        item.modelData.activate();
                }
                onWheel: w => item.modelData.scroll(w.angleDelta.y, false)
            }
        }
    }
}
