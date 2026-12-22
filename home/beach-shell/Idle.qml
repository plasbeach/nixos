// Lock, then screen off, after `idle` seconds without input (0 = never).
// Videos and calls that keep the screen on are respected. "Keep awake" in the
// control center turns it all off. Locking before sleep: home/beach-shell.nix.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Common

Scope {
    IdleMonitor {
        timeout: Config.data.idle.lock
        enabled: !Ui.awake && timeout > 0
        onIsIdleChanged: if (isIdle) Quickshell.execDetached(["beach", "lock"])
    }
    IdleMonitor {
        timeout: Config.data.idle.screenOff
        enabled: !Ui.awake && timeout > 0
        onIsIdleChanged: Quickshell.execDetached(["beach", "screen", isIdle ? "off" : "on"])
    }
}
