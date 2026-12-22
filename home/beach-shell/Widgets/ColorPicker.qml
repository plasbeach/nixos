// Hue, saturation and brightness bars, plus the #rrggbb code.
// `picked(color)` while dragging.
import QtQuick
import qs.Common

Column {
    id: root
    property color value
    signal picked(string color)

    // kept here: black and greys have no hue of their own
    property real hue: 0
    property real sat: 0
    property real val: 0
    onValueChanged: sync()
    Component.onCompleted: sync()
    function sync() {
        if (Qt.colorEqual(value, Qt.hsva(hue, sat, val, 1)))
            return;
        if (value.hsvHue >= 0)
            hue = value.hsvHue;
        sat = value.hsvSaturation;
        val = value.hsvValue;
    }
    function send() {
        root.picked(String(Qt.hsva(hue, sat, val, 1)));
    }

    spacing: 6

    component Strip: Item {
        id: strip
        property string name
        property real at
        property list<color> colors
        signal moved(real v)
        width: root.width
        height: 26
        Label {
            text: strip.name
            height: parent.height
            color: Theme.dim
        }
        Rectangle {
            id: track
            x: 110
            width: parent.width - x
            height: parent.height
            radius: Theme.radius * 0.6
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: strip.colors[0] }
                GradientStop { position: 1 / 6; color: strip.colors[1] }
                GradientStop { position: 2 / 6; color: strip.colors[2] }
                GradientStop { position: 3 / 6; color: strip.colors[3] }
                GradientStop { position: 4 / 6; color: strip.colors[4] }
                GradientStop { position: 5 / 6; color: strip.colors[5] }
                GradientStop { position: 1; color: strip.colors[6] }
            }
            Rectangle {
                x: (parent.width - width) * strip.at
                width: 8
                height: parent.height
                color: "white"
                border.width: 2
                border.color: "black"
            }
            MouseArea {
                anchors.fill: parent
                preventStealing: true
                cursorShape: Qt.PointingHandCursor
                function at(x) {
                    strip.moved(Math.max(0, Math.min(1, x / width)));
                }
                onPressed: e => at(e.x)
                onPositionChanged: e => at(e.x)
            }
        }
    }
    readonly property var steps: [0, 1, 2, 3, 4, 5, 6].map(i => i / 6)

    Strip {
        name: "Hue"
        at: root.hue
        colors: root.steps.map(i => Qt.hsva(i, 1, 1, 1))
        onMoved: v => { root.hue = v; root.send(); }
    }
    Strip {
        name: "Saturation"
        at: root.sat
        colors: root.steps.map(i => Qt.hsva(root.hue, i, Math.max(0.3, root.val), 1))
        onMoved: v => { root.sat = v; root.send(); }
    }
    Strip {
        name: "Brightness"
        at: root.val
        colors: root.steps.map(i => Qt.hsva(root.hue, root.sat, i, 1))
        onMoved: v => { root.val = v; root.send(); }
    }
    Field {
        x: 110
        width: 160
        hint: "#rrggbb"
        input.maximumLength: 7
        onAccepted: if (/^#[0-9a-f]{6}$/i.test(text)) root.picked(text.toLowerCase())
        Binding on text { value: String(root.value) }
    }
}
