#!/usr/bin/env python3
"""plasbeach_cursors.py <palette.json> <icons folder> [style...]

Draws the plasbeach cursors in the colours of a palette (assets/palettes) and
writes them as cursor themes, plasbeach-<style>, in the icons folder.

The shapes are polygons on a 32x32 grid and a style decides how a polygon looks.
"pixel" is apart: its drawings are the text pictures at the end of PIXELS.
Needs resvg and Pillow.
"""

import json
import math
import os
import struct
import subprocess
import sys
import tempfile
import zlib
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image

STYLES = ["neon", "crystal", "diamond", "pixel"]
SIZES = [*range(16, 65, 4), 96]  # 96: 48 on a screen scaled to 200 %
FRAMES = 8  # of the animated ones
DELAY = 90  # ms per frame


# ── Shapes ──────────────────────────────────────────────────────────────────
def turn(points, degrees):
    a = math.radians(degrees)
    c, s = math.cos(a), math.sin(a)
    return [
        (16 + (x - 16) * c - (y - 16) * s, 16 + (x - 16) * s + (y - 16) * c)
        for x, y in points
    ]


def ngon(x, y, r, n, start=0.0):
    step = 2 * math.pi / n
    return [
        (x + r * math.cos(start + step * i), y + r * math.sin(start + step * i))
        for i in range(n)
    ]


def square(x, y, r):
    """The diamond of the logo."""
    return [(x, y - r), (x + r, y), (x, y + r), (x - r, y)]


def box(x1, y1, x2, y2):
    return [(x1, y1), (x2, y1), (x2, y2), (x1, y2)]


ARROW = [(5, 3), (5, 25), (11, 19), (21, 19)]
HAND = [
    (12, 3), (14, 3), (15.5, 4.5), (15.5, 12), (18.5, 12), (19.5, 13.5), (22, 13.5),
    (23, 15), (25, 15), (26.5, 16.5), (26.5, 23), (23.5, 29), (13, 29), (5, 20),
    (5, 18), (6.5, 16.5), (8, 16.5), (10.5, 19), (10.5, 4.5),
]  # fmt: skip
OPEN_HAND = [
    (8.5, 17), (8.5, 7.5), (9.7, 6.2), (11.3, 6.2), (12.6, 7.4), (12.6, 5.2), (13.8, 4),
    (15.4, 4), (16.7, 5.2), (16.7, 6.6), (17.9, 5.6), (19.5, 5.6), (20.8, 6.8),
    (20.8, 9.6), (22, 8.8), (23.4, 8.8), (24.8, 10), (24.8, 22), (22, 28), (12.5, 28),
    (4, 19), (4, 17), (5.5, 15.5), (7, 15.5),
]  # fmt: skip
FIST = [
    (8.5, 17), (8.5, 12), (9.7, 10.8), (11.3, 10.8), (12.6, 11.4), (13.8, 10), (15.4, 10),
    (16.7, 11), (17.9, 10.4), (19.5, 10.4), (20.8, 11.8), (22, 11.4), (23.4, 11.4),
    (24.8, 12.8), (24.8, 22), (22, 28), (12.5, 28), (6, 21), (6, 18.5), (7, 17),
]  # fmt: skip
BEAM = [
    (11, 4), (14.5, 4), (16, 5.5), (17.5, 4), (21, 4), (21, 6.5), (18.5, 6.5), (17.2, 8),
    (17.2, 24), (18.5, 25.5), (21, 25.5), (21, 28), (17.5, 28), (16, 26.5), (14.5, 28),
    (11, 28), (11, 25.5), (13.5, 25.5), (14.8, 24), (14.8, 8), (13.5, 6.5), (11, 6.5),
]  # fmt: skip
DOUBLE = [
    (3, 16), (9.5, 9.5), (9.5, 14), (22.5, 14), (22.5, 9.5), (29, 16), (22.5, 22.5),
    (22.5, 18), (9.5, 18), (9.5, 22.5),
]  # fmt: skip
FOUR = [
    (16, 3), (21, 8), (18, 8), (18, 14), (24, 14), (24, 11), (29, 16), (24, 21), (24, 18),
    (18, 18), (18, 24), (21, 24), (16, 29), (11, 24), (14, 24), (14, 18), (8, 18), (8, 21),
    (3, 16), (8, 11), (8, 14), (14, 14), (14, 8), (11, 8),
]  # fmt: skip
SPLIT = [
    [(3, 16), (10, 9), (10, 23)],
    box(14.3, 5, 17.7, 27),
    [(29, 16), (22, 9), (22, 23)],
]
CROSS = [
    (14.7, 4), (17.3, 4), (17.3, 14.7), (28, 14.7), (28, 17.3), (17.3, 17.3),
    (17.3, 28), (14.7, 28), (14.7, 17.3), (4, 17.3), (4, 14.7), (14.7, 14.7),
]  # fmt: skip
PENCIL = [(4, 28), (6, 20.5), (21.5, 5), (27, 10.5), (11.5, 26)]
HANDLE = [(18, 20.5), (20.5, 18), (29, 26.5), (26.5, 29)]
OCTAGON = ngon(16, 16, 11.5, 8, math.pi / 8)
OCTAGON_HOLE = ngon(16, 16, 7, 8, math.pi / 8)
LENS = ngon(13, 13, 9.5, 8, math.pi / 8)
LENS_HOLE = ngon(13, 13, 6.2, 8, math.pi / 8)
SLASH = [(9.2, 11.2), (11.2, 9.2), (22.8, 20.8), (20.8, 22.8)]
RING, RING_HOLE = square(16, 16, 12), square(16, 16, 5.5)

