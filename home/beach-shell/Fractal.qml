// The fractal wallpaper, from https://github.com/plasbeach/fractal-desktop.
// Hold click on the empty desktop to zoom in where you point, right click to
// zoom out, middle click to start over. It has the colours of the profile, and
// its options are in Panels/Fractal.qml (Super+F).
import QtQuick
import Quickshell
import FractalDesktop as F
import qs.Common
import qs.Services

Loader {
    id: root
    property var screen: null
    active: screen !== null

    sourceComponent: F.Fractal {
        id: fractal
        // one for all screens, or each its own as below
        shared: Config.data.wallpaper.fractalSpan ? FractalSpace.space : null
        screenX: root.screen.x
        screenY: root.screen.y
        colors: Theme.fractal
        kind: Config.data.wallpaper.fractal
        // the most the sliders allow, whatever was saved before: slow is smooth
        speed: Math.min(0.4, Config.data.wallpaper.fractalSpeed)
        drift: Config.data.wallpaper.fractalAuto
        driftSpeed: Math.min(0.1, Config.data.wallpaper.fractalAutoSpeed)
        // Behind windows the automatic zoom goes on or waits, as chosen in the
        // options. A fullscreen one hides all of it: no power wasted then
        paused: FractalSpace.hidden(root.screen)
        // each screen and each fractal remembers its place
        stateFile: Quickshell.statePath(`fractal-${root.screen.name}-${kind}.json`)
        Connections {
            target: Ui
            function onFractalHome() { fractal.home(); }
        }
    }
}
