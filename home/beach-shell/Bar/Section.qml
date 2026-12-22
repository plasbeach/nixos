// A list of widgets from config.json; a list inside the list is a capsule.
import QtQuick
import qs.Common

Row {
    id: root
    property var bar
    property var items: []
    property int gap: Config.data.bar.spacing
    spacing: gap

    Repeater {
        model: root.items
        Loader {
            required property var modelData
            anchors.verticalCenter: parent.verticalCenter
            // hidden widgets (no battery, empty tray...) leave no gap
            visible: item?.shown ?? true
            sourceComponent: typeof modelData !== "string" ? capsule : null
            Component.onCompleted: {
                if (typeof modelData !== "string")
                    item.items = modelData;
                else
                    setSource(Qt.resolvedUrl(`${modelData.startsWith("custom:") ? "Custom" : Ui.fileName(modelData)}.qml`), { bar: root.bar, name: modelData });
            }
        }
    }

    Component {
        id: capsule
        Rectangle {
            property alias items: inner.items
            implicitWidth: inner.implicitWidth + 12
            implicitHeight: root.bar.barHeight - 8
            radius: Math.min(height / 2, Theme.radius * 1.5)
            color: Theme.container
            Loader {
                id: inner
                property var items: []
                anchors.centerIn: parent
                // by url: a component can't contain itself directly
                onItemsChanged: setSource(Qt.resolvedUrl("Section.qml"), { bar: root.bar, items: items, gap: 2 })
            }
        }
    }
}
