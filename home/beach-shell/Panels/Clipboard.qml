import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Widgets

Panel {
    id: root
    readonly property var shown: Clip.list.filter(e => e.text.toLowerCase().includes(field.text.toLowerCase()))
    implicitWidth: 640
    implicitHeight: 480

    function move(d) {
        if (list.count)
            list.currentIndex = (list.currentIndex + d + list.count) % list.count;
    }
    function pick(e) {
        if (!e)
            return;
        Clip.copy(e);
        Ui.close();
    }
    Component.onCompleted: Clip.refresh()

    Field {
        id: field
        width: parent.width - wipe.width - 8
        icon: "content_paste_search"
        hint: "Clipboard history"
        input.focus: true
        onAccepted: root.pick(root.shown[list.currentIndex])
        Keys.onDownPressed: root.move(1)
        Keys.onUpPressed: root.move(-1)
        Keys.onTabPressed: root.move(1)
    }
    Btn {
        id: wipe
        anchors.right: parent.right
        height: field.height
        icon: "delete_sweep"
        text: "Clear"
        onClicked: Clip.wipe()
    }
    ListView {
        id: list
        anchors.top: field.bottom
        anchors.topMargin: 10
        anchors.bottom: parent.bottom
        width: parent.width
        clip: true
        spacing: 2
        highlightMoveDuration: 0
        model: root.shown
        delegate: ListRow {
            id: row
            required property var modelData
            required property int index
            width: list.width
            height: modelData.image ? 90 : 40
            icon: modelData.image ? "" : "notes"
            title: modelData.image ? "" : modelData.text.trim()
            selected: index === list.currentIndex
            onClicked: root.pick(modelData)

            Btn {
                icon: "close"
                color: "transparent"
                visible: row.selected
                onClicked: Clip.remove(row.modelData)
            }
            Image {
                id: preview
                parent: row
                x: 14
                y: 6
                height: 78
                width: 300
                horizontalAlignment: Image.AlignLeft
                fillMode: Image.PreserveAspectFit
                sourceSize.height: 156
                asynchronous: true
            }
            Process {
                readonly property string file: Quickshell.cachePath(`clip-${row.modelData.id}`)
                running: row.modelData.image
                command: ["sh", "-c", 'mkdir -p "$(dirname "$2")"; cliphist decode "$1" > "$2"', "sh", row.modelData.id, file]
                onExited: preview.source = "file://" + file
            }
        }
    }
    Label {
        visible: list.count === 0
        anchors.centerIn: parent
        text: "Nothing copied yet"
        color: Theme.dim
    }
}
