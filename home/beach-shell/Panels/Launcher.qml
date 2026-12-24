import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets

Panel {
    id: root
    readonly property var conf: Config.data.launcher
    property var results: []
    implicitWidth: conf.width
    implicitHeight: field.height + 10 + conf.rows * 42 + 28

    function update() {
        results = Search.query(field.text);
        list.currentIndex = 0;
        list.positionViewAtBeginning();
    }

    function run(r) {
        if (!r)
            return;
        if (r.fill) {
            field.text = r.fill;
            return;
        }
        Ui.close();
        r.run();
    }

    function move(d) {
        if (list.count)
            list.currentIndex = (list.currentIndex + d + list.count) % list.count;
    }

    Component.onCompleted: {
        Bookmarks.refresh();
        field.text = Ui.arg;
        update();
    }
    Connections {
        target: Bookmarks
        function onListChanged() { root.update(); }
    }

    Field {
        id: field
        width: parent.width
        icon: "search"
        hint: "Search apps, bookmarks, 2+2..."
        input.focus: true
        onTextChanged: root.update()
        onAccepted: root.run(root.results[list.currentIndex])
        Keys.onDownPressed: root.move(1)
        Keys.onUpPressed: root.move(-1)
        Keys.onTabPressed: root.move(1)
        Keys.onBacktabPressed: root.move(-1)
    }
    ListView {
        id: list
        anchors.top: field.bottom
        anchors.topMargin: 10
        width: parent.width
        height: root.conf.rows * 42
        clip: true
        spacing: 2
        model: ScriptModel {
            values: root.results
            objectProp: "title"
        }
        highlightMoveDuration: 0
        delegate: ListRow {
            required property var modelData
            required property int index
            width: list.width
            icon: modelData.icon ?? ""
            image: modelData.image ?? ""
            glyph: modelData.glyph ?? ""
            title: modelData.title
            sub: modelData.sub ?? ""
            titleSize: Math.round(Theme.size * 1.2)
            selected: index === list.currentIndex
            onHovered: list.currentIndex = index
            onClicked: root.run(modelData)
        }
    }
    Label {
        anchors.bottom: parent.bottom
        text: list.count ? "/bm bookmarks   /emo emoji   > command" : "Nothing found"
        color: Theme.dim
        opacity: 0.7
    }
}
