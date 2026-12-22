import QtQuick
import qs.Common

Rectangle {
    id: root
    property alias text: input.text
    property alias input: input
    property string icon: ""
    property string hint: ""
    property bool password: false
    signal accepted

    implicitHeight: 40
    implicitWidth: 300
    radius: Theme.radius * 0.6
    color: Theme.container
    border.width: input.activeFocus ? Theme.border : 0
    border.color: Theme.primary

    Icon {
        id: glyph
        visible: root.icon
        name: root.icon
        x: 10
        anchors.verticalCenter: parent.verticalCenter
    }
    TextInput {
        id: input
        anchors {
            left: root.icon ? glyph.right : parent.left
            right: parent.right
            margins: 10
            verticalCenter: parent.verticalCenter
        }
        clip: true
        color: Theme.text
        selectionColor: Theme.secondary
        selectedTextColor: "white"
        font.family: Theme.font
        font.pixelSize: Theme.size
        renderType: Text.NativeRendering
        echoMode: root.password ? TextInput.Password : TextInput.Normal
        passwordCharacter: "*"
        onAccepted: root.accepted()
        Label {
            visible: !input.text
            text: root.hint
            color: Theme.dim
        }
    }
}