# name: (polygons, gem of the diamond style, extra lines, hot spot, turned by)
SHAPES = {
    "default": ([ARROW], (18, 25, 4.2), [], (4.5, 2), 0),
    "pointer": ([HAND], (18.2, 21, 3.8), [], (13, 2), 0),
    "grab": (
        [OPEN_HAND],
        (16.7, 21, 3.6),
        [[(12.6, 8), (12.6, 14)], [(16.7, 7), (16.7, 14)], [(20.8, 9.5), (20.8, 14.5)]],
        (16, 14),
        0,
    ),
    "grabbing": (
        [FIST],
        (16.7, 21.5, 3.4),
        [[(12.6, 12), (12.6, 15.5)], [(16.7, 12), (16.7, 15.5)], [(20.8, 12.5), (20.8, 16)]],
        (16, 16),
        0,
    ),
    "text": ([BEAM], (16, 16, 3.2), [], (16, 16), 0),
    "vertical-text": ([BEAM], (16, 16, 3.2), [], (16, 16), 90),
    "ew-resize": ([DOUBLE], (16, 16, 4), [], (16, 16), 0),
    "ns-resize": ([DOUBLE], (16, 16, 4), [], (16, 16), 90),
    "nwse-resize": ([DOUBLE], (16, 16, 4), [], (16, 16), 45),
    "nesw-resize": ([DOUBLE], (16, 16, 4), [], (16, 16), -45),
    "col-resize": (SPLIT, None, [], (16, 16), 0),
    "row-resize": (SPLIT, None, [], (16, 16), 90),
    "all-scroll": ([FOUR], (16, 16, 4), [], (16, 16), 0),
    "crosshair": ([CROSS], (16, 16, 3.2), [], (16, 16), 0),
    "pencil": ([PENCIL], None, [[(18, 8.5), (23.5, 14)]], (3.5, 28.5), 0),
}
# the arrow with a small sign next to it
BADGES = {
    "copy": [
        [(-1.5, -5), (1.5, -5), (1.5, -1.5), (5, -1.5), (5, 1.5), (1.5, 1.5), (1.5, 5),
         (-1.5, 5), (-1.5, 1.5), (-5, 1.5), (-5, -1.5), (-1.5, -1.5)],
    ],
    "alias": [
        [(-5, 5), (-5, -1), (-2.5, -3.5), (0.5, -3.5), (0.5, -6), (5.5, -2), (0.5, 2),
         (0.5, -0.5), (-1.5, -0.5), (-2, 0), (-2, 5)],
    ],
    "help": [
        [(-4, -6), (2, -6), (4.5, -3.8), (4.5, -1), (1.5, 1.5), (-1.5, 1.5), (-1.5, -0.5),
         (1.5, -2.3), (1.5, -3), (0.8, -3.4), (-4, -3.4)],
        box(-1.5, 3.4, 1.5, 6.2),
    ],
    "context-menu": [box(-5, -5.6, 5, -3), box(-5, -1.3, 5, 1.3), box(-5, 3, 5, 5.6)],
}  # fmt: skip
CENTERED = ["wait", "not-allowed", "zoom-in", "zoom-out"]
NAMES = [*SHAPES, *BADGES, *CENTERED, "progress", "no-drop"]
ANIMATED = {"wait", "progress"}

