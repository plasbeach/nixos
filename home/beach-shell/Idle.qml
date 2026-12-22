// Lock, screen off, and sleep when on battery, after `idle` seconds without input
// (0 = never).
// Videos and calls that keep the screen on are respected. "Keep awake" in the
// control center turns it all off. Locking before sleep: home/beach-shell.nix.
import QtQuick
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs.Common
import qs.Services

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
    IdleMonitor {
        timeout: Config.data.idle.sleep
        // not in the middle of a song or a recording
        enabled: UPower.onBattery && !Ui.awake && !Cava.playing && !Recorder.recording && timeout > 0
        onIsIdleChanged: if (isIdle) Quickshell.execDetached(["systemctl", "suspend"])
    }
}
