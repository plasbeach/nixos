// Wallpaper on every screen, crossfading when it changes: a picture, or the
// fractal you can zoom into (Fractal.qml).
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Common

PanelWindow {
    id: root
    WlrLayershell.namespace: "beach-wallpaper"
    WlrLayershell.layer: WlrLayer.Background
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: Theme.surface

    property Item current: null

    function show() {
        const next = current === one ? two : one;
        next.source = Config.wallpaper ? "file://" + Config.wallpaper : "";
    }
    Connections {
        target: Config
        function onWallpaperChanged() { root.show(); }
    }
    Component.onCompleted: show()

    component Picture: Image {
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(root.screen.width * root.screen.devicePixelRatio, 0)
        asynchronous: true
        cache: false
        opacity: root.current === this ? 1 : 0
        onStatusChanged: if (status === Image.Ready) root.current = this
        Behavior on opacity { NumberAnimation { duration: Theme.anim * 4 } }
    }
    Picture { id: one }
    Picture { id: two }

    Loader {
        anchors.fill: parent
        active: Config.fractal
        source: "Fractal.qml"
        onLoaded: item.screen = root.screen
    }
    Loader {
        active: Config.data.visualizer.desktop
        source: "Visualizer.qml"
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: parent.height * 0.25
        onLoaded: item.screen = root.screen
    }
}
