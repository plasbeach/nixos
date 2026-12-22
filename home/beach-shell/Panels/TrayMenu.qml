// Right-click menu of a tray icon (Bar/Tray.qml). Submenus open in place.
import QtQuick
import Quickshell
import qs.Common
import qs.Widgets

Panel {
    id: root
    place: "right"
    pad: 8
    property var path: [] // submenus we went into
    implicitWidth: 264
    implicitHeight: list.implicitHeight

    QsMenuOpener {
        id: opener
        menu: root.path.length ? root.path[root.path.length - 1] : Ui.menu
    }

    Column {
        id: list
        width: parent.width
        ListRow {
            visible: root.path.length > 0
            width: parent.width
            icon: "arrow_back"
            title: "Back"
            onClicked: root.path = root.path.slice(0, -1)
        }
        Repeater {
            model: opener.children
            Item {
                id: entry
                required property var modelData
                width: list.width
                height: modelData.isSeparator ? 9 : 34
                Rectangle {
                    visible: entry.modelData.isSeparator
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 1
                    color: Theme.outline
                }
                ListRow {
                    visible: !entry.modelData.isSeparator
                    enabled: entry.modelData.enabled
                    opacity: enabled ? 1 : 0.4
                    anchors.fill: parent
                    image: entry.modelData.icon
                    icon: entry.modelData.checkState === Qt.Checked ? "check" : ""
                    title: entry.modelData.text
                    onClicked: {
                        if (entry.modelData.hasChildren) {
                            root.path = root.path.concat([entry.modelData]);
                            return;
                        }
                        entry.modelData.triggered();
                        Ui.close();
                    }
                    Icon {
                        visible: entry.modelData.hasChildren
                        name: "chevron_right"
                    }
                }
            }
        }
    }
}
