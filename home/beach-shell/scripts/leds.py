#!/usr/bin/env python3
"""beach-leds <palette.json> <style> [brightness]: give the LEDs of the
computer (fans, motherboard, memory, graphics card...) the colours of a profile.

style: "gradient" (the three accents, blended along each fan or strip),
       "solid" (the main colour) or "off" (dark)
brightness: 0 to 100

It talks to the OpenRGB service (modules/leds.nix), so everything OpenRGB
knows works. Finding no LEDs is not an error.
"""

import json
import sys
import time
from pathlib import Path

from openrgb import OpenRGBClient
from openrgb.utils import ModeColors, RGBColor, ZoneType

# A fan header can't tell how many LEDs are plugged into it: it says 0 until
# someone sets it in the OpenRGB app. This many are lit until then; colours sent
# past the last real LED do nothing.
UNKNOWN_LENGTH = 80
# LEDs after which the gradient starts again, about one or two fans
REPEAT = 24
# Modes that show the colours we send, best first
MODES = ("direct", "custom", "static")


def light(value, brightness):
    """#rrggbb to what the LEDs need. Screens apply a gamma curve and LEDs
    don't: sent as is, a purple comes out as a pale pink."""
    return tuple(
        (int(value[i : i + 2], 16) / 255) ** 2.2 * brightness for i in (1, 3, 5)
    )


def blend(colours, t):
    """Colour at t (0 to 1) of a loop through the colours."""
    t = t % 1 * len(colours)
    i = int(t)
    a, b = colours[i % len(colours)], colours[(i + 1) % len(colours)]
    return tuple(x + (y - x) * (t - i) for x, y in zip(a, b))


def rgb(colour):
    return RGBColor(*(round(c * 255) for c in colour))


def zone_colours(zone, colours):
    count = len(zone.leds)
    if count < 2 or zone.type == ZoneType.SINGLE:
        return [rgb(colours[0])] * count
    if zone.type == ZoneType.MATRIX and zone.matrix_map:  # keyboards: left to right
        out = [rgb(colours[0])] * count
        for row in zone.matrix_map:
            for x, led in enumerate(row):
                if led is not None and led < count:
                    out[led] = rgb(blend(colours, x / len(row)))
        return out
    length = min(count, REPEAT)
    return [rgb(blend(colours, i / length)) for i in range(count)]


def connect():
    """The service may still be starting right after the login."""
    for wait in (1, 2, 4, 8, 0):
        try:
            return OpenRGBClient(name="beach-shell")
        except (OSError, TimeoutError):
            if not wait:
                raise
            time.sleep(wait)


def set_lengths(client):
    """Give the headers of unknown length one. True when something changed."""
    changed = False
    for device in client.devices:
        for zone, data in zip(device.zones, device.data.zones):
            if not zone.leds and data.leds_max > 0:
                zone.resize(min(UNKNOWN_LENGTH, data.leds_max))
                changed = True
    return changed


def paint(device, colours):
    names = {mode.name.lower(): mode for mode in device.modes}
    mode = next((names[m] for m in MODES if m in names), None)
    if mode is None:
        print(f"{device.name}: no mode for fixed colours, left alone", file=sys.stderr)
        return
    if mode.color_mode == ModeColors.MODE_SPECIFIC:
        # one or a few colours for the whole device
        count = max(mode.colors_min or 1, min(len(colours), mode.colors_max or 1))
        mode.colors = [rgb(colours[i % len(colours)]) for i in range(count)]
        device.set_mode(mode)
        return
    device.set_mode(mode)
    if device.leds:
        device.set_colors(
            [c for zone in device.zones for c in zone_colours(zone, colours)], fast=True
        )


def main():
    if len(sys.argv) not in (3, 4) or sys.argv[2] not in ("gradient", "solid", "off"):
        sys.exit(__doc__)
    palette = json.loads(Path(sys.argv[1]).read_text())["dark"]
    style = sys.argv[2]
    brightness = float(sys.argv[3]) / 100 if len(sys.argv) == 4 else 1
    if style == "off":
        brightness = 0
    names = ("primary",) if style == "solid" else ("primary", "secondary", "tertiary")
    colours = [light(palette[n], max(0, min(1, brightness))) for n in names]

    try:
        client = connect()
    except (OSError, TimeoutError) as e:
        sys.exit(f"the OpenRGB service doesn't answer: {e}")
    if set_lengths(client):
        client.disconnect()
        client = connect()  # read the new lengths
    failed = False
    for device in client.devices:
        try:
            paint(device, colours)
            print(f"{device.name}: {len(device.leds)} LEDs")
        except Exception as e:  # one device must not stop the others
            print(f"{device.name}: {e!r}", file=sys.stderr)
            failed = True
    client.disconnect()
    if not client.devices:
        print("OpenRGB found no LEDs it can control")
    sys.exit(failed)


if __name__ == "__main__":
    main()
