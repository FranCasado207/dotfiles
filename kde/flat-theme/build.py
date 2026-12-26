#!/usr/bin/env python3
"""Generate the Flat Plasma theme SVGs: flat, square dock and task indicators."""
from pathlib import Path

ROOT = Path(__file__).parent
BG, LINE, PLATE, HOVER, DOT, ACCENT, ALERT = (
    "#202326", "#41474d", "#31363b", "#3a4046", "#7f8a93", "#3daee9", "#da4453")
NAMES = ("topleft", "top", "topright", "left", "center", "right",
         "bottomleft", "bottom", "bottomright")


def rect(x, y, w, h, fill, rx=0):
    return [(x, y, w, h, fill, rx)]


def path(x0, y0, x1, y1, radii, fill, opacity=1):
    """A rectangle whose corners (tl, tr, br, bl) each have their own radius."""
    tl, tr, br, bl = radii
    return (f'<path d="M{x0 + tl},{y0} H{x1 - tr} Q{x1},{y0} {x1},{y0 + tr} V{y1 - br} '
            f'Q{x1},{y1} {x1 - br},{y1} H{x0 + bl} Q{x0},{y1} {x0},{y1 - bl} V{y0 + tl} '
            f'Q{x0},{y0} {x0 + tl},{y0} Z" fill="{fill}" fill-opacity="{opacity}"/>')


def clip(shape, cx0, cy0, cx1, cy1, offset):
    """The part of a rounded rectangle inside one cell (QtSvg has no clipping)."""
    x, y, w, h, fill, r = shape
    x0, y0, x1, y1 = max(x, cx0), max(y, cy0), min(x + w, cx1), min(y + h, cy1)
    if x1 <= x0 or y1 <= y0:
        return ""
    left, top, right, bottom = x0 == x, y0 == y, x1 == x + w, y1 == y + h
    radii = tuple(min(r, x1 - x0, y1 - y0) if on else 0 for on in
                  (left and top, right and top, right and bottom, left and bottom))
    return path(x0 + offset, y0, x1 + offset, y1, radii, fill)


def nine(prefix, corner, mid, body, offset):
    """Slice one drawing into the nine elements of a frame."""
    spans = ((0, corner), (corner, corner + mid), (corner + mid, corner * 2 + mid))
    out = []
    for i, name in enumerate(NAMES):
        x0, x1 = spans[i % 3]
        y0, y1 = spans[i // 3]
        bounds = path(offset + x0, y0, offset + x1, y1, (0, 0, 0, 0), BG, 0)
        shapes = "".join(clip(s, x0, y0, x1, y1, offset) for s in body)
        out.append(f'<g id="{prefix}{name}">{bounds}{shapes}</g>')
    return "".join(out)


def hints(prefix, top, bottom, left, right):
    sizes = {"top": (1, top), "bottom": (1, bottom), "left": (left, 1), "right": (right, 1)}
    return "".join(
        f'<rect id="{prefix}hint-{side}-margin" x="0" y="100" width="{w}" height="{h}" fill="none"/>'
        for side, (w, h) in sizes.items())


def svg(body):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="400" height="120">{body}</svg>\n'


def panel():
    # corners stay tiny: two of them set the minimum thickness of every panel,
    # including the 30px one hidden behind Waybar
    body = rect(0, 0, 36, 36, LINE) + rect(1, 1, 34, 34, BG)
    mask = rect(0, 0, 36, 36, BG)  # limits blur to the panel shape
    dock = nine("", 2, 32, body, 0) + nine("mask-", 2, 32, mask, 80)
    # "north-" is used by top-edge panels: the ones behind Waybar. They must be
    # see-through, as KWin raises them over it while switching desktops.
    top = nine("north-", 2, 32, [], 160)
    return svg(dock + top + hints("", 2, 2, 8, 8) + hints("north-", 2, 2, 8, 8))


def tasks():
    states = {  # prefix: (plate colour, indicator width, indicator colour)
        "normal": (None, 4, DOT),
        "minimized": (None, 4, DOT),
        "hover": (HOVER, 4, DOT),
        "focus": (PLATE, 16, ACCENT),
        "attention": (PLATE, 16, ALERT),
    }
    parts = ['<rect id="hint-stretch-borders" x="0" y="110" width="1" height="1" fill="none"/>']
    for n, (prefix, (plate, width, colour)) in enumerate(states.items()):
        body = rect(0, 4, 56, 44, plate, rx=0) if plate else []
        body += rect(28 - width / 2, 49, width, 3, colour, rx=0)
        parts.append(nine(f"{prefix}-", 12, 32, body, n * 64))
        parts.append(hints(f"{prefix}-", 3, 7, 4, 4))
    return svg("".join(parts))


for variant in ("", "solid", "translucent"):
    folder = ROOT / variant / "widgets"
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "panel-background.svg").write_text(panel())
(ROOT / "widgets" / "tasks.svg").write_text(tasks())
