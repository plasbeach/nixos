#!/usr/bin/env python3
"""beach-theme <palette.json> [font]: give the apps the colours of a profile, and
the terminals a font (none: the one of home/terminal.nix).

Writes the colour files of GTK 3/4, KDE/Qt, kitty, alacritty, btop and
Hyprland, then asks the running ones to reload. To theme another app, add a
function here and call it in main().
"""

import json
import os
import re
import subprocess
import sys
from pathlib import Path

HOME = Path.home()
CONFIG = Path(os.environ.get("XDG_CONFIG_HOME") or HOME / ".config")
ANSI = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]


def write(path, text):
    """Write only when something changed; a read-only link is replaced."""
    try:
        if path.read_text() == text:
            return False
    except OSError:
        pass
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name(path.name + ".beach-tmp")
    tmp.write_text(text)
    tmp.replace(path)
    return True


def read(path):
    try:
        return path.read_text()
    except OSError:
        return ""


def run(*cmd):
    try:
        subprocess.run(cmd, check=False, capture_output=True, timeout=10)
    except (OSError, subprocess.TimeoutExpired):
        pass


def mix(a, b, t):
    """Colour t of the way from a to b."""
    pa, pb = (
        [int(c[i : i + 2], 16) for i in (1, 3, 5)] for c in (a, b)
    )
    return "#" + "".join(f"{round(x + (y - x) * t):02x}" for x, y in zip(pa, pb))


def gtk(c):
    names = {
        "accent": ("primary", "on_primary"),
        "destructive": ("error", "on_error"),
        "error": ("error", "on_error"),
        "window": ("surface", "on_surface"),
        "view": ("surface", "on_surface"),
        "headerbar": ("surface_container", "on_surface"),
        "popover": ("surface_container", "on_surface"),
        "card": ("surface_container", "on_surface"),
        "dialog": ("surface", "on_surface"),
        "sidebar": ("surface_container", "on_surface"),
        "secondary_sidebar": ("surface", "on_surface"),
        "success": ("secondary", "on_secondary"),
        "warning": ("tertiary", "on_tertiary"),
    }
    defs, props = [], []
    for name, (bg, fg) in names.items():
        for part, value in (("bg", c[bg]), ("fg", c[fg])):
            defs.append(f"@define-color {name}_{part}_color {value};")
            props.append(
                f"  --{name.replace('_', '-')}-{part}-color: {value};"
            )
    for name, key in (
        ("accent", "primary"),
        ("destructive", "error"),
        ("error", "error"),
        ("success", "secondary"),
        ("warning", "tertiary"),
    ):
        defs.append(f"@define-color {name}_color {c[key]};")
        props.append(f"  --{name}-color: {c[key]};")
    for name in ("headerbar", "sidebar"):
        defs.append(f"@define-color {name}_backdrop_color @window_bg_color;")
        props.append(f"  --{name}-backdrop-color: {c['surface']};")
    defs += [
        "@define-color theme_selected_bg_color @accent_bg_color;",
        "@define-color theme_selected_fg_color @accent_fg_color;",
    ]
    css = "\n".join(defs) + "\n"
    root = ":root {\n" + "\n".join(props) + "\n}\n"
    for version, text in (("3.0", css), ("4.0", css + root)):
        folder = CONFIG / f"gtk-{version}"
        write(folder / "beach.css", text)
        # @import has to come first in gtk.css
        rest = [
            line
            for line in read(folder / "gtk.css").splitlines()
            if not re.search(r'@import.*"(noctalia|beach)\.css"', line)
        ]
        write(
            folder / "gtk.css",
            "\n".join(['@import url("beach.css");', *rest]).rstrip() + "\n",
        )
    # Open GTK apps reload their CSS when the theme name changes
    key = ["org.gnome.desktop.interface", "gtk-theme"]
    run("gsettings", "set", *key, "Adwaita")
    run("gsettings", "set", *key, "adw-gtk3-dark")