# Other names apps ask for: CSS, X11 and the hashes of old Qt and GTK versions
ALIASES = {
    "default": "left_ptr arrow top_left_arrow right_ptr X_cursor x-cursor pirate center_ptr "
    "up-arrow sb_up_arrow",
    "pointer": "hand2 pointing_hand 9d800788f1b08800ae810202380a0822 "
    "e29285e634086352946a0e7090d73106",
    "grab": "hand1 openhand",
    "grabbing": "closedhand dnd-move dnd-none fcf21c00b30f7e3f83fe0dfd12e71cff",
    "text": "xterm ibeam",
    "progress": "left_ptr_watch half-busy 00000000000000020006000e7e9ffc3f "
    "08e8e1c95fe2fc01f976f1e063a24ccd 3ecb610c1bf2410f44200f48c40d3599",
    "wait": "watch",
    "help": "question_arrow left_ptr_help whats_this dnd-ask 5c6cd98b3f3ebcb1f9c7f1c204630408 "
    "d9ce0ab605698f320427677b458ad60b",
    "copy": "dnd-copy 1081e37283d90000800003c07f3ef6bf 6407b0e94181790501fd1e167b474872 "
    "b66166c04f8c3109214a4fbd64a50fc8",
    "alias": "link dnd-link 3085a0e285430894940527032f8b26df 640fb0e74195791501fd1ed57b41487f "
    "a2a266d0498c3104214a47bd64ab0fc8",
    "no-drop": "dnd_no_drop dnd-no-drop",
    "not-allowed": "crossed_circle circle forbidden 03b6e0fcb3499374a867c041f52298f0",
    "all-scroll": "move fleur size_all all-resize 4498f0e0c1937ffe01fd06f973665830 "
    "9081237383d90e509aa00f00170e968f",
    "ew-resize": "e-resize w-resize left_side right_side h_double_arrow sb_h_double_arrow "
    "size_hor size-hor 028006030e0e7ebffc7f7070c0600140",
    "ns-resize": "n-resize s-resize top_side bottom_side v_double_arrow sb_v_double_arrow "
    "double_arrow size_ver size-ver 00008160000006810000408080010102",
    "nwse-resize": "nw-resize se-resize top_left_corner bottom_right_corner bd_double_arrow "
    "size_fdiag c7088f0f3e6c8088236ef8e1e3e70000",
    "nesw-resize": "ne-resize sw-resize top_right_corner bottom_left_corner fd_double_arrow "
    "size_bdiag fcf1c3c7cd4491d801f1e1c78f100000",
    "col-resize": "split_h 14fef782d02440884392942c11205230",
    "row-resize": "split_v 2870a09082c103050810ffdffffe0204",
    "crosshair": "cross tcross cell plus cross_reverse diamond_cross color-picker",
    "pencil": "draft",
}


