pragma Singleton
// Clipboard history, stored by cliphist.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var list: [] // { id, text, image }

    function refresh() {
        lister.running = true;
    }

    function copy(entry) {
        Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy', "sh", entry.id]);
    }

    function remove(entry) {
        // cliphist delete reads the "id<TAB>text" line
        Quickshell.execDetached(["sh", "-c", 'printf "%s\\t" "$1" | cliphist delete', "sh", entry.id]);
        list = list.filter(e => e.id !== entry.id);
    }

    function wipe() {
        Quickshell.execDetached(["cliphist", "wipe"]);
        list = [];
    }

    Process {
        id: lister
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.list = text.split("\n").filter(l => l).slice(0, 300).map(l => {
                const tab = l.indexOf("\t");
                const body = l.slice(tab + 1);
                return { id: l.slice(0, tab), text: body, image: /^\[\[ binary data .*(png|jpe?g|webp|bmp)/.test(body) };
            })
        }
    }

    Process {
        running: true
        command: ["wl-paste", "--watch", "cliphist", "store"]
    }
}