def kde(c):
    def rgb(value):
        return ",".join(str(int(value[i : i + 2], 16)) for i in (1, 3, 5))

    raised = mix(c["surface_container"], c["outline_variant"], 0.4)
    groups = {
        "Button": (raised, c["surface_container"], c["on_surface"]),
        "Complementary": (c["surface"], c["surface_container"], c["on_surface"]),
        "Header": (c["surface_container"], c["surface"], c["on_surface"]),
        "Header][Inactive": (c["surface"], c["surface_container"], c["on_surface"]),
        "Selection": (c["secondary"], c["primary"], c["on_secondary"]),
        "Tooltip": (c["surface_container"], c["surface"], c["on_surface"]),
        "View": (c["surface"], c["surface_container"], c["on_surface"]),
        "Window": (c["surface_container"], c["surface"], c["on_surface"]),
    }
    sections = {}
    for name, (normal, alternate, text) in groups.items():
        selected = name == "Selection"
        sections[f"Colors:{name}"] = {
            "BackgroundNormal": rgb(normal),
            "BackgroundAlternate": rgb(alternate),
            "DecorationFocus": rgb(c["primary"]),
            "DecorationHover": rgb(c["primary"]),
            "ForegroundActive": rgb(text if selected else c["primary"]),
            "ForegroundInactive": rgb(text if selected else c["on_surface_variant"]),
            "ForegroundLink": rgb(text if selected else c["primary"]),
            "ForegroundNegative": rgb(c["error"]),
            "ForegroundNeutral": rgb(c["tertiary"]),
            "ForegroundNormal": rgb(text),
            "ForegroundPositive": rgb(c["secondary"]),
            "ForegroundVisited": rgb(c["tertiary"]),
        }
    sections["WM"] = {
        "activeBackground": rgb(c["surface_container"]),
        "activeForeground": rgb(c["on_surface"]),
        "inactiveBackground": rgb(c["surface"]),
        "inactiveForeground": rgb(c["on_surface_variant"]),
    }
    sections["General"] = {"ColorScheme": "beach", "Name": "beach"}
    # KDE derives light and dark shades from the window colour. With its default
    # contrast (7), "light" on a near-black window is almost white.
    sections["KDE"] = {"contrast": "0"}

    def render(items):
        return [
            line
            for name, keys in items.items()
            for line in (f"[{name}]", *(f"{k}={v}" for k, v in keys.items()), "")
        ]

    data = Path(os.environ.get("XDG_DATA_HOME") or HOME / ".local/share")
    scheme = data / "color-schemes/beach.colors"
    write(scheme, "\n".join(render(sections)))

    # kdeglobals also holds other settings: replace the colour groups only
    kept, group = [], ""
    for line in read(CONFIG / "kdeglobals").splitlines():
        if line.startswith("["):
            group = line.strip()[1:-1]
        if group.startswith(("Colors:", "ColorEffects:")) or group == "WM":
            continue
        if group == "General" and line.startswith(("ColorScheme=", "ColorSchemeHash=")):
            continue
        kept.append(line)
        if line.strip() == "[General]":
            kept.append("ColorScheme=beach")
    if "[General]" not in kept:
        kept += ["", "[General]", "ColorScheme=beach"]
    colours = {k: v for k, v in sections.items() if k not in ("General", "KDE")}
    text = "\n".join(kept).rstrip() + "\n\n" + "\n".join(render(colours))
    if write(CONFIG / "kdeglobals", text):
        # running KDE apps repaint on this signal (0 = palette changed)
        run(
            "dbus-send", "--session", "--type=signal", "/KGlobalSettings",
            "org.kde.KGlobalSettings.notifyChange", "int32:0", "int32:0",
        )


def kitty(c, font):
    t = c["terminal"]
    lines = [
        f"background {t['background']}",
        f"foreground {t['foreground']}",
        f"cursor {t['cursor']}",
        f"cursor_text_color {t['cursor_text']}",
        f"selection_background {t['selection_bg']}",
        f"selection_foreground {t['selection_fg']}",
        f"url_color {c['primary']}",
        f"active_border_color {c['primary']}",
        f"inactive_border_color {c['outline_variant']}",
        f"active_tab_background {c['primary']}",
        f"active_tab_foreground {c['on_primary']}",
        f"inactive_tab_background {c['surface_container']}",
        f"inactive_tab_foreground {c['on_surface_variant']}",
    ]
    for i, name in enumerate(ANSI):
        lines.append(f"color{i} {t['normal'][name]}")
        lines.append(f"color{i + 8} {t['bright'][name]}")
    if font:
        lines.append(f"font_family {font}")
    if write(CONFIG / "kitty/themes/beach.conf", "\n".join(lines) + "\n"):
        # the process is called .kitty-wrapped on NixOS
        run("pkill", "-USR1", "-u", str(os.getuid()), r"^(\.)?kitty(-wrapped)?$")


