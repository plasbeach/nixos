// The logo button: the plasbeach logo in the colours of the profile, or your
// own image as it is:
//   "control-center": { "image": "~/Pictures/me.png", "size": 28 }
import QtQuick
import QtQuick.Window
import qs.Common
import qs.Widgets

BarItem {
    id: root
    readonly property string own: Config.expand(options.image)
    readonly property real size: Math.min(options.size ?? 28, height)

    tooltip: "Control center (Super+A)"
    icon: image.visible || logo.visible ? "" : "tune"
    onClicked: Ui.toggle("control-center", "", bar.screen)
    onRightClicked: Ui.toggle("settings", "", bar.screen)

    Image {
        id: image
        visible: root.own && status === Image.Ready
        anchors.verticalCenter: parent.verticalCenter
        height: root.size
        // wide images keep their shape, up to a point
        width: implicitHeight ? Math.min(height * implicitWidth / implicitHeight, height * 5) : height
        fillMode: Image.PreserveAspectFit
        sourceSize.height: Math.round(height * Screen.devicePixelRatio)
        source: root.own ? "file://" + encodeURI(root.own) : ""
    }
    // also when your image is missing or unreadable
    Logo {
        id: logo
        visible: Config.logoSmall && !image.visible
        small: true
        anchors.verticalCenter: parent.verticalCenter
        height: root.size
        width: height
    }
}
