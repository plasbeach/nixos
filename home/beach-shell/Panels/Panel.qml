// Base of every panel. `place` is where it opens: left, center or
// right under the bar, middle of the screen, or point (under Ui.pointX).
import QtQuick
import qs.Common

FocusScope {
    property string place: "middle"
    property int pad: 16
    focus: true
}