# ── Styles ──────────────────────────────────────────────────────────────────
def mix(a, b, t):
    """Colour t of the way from a to b."""
    pa, pb = ([int(c[i : i + 2], 16) for i in (1, 3, 5)] for c in (a, b))
    return "#" + "".join(f"{round(x + (y - x) * t):02x}" for x, y in zip(pa, pb))


def path(polygons):
    return "".join(
        "M" + " ".join(f"{x:.3f},{y:.3f}" for x, y in p) + "Z" for p in polygons
    )


def draw(polygons, fill="none", line="none", width=0.0, opacity=1.0):
    join = "round" if opacity < 1 else "miter"
    return (
        f'<path d="{path(polygons)}" fill="{fill}" fill-rule="evenodd" stroke="{line}" '
        f'stroke-width="{width}" stroke-linejoin="{join}" stroke-miterlimit="3" '
        f'opacity="{opacity}"/>'
    )


def strokes(lines, color, width):
    return "".join(
        f'<path d="M{x1},{y1} L{x2},{y2}" stroke="{color}" stroke-width="{width}"/>'
        for (x1, y1), (x2, y2) in lines
    )


def move(polygons, x, y, scale=1.0):
    return [[(x + px * scale, y + py * scale) for px, py in p] for p in polygons]


def around(t):
    """Point of the wait ring, t turns after the top."""
    corners = square(16, 16, 9)
    i, rest = divmod((t % 1) * 4, 1)
    (x1, y1), (x2, y2) = corners[int(i)], corners[(int(i) + 1) % 4]
    return x1 + (x2 - x1) * rest, y1 + (y2 - y1) * rest


class Vector:
    """What the styles drawn with polygons share."""

    def __init__(self, palette):
        self.primary = palette["primary"]
        self.secondary = palette["secondary"]
        self.tertiary = palette["tertiary"]
        self.dark = palette["surface"]
        self.text = palette["on_surface"]

    # to fill in: body (main shape), badge (small sign), wait (animated ring)
    def gem(self, spot):
        return ""

    def svg(self, name, frame, _size):
        if name in SHAPES:
            polygons, gem, lines, _, angle = SHAPES[name]
            out = self.body([turn(p, angle) for p in polygons], name, lines)
            return out + (self.gem(gem) if gem else "")
        if name in BADGES:
            return self.body([ARROW], "default", []) + self.badge(
                move(BADGES[name], 23, 24, 0.95)
            )
        if name == "wait":
            return self.wait(frame / FRAMES)
        if name == "progress":
            return self.body([ARROW], "default", []) + (
                f'<g transform="translate(14.5 15.5) scale(.55)">{self.wait(frame / FRAMES)}</g>'
            )
        if name == "no-drop":
            return self.body([ARROW], "default", []) + (
                f'<g transform="translate(14.5 15.5) scale(.55)">{self.forbidden()}</g>'
            )
        if name == "not-allowed":
            return self.forbidden()
        sign = [box(9.5, 11.9, 16.5, 14.1)]
        if name == "zoom-in":
            sign.append(box(11.9, 9.5, 14.1, 16.5))
        return (
            self.body([HANDLE], name, [])
            + self.body([LENS, LENS_HOLE], name, [])
            + "".join(draw([s], self.tertiary) for s in sign)
        )

    def forbidden(self):
        return self.body([OCTAGON, OCTAGON_HOLE], "not-allowed", []) + self.badge([SLASH])


