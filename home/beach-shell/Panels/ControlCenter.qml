// Main page (toggles, sliders, music, notifications) and detail pages:
// `beach toggle control-center wifi|bluetooth|audio|system`
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.UPower
import qs.Common
import qs.Panels.pages
import qs.Services
import qs.Widgets

Panel {
    id: root
    place: "right"
    implicitWidth: 420
    implicitHeight: page.implicitHeight
    readonly property string at: Ui.arg

    Keys.onEscapePressed: at ? Ui.arg = "" : Ui.close()

    Loader {
        id: page
        width: parent.width
        height: parent.height
        source: Qt.resolvedUrl(`pages/${Ui.fileName(root.at || "main")}Page.qml`)
        onStatusChanged: if (status === Loader.Error) Ui.arg = ""
    }
    Component.onCompleted: {
        Notifs.unread = false;
        Notifs.popups = []; // they are all listed here
    }
}
