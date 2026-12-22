pragma Singleton
// Firefox bookmarks for the launcher. scripts/bookmarks.sh copies places.sqlite
// (Firefox keeps it locked) and only re-reads it when it changed.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common

Singleton {
    id: root
    property var list: [] // { title, url, folder }

    function refresh() {
        if (Config.data.launcher.bookmarks)
            reader.running = true;
    }

    Process {
        id: reader
        command: ["bash", Quickshell.shellPath("scripts/bookmarks.sh"), Quickshell.cachePath("bookmarks")]
        stdout: StdioCollector {
            onStreamFinished: {
                const seen = new Set(), out = [];
                for (const line of text.split("\n")) {
                    let b;
                    try {
                        b = JSON.parse(line);
                    } catch (e) {
                        continue;
                    }
                    if (seen.has(b.url))
                        continue;
                    seen.add(b.url);
                    out.push({ title: b.title || b.url, url: b.url, folder: b.folder || "" });
                }
                root.list = out;
            }
        }
    }
}
