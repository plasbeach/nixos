// The music as bars along the bottom of the wallpaper (`visualizer.desktop`).
import QtQuick
import Quickshell.Hyprland
import Quickshell.Services.UPower
import qs.Common
import qs.Services

Row {
    id: root
    property var screen: null
    readonly property var workspace: Hyprland.monitorFor(screen)?.activeWorkspace
    // like the fractal: nothing moves where you can't see it
    readonly property bool hidden: workspace?.hasFullscreen || (UPower.onBattery && workspace?.toplevels.values.length > 0)

    spacing: Math.round(width / Cava.count * 0.3)
    opacity: Cava.active && !hidden ? 0.75 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: Theme.anim * 3 } }

    Repeater {
        model: Cava.count
        Rectangle {
            required property int index
            anchors.bottom: parent.bottom
            width: (root.width - (Cava.count - 1) * root.spacing) / Cava.count
            height: root.hidden ? 0 : Math.max(3, root.height * Cava.levels[index])
            radius: Math.min(width / 2, Theme.radius * 0.4)
            gradient: Gradient {
                GradientStop { position: 0; color: Theme.tertiary }
                GradientStop { position: 1; color: Theme.secondary }
            }
        }
    }
}