class Neon(Vector):
    """Dark inside, glowing line."""

    def lit(self, polygons, color, glow=True):
        out = ""
        if glow:
            out += draw(polygons, "none", color, 6, 0.16) + draw(polygons, "none", color, 4.6, 0.28)
        return (
            out
            + draw(polygons, self.dark, self.dark, 3.6)
            + draw(polygons, self.dark, mix(color, self.text, 0.25), 1.8)
        )

    def body(self, polygons, name, lines):
        color = self.tertiary if name == "not-allowed" else self.primary
        return self.lit(polygons, color) + strokes(lines, mix(color, self.text, 0.25), 1.2)

    def badge(self, polygons):
        return self.lit(polygons, self.tertiary, glow=False)

    def wait(self, t):
        x, y = around(t)
        return (
            self.lit([RING, RING_HOLE], self.primary)
            + draw([square(x, y, 3.4)], self.tertiary, self.dark, 1)
        )


class Crystal(Vector):
    """Cut in facets of different colours, with a light edge."""

    def __init__(self, palette):
        super().__init__(palette)
        self.edge = mix(self.primary, self.text, 0.75)
        self.deep = mix(self.secondary, self.dark, 0.35)
        s, p, t = self.secondary, self.primary, self.tertiary
        self.facets = {
            "default": [([(5, 3), (5, 25), (11, 19)], s), ([(5, 3), (11, 19), (21, 19)], t)],
            "pointer": [
                (HAND, s),
                ([(12, 3), (10.5, 4.5), (10.5, 19), (13, 16)], p),
                ([(12, 3), (14, 3), (15.5, 4.5), (15.5, 12), (18.5, 12), (19.5, 13.5), (13, 16)], t),
                ([(13, 16), (26.5, 23), (23.5, 29), (13, 29)], self.deep),
                ([(13, 16), (10.5, 19), (8, 16.5), (6.5, 16.5), (5, 18), (5, 20), (13, 29)], p),
            ],
        }

    def body(self, polygons, name, lines):
        out = draw(polygons, self.dark, self.dark, 4.2)
        if name in self.facets:
            out += "".join(draw([p], c, c, 0.2) for p, c in self.facets[name])
        else:
            # light from the top left: cut along the other diagonal
            clip = f"c{zlib.crc32(path(polygons).encode())}"
            corner = [(0, 0), (32, 0), (0, 32)]
            if name in ("ew-resize", "col-resize", "vertical-text"):
                corner = box(0, 0, 32, 16)
            elif name in ("ns-resize", "row-resize", "text"):
                corner = box(0, 0, 16, 32)
            elif name == "nwse-resize":
                corner = [(0, 0), (32, 0), (32, 32)]
            out += draw(polygons, self.secondary) + (
                f'<clipPath id="{clip}"><path d="{path([corner])}"/></clipPath>'
                f'<g clip-path="url(#{clip})">{draw(polygons, self.tertiary)}</g>'
            )
        return out + draw(polygons, "none", self.edge, 1.1) + strokes(lines, self.edge, 1)

    def badge(self, polygons):
        return draw(polygons, self.dark, self.dark, 3.4) + draw(polygons, self.primary, self.edge, 1)

    def ring(self, outer, inner, colors):
        n = len(outer)
        out = draw([outer, inner], self.dark, self.dark, 4)
        for i in range(n):
            j = (i + 1) % n
            out += draw([[outer[i], outer[j], inner[j], inner[i]]], colors[i], self.edge, 0.9)
        return out

    def wait(self, t):
        def color(i):
            # how far this facet is behind the light going round
            behind = (t * 4 - i) % 4
            return mix(self.tertiary, self.deep, min(behind, 4 - behind) / 2)

        return self.ring(RING, RING_HOLE, [color(i) for i in range(4)])

    def forbidden(self):
        colors = [self.tertiary, self.secondary] * 4
        return self.ring(OCTAGON, OCTAGON_HOLE, colors) + draw([SLASH], self.tertiary, self.edge, 0.9)


