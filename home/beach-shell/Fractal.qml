// The fractal wallpaper, from https://github.com/plasbeach/fractal-desktop.
// Hold click on the empty desktop to zoom in where you point, right click to
// zoom out, middle click to start over. It has the colours of the profile.
import QtQuick
import Quickshell
import FractalDesktop as F
import qs.Common

Loader {
    id: root
    property string name: "" // of the screen: each one remembers its place
    active: name !== ""

    sourceComponent: F.Fractal {
        colors: [Theme.surface, Theme.secondary, Theme.primary, Theme.tertiary, Theme.text]
        speed: Config.data.wallpaper.fractalSpeed
        stateFile: Quickshell.statePath(`fractal-${root.name}.json`)
    }
}
