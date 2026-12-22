// Detail page of the control center: title with a back button, then a column.
import QtQuick
import qs.Common
import qs.Widgets

Item {
    id: root
    property string title: ""
    default property alias content: col.data
    property alias header: head.data
    implicitHeight: Math.min(720, col.implicitHeight + 44)

    Btn {
        icon: "arrow_back"
        onClicked: Ui.arg = ""
    }
    Label {
        x: 46
        height: 34
        text: root.title
        color: Theme.primary
    }
    Row {
        id: head
        anchors.right: parent.right
        spacing: 6
    }
    Flickable {
        anchors.fill: parent
        anchors.topMargin: 44
        contentHeight: col.implicitHeight
        clip: true
        Column {
            id: col
            width: parent.width
            spacing: 6
        }
    }
}