class Diamond(Vector):
    """The lines of the logo, and its diamond."""

    def __init__(self, palette):
        super().__init__(palette)
        self.line = mix(self.primary, self.text, 0.45)
        self.fill = mix(self.secondary, self.dark, 0.55)

    def body(self, polygons, name, lines):
        out = draw(polygons, self.dark, self.dark, 4) + draw(polygons, self.fill, self.line, 1.7)
        if name == "default":
            inner = [(8, 11), (8, 17.5), (10, 15.7), (14.5, 15.7)]
            out += draw([inner], "none", self.line, 1, 0.75)
        return out + strokes(lines, self.line, 1.1)

    def badge(self, polygons):
        return draw(polygons, self.dark, self.dark, 3) + draw(polygons, self.tertiary, self.line, 0.9)

    def gem(self, spot):
        gem = [square(*spot)]
        return draw(gem, self.dark, self.dark, 3) + draw(gem, self.tertiary, self.line, 1.3)

    def wait(self, t):
        return self.body([RING, RING_HOLE], "wait", []) + self.gem((*around(t), 3.2))


# "#" outline, "o" main colour, "+" shade
PIXELS = {
    "default": """
#...........
##..........
#o#.........
#oo#........
#oo+#.......
#oo++#......
#oo+++#.....
#oo++++#....
#oo+####....
#o##+#......
##.#++#.....
....##......""",
    "pointer": """
...##.......
..#oo#......
..#oo#......
..#oo###....
..#oo#oo##..
###oo#oo#o#.
#o#oooooo+#.
#oooooooo+#.
.#ooooooo+#.
..#ooooo+#..
..#+++++#...
...#####....""",
    "grab": """
....##......
..##oo##....
.#oo#oo###..
.#oo#oo#oo#.
.#oo#oo#oo##
.#oo#oo#oo+#
##ooooooooo+#
#o#ooooooo+#
#ooooooooo+#
.#ooooooo+#.
..#+++++#...
...#####....""",
    "grabbing": """
............
............
............
..##.##.##..
.#oo#oo#oo#.
.#oo#oo#oo+#
.#ooooooooo#
#o#ooooooo+#
#ooooooooo+#
.#ooooooo+#.
..#+++++#...
...#####....""",
    "text": """
..###.###...
..#oo#oo#...
..###o###...
....#o#.....
....#o#.....
....#o#.....
....#o#.....
....#o#.....
..###o###...
..#++#++#...
..###.###...
............""",
    "ew-resize": """
............
............
...##..##...
..#o#..#o#..
.#oo####oo#.
#ooooooooo+#
#+ooooooo++#
.#++####++#.
..#+#..#+#..
...##..##...
............
............""",
    "nwse-resize": """
#######.....
#oooo#......
#ooo#.......
#ooo+#......
#oo+o+#.#...
#o##+o+##...
##..#+o+#+#.
#....#+o++#.
......#+++#.
.....#++++#.
....#######.
............""",
    "col-resize": """
....#####...
....#o+#....
..#.#o+#.#..
.##.#o+#.##.
#o#.#o+#.#+#
oo###o+###++
oo###o+###++
#o#.#o+#.#+#
.##.#o+#.##.
..#.#o+#.#..
....#o+#....
....####....""",
    "all-scroll": """
.....##.....
....#oo#....
...#oooo#...
..###oo###..
.#o##oo##+#.
#oooooooo++#
#oooooo++++#
.#o##++##+#.
..###++###..
...#++++#...
....#++#....
.....##.....""",
    "crosshair": """
....####....
....#oo#....
....#oo#....
....#oo#....
#####oo#####
#oooooo++++#
#oooo++++++#
#####++#####
....#++#....
....#++#....
....#++#....
....####....""",
    "pencil": """
........##..
.......#++#.
......#o+++#
.....#o#o++#
....#ooo#+#.
...#ooo+##..
..#ooo+#....
.#ooo+#.....
.#oo+#......
#ooo#.......
#o##........
##..........""",
    "wait": """
.....##.....
....#oo#....
...#oooo#...
..#oo##oo#..
.#oo#..#oo#.
#oo#....#oo#
#oo#....#oo#
.#oo#..#oo#.
..#oo##oo#..
...#oooo#...
....#oo#....
.....##.....""",
    "not-allowed": """
...######...
..#oooooo#..
.#oo####oo#.
#oo#o#..#oo#
#o###oo#.#o#
#o#.#oo+##o#
#o#..#+oo#o#
#+#...#oo++#
#++#...#o++#
.#++####++#.
..#++++++#..
...######...""",
    "zoom-in": """
..#####.....
.#ooooo#....
#oo###oo#...
#o#.+.#o#...
#o#+++#o#...
#o#.+.#o#...
#oo###oo#...
.#oooooo+#..
..####o+++#.
.....##+++#.
.......#+#..
........#...""",
}
PIXELS["zoom-out"] = PIXELS["zoom-in"].replace("#.+.#", "#...#")
# drawn over the bottom right corner of the arrow
PIXEL_BADGES = {
    "copy": ["..###", "###+###", "#+++++#", "###+###", "..#+#", "..###"],
    "alias": ["..####", "###++#", "#++++#", "#+#++#", "#+####", "###"],
    "help": ["######", "#++++#", "####+#", ".#++##", ".####", ".#++#", ".####"],
    "context-menu": ["######", "#++++#", "######", "#++++#", "######"],
    "no-drop": ["##..##", "#+##+#", ".#++#", ".#++#", "#+##+#", "##..##"],
    "progress": ["..##", ".#oo#", "#o##o#", "#o##o#", ".#oo#", "..##"],
}


