// Window that shows the open panel (Ui.panel): click outside or Escape closes.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Common
import qs.Panels // makes the files in Panels/ loadable
import qs.Widgets

LazyLoader {
    active: Ui.panel !== ""

    PanelWindow {
        id: win
        screen: Ui.screen
        WlrLayershell.namespace: "beach-panel"
        // a fullscreen window covers the Top layer
        WlrLayershell.layer: Hyprland.monitorFor(Ui.screen)?.activeWorkspace?.hasFullscreen ? WlrLayer.Overlay : WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        exclusiveZone: 0
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"

        MouseArea {
            anchors.fill: parent
            onClicked: Ui.close()
        }

        Card {
            id: card
            readonly property string place: loader.item?.place ?? "middle"
            readonly property int pad: loader.item?.pad ?? 16
            readonly property bool atBottom: Config.data.bar.position === "bottom"
            width: (loader.item?.implicitWidth ?? 0) + pad * 2
            height: Math.min((loader.item?.implicitHeight ?? 0) + pad * 2, win.height - 16)
            x: {
                const end = win.width - width - 8;
                if (place !== "middle" && Ui.pointX >= 0)
                    return Math.max(8, Math.min(end, Math.round(Ui.pointX - width / 2)));
                return place === "left" ? 8 : place === "right" ? end : Math.round((win.width - width) / 2);
            }
            y: place === "middle" ? Math.round((win.height - height) / 2) : atBottom ? win.height - height - 8 : 8
            visible: loader.item !== null

            MouseArea {
                anchors.fill: parent // clicks on the panel don't close it
            }
            Loader {
                id: loader
                anchors.fill: parent
                anchors.margins: card.pad
                focus: true
                source: Ui.panel ? Qt.resolvedUrl(`Panels/${Ui.fileName(Ui.panel)}.qml`) : ""
                onStatusChanged: if (status === Loader.Error) Ui.close()
                onLoaded: {
                    item.forceActiveFocus();
                    pop.restart();
                }
                Keys.onEscapePressed: Ui.close()
            }
            ParallelAnimation {
                id: pop
                NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: Theme.anim }
                NumberAnimation { target: card; property: "scale"; from: 0.97; to: 1; duration: Theme.anim; easing.type: Easing.OutCubic }
            }
        }
    }
}
