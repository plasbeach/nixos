// Base of every panel. `place` is where it opens with a shortcut: left,
// center or right under the bar, or middle of the screen. Opened from the bar it
// goes under the widget, except the "middle" ones.
import QtQuick
import qs.Common

FocusScope {
    property string place: "middle"
    property int pad: 16
    focus: true
}
