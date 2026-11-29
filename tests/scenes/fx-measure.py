#!/usr/bin/env python3
"""Measurements for the fx-* scenes (T14), host side.

usage: fx-measure.py dots <capture.png> <label>
         where each dot of tests/fixtures/fx-grid.qml shows: its offset from
         where it was drawn (the pointer offset), in px
       fx-measure.py rows <capture.png> <x,y,w,h> <period>
         mean brightness of each row of a region, folded by the scanline
         period: the dark row shows as the low entry
       fx-measure.py zoom <reference.png> <ours.png> <out.png> <x,y,w,h> [scale]
         the same region of both at 300% (nearest neighbour), side by side
       fx-measure.py crop <in.png> <out.png> <x,y,w,h> [scale]
         one region, enlarged (nearest neighbour)
"""
import sys

from PIL import Image

SEARCH = 48


def points(w, h):
    out = [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)]
    for x in range(80, w - 40, 160):
        for y in range(60, h - 40, 160):
            out.append((x, y))
    return out


def find(img, px, py):
    """Centroid of the brightest spot near (px, py) in the green channel, or None."""
    x0, y0 = max(0, px - SEARCH), max(0, py - SEARCH)
    x1, y1 = min(img.width, px + SEARCH + 1), min(img.height, py + SEARCH + 1)
    win = img.crop((x0, y0, x1, y1))
    data = list(win.getdata())
    w = win.width
    peak = max(data)
    if peak < 40:
        return None
    i = data.index(peak)
    cx, cy = i % w, i // w
    sx = sy = sw = 0.0
    for yy in range(max(0, cy - 3), min(win.height, cy + 4)):
        for xx in range(max(0, cx - 3), min(w, cx + 4)):
            v = data[yy * w + xx]
            if v >= peak / 2:
                sx += xx * v; sy += yy * v; sw += v
    return x0 + sx / sw, y0 + sy / sw


def dots(path, label):
    img = Image.open(path).convert("RGB").split()[1]
    worst, shown, hidden, corners = 0.0, 0, 0, []
    rows = []
    for i, (px, py) in enumerate(points(img.width, img.height)):
        at = find(img, px, py)
        if at is None:
            hidden += 1
            rows.append(f"({px},{py}) not shown")
            if i < 4:
                corners.append(f"({px},{py}) not shown")
            continue
        dx, dy = at[0] - px, at[1] - py
        off = (dx * dx + dy * dy) ** 0.5
        worst = max(worst, off)
        shown += 1
        rows.append(f"({px},{py}) at ({at[0]:.1f},{at[1]:.1f}) offset {off:.1f}")
        if i < 4:
            corners.append(f"({px},{py}) offset {off:.1f}")
    print(f"{label}: {shown} dots shown, {hidden} not shown, largest offset {worst:.1f} px")
    print(f"{label}: corner pixels: " + "; ".join(corners))
    for r in rows:
        print(f"{label}:   {r}")


def rows(path, box, period):
    x, y, w, h = (int(v) for v in box.split(","))
    img = Image.open(path).convert("L").crop((x, y, x + w, y + h))
    period = int(period)
    sums, counts = [0.0] * period, [0] * period
    data = list(img.getdata())
    for r in range(img.height):
        line = data[r * img.width:(r + 1) * img.width]
        sums[(y + r) % period] += sum(line) / len(line)
        counts[(y + r) % period] += 1
    means = [s / max(c, 1) for s, c in zip(sums, counts)]
    print("row mean by (y mod %d): %s" % (period, ", ".join(f"{m:.1f}" for m in means)))


def zoom(ref, ours, out, box, scale="3"):
    x, y, w, h = (int(v) for v in box.split(","))
    k = int(scale)
    a = Image.open(ref).convert("RGB").crop((x, y, x + w, y + h)).resize((w * k, h * k), Image.NEAREST)
    b = Image.open(ours).convert("RGB").crop((x, y, x + w, y + h)).resize((w * k, h * k), Image.NEAREST)
    sheet = Image.new("RGB", (a.width * 2 + 12, a.height), (16, 16, 20))
    sheet.paste(a, (0, 0))
    sheet.paste(b, (a.width + 12, 0))
    sheet.save(out)


def crop(src, out, box, scale="2"):
    x, y, w, h = (int(v) for v in box.split(","))
    k = int(scale)
    Image.open(src).convert("RGB").crop((x, y, x + w, y + h)).resize((w * k, h * k), Image.NEAREST).save(out)


def main():
    cmd, args = (sys.argv[1], sys.argv[2:]) if len(sys.argv) > 1 else ("", [])
    if cmd == "dots" and len(args) == 2:
        dots(*args)
    elif cmd == "rows" and len(args) == 3:
        rows(*args)
    elif cmd == "zoom" and len(args) in (4, 5):
        zoom(*args)
    elif cmd == "crop" and len(args) in (3, 4):
        crop(*args)
    else:
        print(__doc__.strip(), file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
