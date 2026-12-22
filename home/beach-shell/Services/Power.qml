pragma Singleton
// Tells you when the battery runs low (`battery` in config.json, in %), once
// each time it is discharged. Plugging in takes the message away.
import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.Common

Singleton {
    id: root

    readonly property var dev: UPower.displayDevice
    readonly property int percent: Math.round((dev?.percentage ?? 0) * 100)
    readonly property bool draining: UPower.onBattery && (dev?.ready ?? false) && dev.isLaptopBattery && percent > 0
    readonly property int stage: !draining ? 0 : percent <= Config.data.battery.critical ? 2 : percent <= Config.data.battery.low ? 1 : 0
    property int told: 0

    onDrainingChanged: {
        if (draining)
            return;
        told = 0;
        for (const n of Notifs.all.filter(n => n.appName === "Battery"))
            n.dismiss();
    }
    onStageChanged: {
        if (stage <= told)
            return;
        told = stage;
        const left = dev.timeToEmpty > 0 ? `About ${Math.max(1, Math.round(dev.timeToEmpty / 60))} min left. ` : "";
        // the critical one also shows in quiet mode, and stays until clicked
        Quickshell.execDetached(["notify-send", "-a", "Battery", "-i", stage === 2 ? "battery-empty" : "battery-low", "-u", stage === 2 ? "critical" : "normal", stage === 2 ? `Battery almost empty: ${percent}%` : `Battery low: ${percent}%`, left + (stage === 2 ? "Plug it in now." : "Time to plug it in.")]);
    }
}
