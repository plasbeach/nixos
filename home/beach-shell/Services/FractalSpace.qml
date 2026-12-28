// The one large fractal across all screens (wallpaper.fractalSpan). Fractal.qml
// shows the part of its own screen.
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import FractalDesktop as F
import qs.Common

Singleton {
    readonly property F.Space space: everywhere

    // Is there something in front of the fractal on this screen? A window, when
    // the options say to wait behind those, or anything fullscreen
    function hidden(screen) {
        return Hyprland.monitorFor(screen)?.activeWorkspace?.toplevels.values.some(t => !Config.data.wallpaper.fractalBehind || t.wayland?.fullscreen) ?? false;
    }

    F.Space {
        id: everywhere
        kind: Config.data.wallpaper.fractal
        speed: Math.min(0.4, Config.data.wallpaper.fractalSpeed)
        drift: Config.data.wallpaper.fractalAuto
        driftSpeed: Math.min(0.1, Config.data.wallpaper.fractalAutoSpeed)
        // goes on as long as one of the screens shows it
        paused: Quickshell.screens.every(screen => hidden(screen))
        stateFile: Quickshell.statePath(`fractal-all-${kind}.json`)
    }
}
