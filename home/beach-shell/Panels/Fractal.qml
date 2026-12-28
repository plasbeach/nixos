// Options of the fractal wallpaper (Super+F): which one, start over, and zoom
// in slowly on its own. The fractals come from the fractal-desktop project.
import QtQuick
import Quickshell
import FractalDesktop as F
import qs.Common
import qs.Widgets

Panel {
    id: root
    readonly property var kinds: Object.keys(F.Kinds.all)
    readonly property string kind: Config.data.wallpaper.fractal
    readonly property int columns: 4
    property int index: Math.max(0, kinds.indexOf(kind))

    implicitWidth: columns * 190 - 10
    implicitHeight: col.implicitHeight

    Keys.onPressed: e => {
        const n = kinds.length;
        if (e.key === Qt.Key_Right)
            index = (index + 1) % n;
        else if (e.key === Qt.Key_Left)
            index = (index + n - 1) % n;
        else if (e.key === Qt.Key_Down)
            index = Math.min(n - 1, index + columns);
        else if (e.key === Qt.Key_Up)
            index = Math.max(0, index - columns);
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
            Config.useFractal(kinds[index]);
        else if (e.key === Qt.Key_R)
            Ui.fractalHome();
        else
            return;
        e.accepted = true;
    }

    Column {
        id: col
        width: parent.width
        spacing: 10

        Item {
            width: parent.width
            height: 34
            Label {
                height: parent.height
                text: "Fractal wallpaper"
                color: Theme.primary
            }
            Row {
                anchors.right: parent.right
                spacing: 6
                Btn {
                    icon: "restart_alt"
                    text: "Start over"
                    enabled: Config.fractal
                    onClicked: Ui.fractalHome()
                }
                Btn {
                    icon: "palette"
                    text: "Colours"
                    onClicked: Ui.toggle("settings")
                }
                Btn {
                    icon: "image"
                    text: "Pictures"
                    onClicked: Ui.toggle("wallpaper")
                }
            }
        }
        Grid {
            columns: root.columns
            spacing: 10
            Repeater {
                model: root.kinds
                Rectangle {
                    id: cell
                    required property string modelData
                    required property int index
                    readonly property bool used: Config.fractal && modelData === root.kind
                    width: 180
                    height: 154
                    radius: Theme.radius * 0.6
                    color: used ? Theme.secondary : index === root.index ? Theme.hover : Theme.container
                    F.Preview {
                        x: 6
                        y: 6
                        width: parent.width - 12
                        height: 112
                        kind: cell.modelData
                        colors: Theme.fractal
                    }
                    Label {
                        y: 118
                        width: parent.width
                        height: 36
                        horizontalAlignment: Text.AlignHCenter
                        text: F.Kinds.all[cell.modelData].name
                        color: cell.used ? "white" : Theme.text
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPositionChanged: root.index = cell.index
                        onClicked: Config.useFractal(cell.modelData)
                    }
                }
            }
        }
        Settings.Choice { name: "Automatic zoom"; key: "wallpaper.fractalAuto"; options: [["On", true], ["Off", false]] }
        Settings.Choice { name: "Behind windows"; key: "wallpaper.fractalBehind"; options: [["Keep zooming", true], ["Pause", false]] }
        Settings.Choice {
            visible: Quickshell.screens.length > 1 || Config.data.wallpaper.fractalSpan
            name: "Several screens"
            key: "wallpaper.fractalSpan"
            options: [["One across all", true], ["One each", false]]
        }
        Settings.Number { name: "Automatic speed"; key: "wallpaper.fractalAutoSpeed"; from: 0.01; to: 0.1; step: 0.01 }
        Settings.Number { name: "Speed on click"; key: "wallpaper.fractalSpeed"; from: 0.02; to: 0.4; step: 0.02 }
        Label {
            text: "Hold click on the empty desktop to zoom in, right click to zoom out"
            color: Theme.dim
        }
    }
}
