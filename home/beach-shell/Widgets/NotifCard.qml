import QtQuick
import Quickshell.Services.Notifications
import qs.Common
import qs.Services

Item {
    id: root
    required property var notif
    property bool framed: false
    readonly property bool critical: notif?.urgency === NotificationUrgency.Critical
    readonly property bool pictured: pic.status === Image.Ready || app.status === Image.Ready
    signal closed

    implicitHeight: body.implicitHeight + 24

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius * 0.6
        color: Theme.container
        visible: !root.framed
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: e => {
            const main = e.button === Qt.LeftButton ? root.notif.actions.find(a => a.identifier === "default") : null;
            if (main)
                main.invoke();
            root.closed();
        }
    }
    Image {
        id: pic
        x: 14
        y: 14
        width: root.pictured ? 40 : 0
        height: 40
        source: root.notif ? Notifs.source(root.notif.image) : ""
        sourceSize: Qt.size(80, 80)
        fillMode: Image.PreserveAspectFit
    }
    // without a picture, or when it can't be read
    Image {
        id: app
        anchors.fill: pic
        visible: pic.status !== Image.Ready
        source: root.notif ? Notifs.appIcon(root.notif) : ""
        sourceSize: Qt.size(80, 80)
        fillMode: Image.PreserveAspectFit
    }
    Column {
        id: body
        anchors.left: pic.right
        anchors.leftMargin: root.pictured ? 12 : 0
        anchors.right: parent.right
        anchors.rightMargin: 14
        y: 12
        spacing: 4
        Label {
            width: parent.width
            text: root.notif?.appName ?? ""
            color: root.critical ? Theme.error : Theme.primary
            visible: text
        }
        Label {
            width: parent.width
            text: root.notif?.summary ?? ""
            wrapMode: Text.Wrap
            maximumLineCount: 2
        }
        Label {
            width: parent.width
            visible: text
            text: root.notif?.body ?? ""
            textFormat: Text.StyledText
            color: Theme.dim
            linkColor: Theme.primary
            wrapMode: Text.Wrap
            maximumLineCount: 5
            onLinkActivated: link => Ui.launch(["xdg-open", link])
        }
        Flow {
            width: parent.width
            spacing: 6
            topPadding: 4
            visible: actions.count > 0
            Repeater {
                id: actions
                model: root.notif ? root.notif.actions.filter(a => a.identifier !== "default") : []
                Btn {
                    required property var modelData
                    text: modelData.text
                    color: Theme.hover
                    onClicked: {
                        modelData.invoke();
                        root.closed();
                    }
                }
            }
        }
    }
}
