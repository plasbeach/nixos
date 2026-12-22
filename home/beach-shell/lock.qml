//@ pragma ShellId beach-lock
// Lock screen. It runs as its own process (`beach lock`), so nothing that goes
// wrong in the rest of the shell can unlock or block it.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.Common

ShellRoot {
    id: root
    property string password: ""
    property string message: ""
    property bool failed: false
    property bool leaving: false
    readonly property bool busy: pam.active

    function submit() {
        if (busy || leaving || password === "")
            return;
        failed = false;
        message = "";
        if (!pam.start())
            message = "Could not start the password check";
    }

    PamContext {
        id: pam
        config: "beach-lock" // modules/desktop.nix
        onPamMessage: {
            if (responseRequired)
                respond(root.password);
            else if (messageIsError)
                root.message = message;
        }
        onCompleted: result => {
            root.password = "";
            if (result === PamResult.Success) {
                root.leaving = true;
                lock.locked = false;
                // let the compositor see the unlock before the process ends
                quit.start();
                return;
            }
            root.failed = true;
            root.message = result === PamResult.MaxTries ? "Too many tries, wait a bit" : "Wrong password";
        }
        onError: root.message = "Password check failed"
    }
    Timer {
        id: quit
        interval: 100
        onTriggered: Qt.quit()
    }

    WlSessionLock {
        id: lock
        locked: true
        // `beach lock` waits for this file, so the screen is covered before sleep
        onSecureChanged: if (secure) ready.setText("locked")
        LockSurface {
            auth: root
        }
    }
    FileView {
        id: ready
        path: `${Quickshell.env("XDG_RUNTIME_DIR")}/beach-locked`
        preload: false
        printErrors: false
    }
}
