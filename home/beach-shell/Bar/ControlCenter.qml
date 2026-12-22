// The logo button
import QtQuick
import qs.Common

BarItem {
    tooltip: "Control center (Super+A)"
    icon: Config.logo ? "" : "tune"
    onClicked: Ui.toggle("control-center", "", bar.screen)
    onRightClicked: Ui.toggle("settings", "", bar.screen)
    Image {
        visible: Config.logo
        anchors.verticalCenter: parent.verticalCenter
        width: 24
        height: 24
        sourceSize: Qt.size(48, 48)
        source: Config.logo
    }
}