class Pixel(Vector):
    """12x12 pixels, always whole ones: the size goes up in steps."""

    @staticmethod
    def grid(name):
        def read(text):
            return [list(row.ljust(12, ".")[:12]) for row in text.strip("\n").split("\n")]

        def transpose(rows):
            return [list(row) for row in zip(*rows)]

        if name in PIXELS:
            return read(PIXELS[name])
        if name in PIXEL_BADGES:
            rows = read(PIXELS["default"])
            badge = PIXEL_BADGES[name]
            top, left = 12 - len(badge), 12 - max(map(len, badge))
            for y, row in enumerate(badge):
                for x, c in enumerate(row):
                    if c != ".":
                        rows[top + y][left + x] = c
            return rows
        if name == "nesw-resize":
            return [row[::-1] for row in read(PIXELS["nwse-resize"])]
        other = {
            "vertical-text": "text",
            "ns-resize": "ew-resize",
            "row-resize": "col-resize",
        }[name]
        return transpose(read(PIXELS[other]))

    @staticmethod
    def cell(size):
        return max(1, round(size / 12))

    def svg(self, name, frame, size):
        colors = {"#": self.dark, "o": self.primary, "+": self.tertiary}
        # the lit corner goes round
        cx, cy, reach = (6, 6, 12) if name == "wait" else (9, 9, 6)
        out = ""
        s = self.cell(size) * 32 / size
        for y, row in enumerate(self.grid(name)):
            for x, c in enumerate(row):
                if c == ".":
                    continue
                dx, dy = x + 0.5 - cx, y + 0.5 - cy
                if name in ANIMATED and c == "o" and max(abs(dx), abs(dy)) < reach / 2:
                    turns = (math.atan2(dx, -dy) / (2 * math.pi) - frame / FRAMES) % 1
                    c = "+" if turns < 0.3 else c
                out += f'<path d="M{x * s:.4f},{y * s:.4f}h{s:.4f}v{s:.4f}h-{s:.4f}z" fill="{colors[c]}"/>'
        return f'<g shape-rendering="crispEdges">{out}</g>'


CLASSES = {"neon": Neon, "crystal": Crystal, "diamond": Diamond, "pixel": Pixel}
PIXEL_HOT = {
    "default": (0, 0), "pointer": (3, 1), "grab": (6, 6), "grabbing": (6, 7),
    "text": (5, 5), "vertical-text": (5, 5), "nesw-resize": (6, 5), "nwse-resize": (5, 5),
    "pencil": (0, 11), "zoom-in": (4, 4), "zoom-out": (4, 4),
}  # fmt: skip


