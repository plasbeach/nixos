#!/usr/bin/env python3
"""beach-cursor: the mouse cursor and its size.

beach-cursor set <theme> <size> [palette.json]   use it everywhere, now
beach-cursor list [palette.json]                 installed themes and a picture
                                                 of each, as JSON

The plasbeach-* cursors are drawn in the colours of the palette.
"""

import hashlib
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

import plasbeach_cursors as plasbeach
from PIL import Image

HOME = Path.home()
DATA = Path(os.environ.get("XDG_DATA_HOME") or HOME / ".local/share")
STATE = Path(os.environ.get("XDG_STATE_HOME") or HOME / ".local/state") / "beach-shell"
ICONS = DATA / "icons"
OURS = [f"plasbeach-{style}" for style in plasbeach.STYLES]
# plasbeach-neon-0a1b2c3d: ours in the colours of another profile
DRAWN = re.compile(rf"({'|'.join(OURS)})-[0-9a-f]{{8}}")
KEEP = 3  # drawn themes to keep: open apps may still read the previous one


def run(*cmd):
    try:
        subprocess.run(cmd, check=False, capture_output=True, timeout=10)
    except (OSError, subprocess.TimeoutExpired):
        pass


def folders():
    """Where cursor themes are looked for, the user's own first."""
    found = [ICONS, HOME / ".icons"]
    for p in os.environ.get("XCURSOR_PATH", "").split(":"):
        if p:
            found.append(Path(p.replace("$HOME", str(HOME))).expanduser())
    for p in os.environ.get("XDG_DATA_DIRS", "").split(":"):
        if p:
            found.append(Path(p) / "icons")
    return list(dict.fromkeys(found))


def find(theme):
    if "/" in theme:
        return None
    for folder in folders():
        if (folder / theme / "cursors").is_dir():
            return folder / theme
    return None


def colours(palette):
    return json.loads(Path(palette).read_text())["dark"]


def drawn(theme, palette):
    """Name of one of our themes in these colours, drawn if it isn't yet."""
    style = theme.removeprefix("plasbeach-")
    source = Path(plasbeach.__file__).read_bytes()
    used = [palette[k] for k in ("primary", "secondary", "tertiary", "surface", "on_surface")]
    name = f"{theme}-{hashlib.sha256(source + json.dumps(used).encode()).hexdigest()[:8]}"
    target = ICONS / name
    if target.is_dir():
        os.utime(target)
        return name
    ICONS.mkdir(parents=True, exist_ok=True)
    # complete or not there at all
    with tempfile.TemporaryDirectory(dir=ICONS, prefix=".beach-cursor-") as tmp:
        plasbeach.write_theme(style, palette, Path(tmp, name), name)
        try:
            Path(tmp, name).rename(target)
        except OSError:
            if not target.is_dir():
                raise
    return name


def forget_old(current):
    old = [p for p in ICONS.glob("plasbeach-*") if DRAWN.fullmatch(p.name) and p.name != current]
    old.sort(key=lambda p: p.stat().st_mtime, reverse=True)
    for p in old[KEEP - 1 :]:
        shutil.rmtree(p, ignore_errors=True)


