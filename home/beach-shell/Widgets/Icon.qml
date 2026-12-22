// An icon by name, all of them: https://fonts.google.com/icons
import QtQuick
import qs.Common

Text {
    property string name: ""
    property int size: Math.round(Theme.size * 1.3)

    text: name
    color: Theme.primary
    font.family: Theme.iconFont
    font.pixelSize: size
    font.variableAxes: ({ FILL: 1 })
    renderType: Text.NativeRendering
    textFormat: Text.PlainText
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