def hot_spot(style, name, size):
    arrow = name in BADGES or name in ("progress", "no-drop")
    if style == "pixel":
        x, y = PIXEL_HOT.get("default" if arrow else name, (6, 6))
        cell = Pixel.cell(size)
        return round((x + 0.5) * cell), round((y + 0.5) * cell)
    if arrow:
        name = "default"
    x, y = SHAPES[name][3] if name in SHAPES else (16, 16)
    if name.startswith("zoom"):
        x, y = 13, 13
    return round(x * size / 32), round(y * size / 32)


# ── Files ───────────────────────────────────────────────────────────────────
def extent(style, size):
    """Width of the picture: whole pixels need a bit more or less than size."""
    return 12 * Pixel.cell(size) if style == "pixel" else size


def render(style, palette, cells, size):
    """Pictures of [(name, frame), ...]: all drawn at once, side by side."""
    side = extent(style, size)
    look = CLASSES[style](palette)
    view = 32 * side / size
    svg = "".join(
        f'<svg x="{i * side}" width="{side}" height="{side}" viewBox="0 0 {view} {view}">'
        f"{look.svg(name, frame, size)}</svg>"
        for i, (name, frame) in enumerate(cells)
    )
    width = side * len(cells)
    with tempfile.TemporaryDirectory() as tmp:
        source, target = Path(tmp, "a.svg"), Path(tmp, "a.png")
        source.write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{side}">{svg}</svg>'
        )
        subprocess.run(["resvg", source, target], check=True, stdout=subprocess.DEVNULL)
        with Image.open(target) as sheet:
            sheet = sheet.convert("RGBA")
    return [sheet.crop((i * side, 0, (i + 1) * side, side)) for i in range(len(cells))]


def xcursor(images):
    """The Xcursor file of [(size, picture, (hot x, hot y), delay), ...]."""
    head = struct.pack("<4sIII", b"Xcur", 16, 0x10000, len(images))
    table, body = b"", b""
    start = len(head) + 12 * len(images)
    for size, image, (x, y), delay in images:
        table += struct.pack("<III", 0xFFFD0002, size, start + len(body))
        w, h = image.size
        body += struct.pack("<9I", 36, 0xFFFD0002, size, 1, w, h, x, y, delay)
        body += image.convert("RGBa").tobytes("raw", "BGRa")
    return head + table + body


def write_theme(style, palette, folder, title):
    """One cursor theme in folder. No Inherits: Hyprland would mix them up."""
    cells = [(n, f) for n in NAMES for f in range(FRAMES if n in ANIMATED else 1)]
    with ThreadPoolExecutor() as pool:
        sheets = list(pool.map(lambda s: render(style, palette, cells, s), SIZES))
    images = {name: [] for name in NAMES}
    for size, sheet in zip(SIZES, sheets):
        for (name, _), image in zip(cells, sheet):
            delay = DELAY if name in ANIMATED else 0
            images[name].append((size, image, hot_spot(style, name, size), delay))
    cursors = Path(folder, "cursors")
    cursors.mkdir(parents=True)
    for name in NAMES:
        (cursors / name).write_bytes(xcursor(images[name]))
        for alias in ALIASES.get(name, "").split():
            os.symlink(name, cursors / alias)
    Path(folder, "index.theme").write_text(
        f"[Icon Theme]\nName={title}\nComment=plasbeach cursors, {style}\n"
    )


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    palette = json.loads(Path(sys.argv[1]).read_text())["dark"]
    for style in sys.argv[3:] or STYLES:
        name = f"plasbeach-{style}"
        write_theme(style, palette, Path(sys.argv[2], name), name)


if __name__ == "__main__":
    main()