def set_cursor(theme, size, palette=None):
    size = max(8, min(256, int(size)))
    if theme in OURS and palette:
        theme = drawn(theme, colours(palette))
    elif not find(theme):
        sys.exit(f"beach-cursor: no cursor theme called {theme}")
    if not re.fullmatch(r"[\w .+-]+", theme):
        sys.exit(f"beach-cursor: strange theme name {theme!r}")

    # Hyprland, and the apps that let it draw the cursor (most of them)
    run("hyprctl", "setcursor", theme, str(size))
    # GTK apps
    interface = "org.gnome.desktop.interface"
    run("gsettings", "set", interface, "cursor-theme", theme)
    run("gsettings", "set", interface, "cursor-size", str(size))
    # KDE apps
    for key, value in (("cursorTheme", theme), ("cursorSize", str(size))):
        run("kwriteconfig6", "--file", "kcminputrc", "--group", "Mouse", "--key", key, value)
    # Apps started from now on (X11 ones only look here)...
    env = {
        f"{prefix}CURSOR_{key}": value
        for prefix in ("X", "HYPR")
        for key, value in (("THEME", theme), ("SIZE", str(size)))
    }
    run("hyprctl", "eval", " ".join(f'hl.env("{k}", "{v}")' for k, v in env.items()))
    run("systemctl", "--user", "set-environment", *(f"{k}={v}" for k, v in env.items()))
    # ... and from the next login, read by ~/.config/uwsm/env
    STATE.mkdir(parents=True, exist_ok=True)
    tmp = STATE / "cursor.env.tmp"
    tmp.write_text("".join(f"export {k}='{v}'\n" for k, v in env.items()))
    tmp.replace(STATE / "cursor.env")
    forget_old(theme)


def picture(theme_folder, target, size=48):
    """The arrow of a theme as a PNG."""
    for name in ("left_ptr", "default", "arrow"):
        file = theme_folder / "cursors" / name
        if file.is_file():
            break
    else:
        return False
    data = file.read_bytes()
    magic, header, _, count = struct.unpack_from("<4sIII", data)
    if magic != b"Xcur":
        return False
    images = [struct.unpack_from("<III", data, header + 12 * i) for i in range(count)]
    sizes = [(abs(nominal - size), at) for kind, nominal, at in images if kind == 0xFFFD0002]
    if not sizes:
        return False
    at = min(sizes)[1]
    start, _, _, _, w, h = struct.unpack_from("<6I", data, at)
    pixels = data[at + start : at + start + 4 * w * h]
    image = Image.frombytes("RGBa", (w, h), pixels, "raw", "BGRa").convert("RGBA")
    if box := image.getbbox():
        image = image.crop(box)
    image.thumbnail((size, size))
    image.save(target)
    return True


def list_themes(palette=None):
    cache = Path(os.environ.get("XDG_CACHE_HOME") or HOME / ".cache") / "beach-shell/cursors"
    cache.mkdir(parents=True, exist_ok=True)
    themes = {}
    for folder in folders():
        for theme in sorted(folder.glob("*/cursors")):
            theme = theme.parent
            if theme.name != "default" and not DRAWN.fullmatch(theme.name):
                themes.setdefault(theme.name, theme)
    names = [t for t in OURS if t in themes] + sorted(
        (t for t in themes if t not in OURS), key=str.lower
    )
    dark = colours(palette) if palette else None
    out = []
    for name in names:
        try:
            if name in OURS and dark:
                # a new file name for new colours, or the old picture stays up
                look = hashlib.sha256(json.dumps(dark).encode()).hexdigest()[:8]
                image = cache / f"{name}-{look}.png"
                if not image.exists():
                    for old in cache.glob(f"{name}-*.png"):
                        old.unlink()
                    style = name.removeprefix("plasbeach-")
                    drawing = plasbeach.render(style, dark, [("default", 0)], 48)[0]
                    drawing.crop(drawing.getbbox()).save(image)
            else:
                image = cache / f"{name}.png"
                if not picture(themes[name], image):
                    continue
        except (OSError, ValueError, struct.error, subprocess.CalledProcessError) as e:
            print(f"{name}: {e!r}", file=sys.stderr)
            continue
        out.append({"name": name, "image": str(image)})
    print(json.dumps(out))


def main():
    match sys.argv[1:]:
        case ["set", theme, size, *palette] if size.isdigit() and len(palette) < 2:
            set_cursor(theme, size, *palette)
        case ["list", *palette] if len(palette) < 2:
            list_themes(*palette)
        case _:
            sys.exit(__doc__)


if __name__ == "__main__":
    main()
