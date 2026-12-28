//@ pragma ShellId beach
// The desktop shell. Everything on screen starts here; see README.md.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Bar
import qs.Common
import qs.Services

ShellRoot {
    Variants {
        model: Quickshell.screens
        Background {
            required property var modelData
            screen: modelData
        }
    }
    Variants {
        model: Quickshell.screens
        Bar {
            required property var modelData
            screen: modelData
        }
    }
    PanelHost {}
    Popups {}
    Osd {}
    Polkit {}
    Idle {}
    Tutorial {}

    // keep these running even when nothing on the bar uses them
    Component.onCompleted: {
        Clip.list;
        Brightness.value;
        Recent.order;
        Bookmarks.refresh();
        Colours.active;
        Cursor.theme;
        Agenda.cached();
        Power.told;
        NightLight.on;
        Leds.available;
        updates.start();
    }

    // Colours of GTK, Qt, kitty, btop and Hyprland follow the profile, and the
    // terminals the font
    Connections {
        target: Theme
        function onPChanged() { applySoon.restart(); }
        function onTerminalFontChanged() { applySoon.restart(); }
    }
    Timer {
        id: applySoon // once, after the last move in the colour picker
        interval: 400
        onTriggered: {
            if (applyTheme.running)
                restart();
            else
                applyTheme.running = true;
            Cursor.recolour();
        }
    }
    Process {
        id: applyTheme
        command: ["beach-theme", Theme.file, Theme.terminalFont]
    }

    // "Update ready" and "update failed" messages (modules/system.nix updates daily)
    Timer {
        id: updates
        interval: 60000
        onTriggered: {
            Quickshell.execDetached(["beach", "update-check"]);
            interval = 600000;
            start();
        }
    }

    // The login screen shows your user picture too
    Connections {
        target: Config
        function onPictureChanged() { loginPicture.running = true; }
    }
    Process {
        id: loginPicture
        running: !!(Config.picture || Config.avatar)
        command: ["beach", "login-picture", Config.picture]
    }

    // `beach <function> [arguments]`, used by the keybinds
    IpcHandler {
        target: "shell"

        function toggle(panel: string, arg: string): void { Ui.toggle(panel, arg); }
        function tutorial(): void { Ui.tutorial(); }
        function close(): void { Ui.close(); }
        function volume(delta: real): void { Audio.step(delta); }
        function mute(): void { Audio.toggleMute(); }
        function mic(): void { Audio.toggleMic(); }
        function brightness(delta: real): void { Brightness.step(delta); }
        function profile(name: string): void { Config.set("profile", name); }
        function wallpaper(path: string): void { path === "fractal" ? Config.useFractal() : Config.usePicture(path); }
        function fractal(what: string): void {
            if (what === "home")
                Ui.fractalHome();
            else if (what === "auto")
                Config.set("wallpaper.fractalAuto", !Config.data.wallpaper.fractalAuto);
            else if (what === "span")
                Config.set("wallpaper.fractalSpan", !Config.data.wallpaper.fractalSpan);
            else
                Config.useFractal(what);
        }
        function logo(path: string): void { Config.set("widgets.control-center.image", path === "default" ? undefined : path); }
        function picture(path: string): void { Config.set("user.picture", path === "default" ? undefined : path); }
        function font(name: string): void { Config.set("font.family", name === "default" ? undefined : name); }
        function cursor(theme: string, size: int): void {
            if (theme)
                Config.set("cursor.theme", theme);
            if (size > 0)
                Config.set("cursor.size", size);
        }
        function dnd(): void { Ui.dnd = !Ui.dnd; }
        function bar(): void { Ui.barHidden = !Ui.barHidden; }
        function awake(): void { Ui.awake = !Ui.awake; }
        function nightlight(): void { NightLight.toggle(); }
        function leds(style: string): void { style ? Config.set("leds.style", style) : Leds.apply(); }
        function record(mode: string): void { Recorder.toggle(mode); }
    }
}