def alacritty(c, font):
    t = c["terminal"]

    def table(name, items):
        return [f"[colors.{name}]", *(f"{k} = '{v}'" for k, v in items), ""]

    lines = (
        table("primary", [(k, t[k]) for k in ("background", "foreground")])
        + table("cursor", [("text", t["cursor_text"]), ("cursor", t["cursor"])])
        + table(
            "selection",
            [("text", t["selection_fg"]), ("background", t["selection_bg"])],
        )
        + table("normal", [(n, t["normal"][n]) for n in ANSI])
        + table("bright", [(n, t["bright"][n]) for n in ANSI])
    )
    if font:
        lines += ["[font.normal]", f"family = {json.dumps(font)}", ""]
    write(CONFIG / "alacritty/themes/beach.toml", "\n".join(lines))
    conf = CONFIG / "alacritty/alacritty.toml"
    old = read(conf)
    if "beach.toml" not in old:
        theme = "~/.config/alacritty/themes/beach.toml"
        if "noctalia.toml" in old:
            new = re.sub(r'"[^"]*noctalia\.toml"', f'"{theme}"', old)
        elif not old.strip():
            new = f'[general]\nimport = ["{theme}"]\n'
        else:
            return  # your own config: add the import yourself
        write(conf, new)


def btop(c):
    colours = {
        "main_bg": "surface",
        "main_fg": "on_surface",
        "title": "primary",
        "hi_fg": "tertiary",
        "selected_bg": "hover",
        "selected_fg": "on_hover",
        "inactive_fg": "on_surface_variant",
        "proc_misc": "secondary",
        "cpu_box": "outline_variant",
        "mem_box": "outline_variant",
        "net_box": "outline_variant",
        "proc_box": "outline_variant",
        "div_line": "outline_variant",
    }
    lines = [f'theme[{k}]="{c[v]}"' for k, v in colours.items()]
    for graph in (
        "temp", "cpu", "free", "cached", "available", "used", "download", "upload",
    ):
        for part, key in (("start", "secondary"), ("mid", "primary"), ("end", "tertiary")):
            lines.append(f'theme[{graph}_{part}]="{c[key]}"')
    write(CONFIG / "btop/themes/beach.theme", "\n".join(lines) + "\n")
    conf = CONFIG / "btop/btop.conf"
    old = read(conf)
    new = re.sub(r"(?m)^color_theme\s*=.*$", 'color_theme = "beach"', old)
    if "color_theme" not in old:
        new = old + 'color_theme = "beach"\n'
    if write(conf, new):
        run("pkill", "-USR2", "-u", str(os.getuid()), "-x", "btop")


def hyprland(c):
    keys = ("primary", "secondary", "outline_variant")
    body = ", ".join(f'{k} = "rgb({c[k][1:]})"' for k in keys)
    text = f"-- Written by beach-theme\nreturn {{ colors = {{ {body} }} }}\n"
    if write(CONFIG / "hypr/beach.lua", text):
        run("hyprctl", "reload")


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    colours = json.loads(Path(sys.argv[1]).read_text())["dark"]
    font = sys.argv[2] if len(sys.argv) == 3 else ""
    failed = False
    for app in (gtk, kde, kitty, alacritty, btop, hyprland):
        try:
            app(colours, font) if app in (kitty, alacritty) else app(colours)
        except Exception as e:  # one app must not stop the others
            print(f"{app.__name__}: {e!r}", file=sys.stderr)
            failed = True
    sys.exit(failed)


if __name__ == "__main__":
    main()
