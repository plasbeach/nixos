// The plasbeach logo in the colours of the active profile. `small` is the
// simplified one, made for the bar.
import QtQuick
import QtQuick.Window
import Quickshell.Io
import qs.Common

Image {
    id: root
    property bool small: false

    // colours of the drawing -> colours of the profile (the others are shades
    // between the first two)
    readonly property var colours: ({
        "#c9b6ff": Theme.hoverText, // lines
        "#7c4dff": Theme.primary, // glow
        "#6d3fd8": Theme.primary, // squares
        "#4b3b7a": Theme.outline,
        "#3a2a66": Qt.tint(Theme.surface, Theme.alpha(Theme.primary, 0.4)),
        "#19142a": Theme.container,
        "#121019": Theme.surface,
        "#0d0a14": Theme.surface
    })
    property string path: small ? Config.logoSmall : Config.logo
    readonly property string svg: file.text().replace(/#[0-9a-f]{6}/g, c => String(colours[c] ?? Theme.hover))

    fillMode: Image.PreserveAspectFit
    sourceSize.height: Math.round(height * Screen.devicePixelRatio)
    source: svg ? "data:image/svg+xml;utf8," + encodeURIComponent(svg) : ""

    FileView {
        id: file
        path: root.path
        blockLoading: true
    }
}
