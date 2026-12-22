// Your user picture (`user.picture`, or else your own image of the bar), and
// without one the plasbeach logo in the colours of the profile.
import QtQuick
import QtQuick.Window
import qs.Common

Item {
    id: root
    visible: image.status === Image.Ready || logo.path

    Image {
        id: image
        anchors.fill: parent
        visible: status === Image.Ready
        fillMode: Image.PreserveAspectCrop
        clip: true
        cache: false // the file may have changed
        sourceSize.height: Math.round(height * Screen.devicePixelRatio)
        source: Config.picture ? "file://" + encodeURI(Config.picture) : ""
    }
    // also when your picture is missing or unreadable
    Logo {
        id: logo
        anchors.fill: parent
        visible: path && !image.visible
        path: Config.avatar
    }
}
