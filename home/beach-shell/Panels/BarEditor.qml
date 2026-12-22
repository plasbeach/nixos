// One bar section as chips: click a chip to select it, then move or remove it.
// Widgets in a capsule are edited in place; + adds to the end of the section.
import QtQuick
import qs.Common
import qs.Widgets

Item {
    id: root
    property string name
    property string key
    property var all: []
    property int selected: -1
    property bool adding: false
    // flat list of { name, group }, group = index of the capsule or -1
    readonly property var flat: {
        const out = [];
        Config.data.bar[key].forEach((w, i) => {
            if (Array.isArray(w))
                w.forEach(x => out.push({ name: x, group: i }));
            else
                out.push({ name: w, group: -1 });
        });
        return out;
    }
    implicitHeight: flow.implicitHeight

    function save(items) {
        const out = [];
        let group = -1;
        for (const it of items) {
            if (it.group < 0) {
                out.push(it.name);
            } else if (it.group === group) {
                out[out.length - 1].push(it.name);
            } else {
                out.push([it.name]);
            }
            group = it.group;
        }
        Config.set(`bar.${key}`, out);
    }
    function move(d) {
        const items = flat.slice(), to = selected + d;
        if (to < 0 || to >= items.length)
            return;
        const [it] = items.splice(selected, 1);
        items.splice(to, 0, it);
        // moving next to a capsule's middle joins it, otherwise it stands alone
        const a = items[to - 1]?.group ?? -1, b = items[to + 1]?.group ?? -1;
        items[to] = { name: it.name, group: a >= 0 && a === b ? a : it.group >= 0 && (a === it.group || b === it.group) ? it.group : -1 };
        selected = to;
        save(items);
    }
    function toggleCapsule() {
        const items = flat.slice();
        const it = items[selected];
        items[selected] = { name: it.name, group: it.group >= 0 ? -1 : items[selected - 1]?.group >= 0 ? items[selected - 1].group : 1000 };
        save(items);
    }

    Label {
        text: root.name
        height: 34
        color: Theme.dim
    }
    Flow {
        id: flow
        x: 200
        width: parent.width - x
        spacing: 6
        Repeater {
            model: root.flat
            Btn {
                required property var modelData
                required property int index
                text: modelData.name
                active: index === root.selected
                border.width: modelData.group >= 0 ? 1 : 0
                border.color: Theme.secondary
                onClicked: root.selected = active ? -1 : index
            }
        }
        Btn { visible: root.selected >= 0; icon: "chevron_left"; tint: Theme.tertiary; onClicked: root.move(-1) }
        Btn { visible: root.selected >= 0; icon: "chevron_right"; tint: Theme.tertiary; onClicked: root.move(1) }
        Btn { visible: root.selected >= 0; icon: "rounded_corner"; tint: Theme.tertiary; onClicked: root.toggleCapsule() }
        Btn {
            visible: root.selected >= 0
            icon: "delete"
            tint: Theme.tertiary
            onClicked: {
                const items = root.flat.filter((_, i) => i !== root.selected);
                root.selected = -1;
                root.save(items);
            }
        }
        Btn {
            icon: root.adding ? "close" : "add"
            active: root.adding
            onClicked: root.adding = !root.adding
        }
        Repeater {
            model: root.adding ? root.all : []
            Btn {
                required property string modelData
                icon: "add"
                text: modelData
                tint: Theme.tertiary
                onClicked: {
                    root.adding = false;
                    root.save(root.flat.concat([{ name: modelData, group: -1 }]));
                }
            }
        }
    }
}
