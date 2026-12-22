import QtQuick
import Qt.labs.folderlistmodel
import qs.Common
import qs.Widgets

Panel {
    id: root
    place: "center"
    implicitWidth: 3 * 250 - 10
    implicitHeight: 44 + 3 * 165

    Label {
        text: `Wallpapers in ${Config.data.wallpaper.directory}`
        color: Theme.primary
        height: 34
    }
    Row {
        anchors.right: parent.right
        spacing: 6
        Btn {
            icon: "all_inclusive"
            text: "Zoomable fractal"
            active: Config.fractal
            onClicked: {
                Config.useFractal();
                Ui.toggle("fractal");
            }
        }
        Btn {
            icon: "folder_open"
            text: "Open folder"
            onClicked: {
                Ui.launch(["xdg-open", Config.expand(Config.data.wallpaper.directory)]);
                Ui.close();
            }
        }
    }
    GridView {
        id: grid
        anchors.fill: parent
        anchors.topMargin: 44
        anchors.rightMargin: -10
        clip: true
        focus: true
        cellWidth: 250
        cellHeight: 165
        model: FolderListModel {
            folder: "file://" + Config.expand(Config.data.wallpaper.directory)
            nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.avif", "*.bmp"]
            showDirs: false
        }
        Keys.onReturnPressed: if (currentItem) Config.usePicture(currentItem.filePath)
        delegate: Item {
            id: cell
            required property string filePath
            required property int index
            width: 250
            height: 165
            Rectangle {
                width: 240
                height: 155
                color: Theme.container
                radius: 4
                border.width: Theme.border
                border.color: !Config.fractal && Config.wallpaper === cell.filePath ? Theme.tertiary : cell.GridView.isCurrentItem ? Theme.primary : "transparent"
                Image {
                    anchors.fill: parent
                    anchors.margins: 4
                    source: "file://" + cell.filePath
                    sourceSize.width: 480
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Config.usePicture(cell.filePath)
                }
            }
        }
    }
    Label {
        visible: grid.count === 0
        anchors.centerIn: parent
        text: "No pictures in this folder yet"
        color: Theme.dim
    }
}
