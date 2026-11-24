#!/usr/bin/env python3
"""Wallpaper scenes as SVG. Standard library only, deterministic (fixed seeds).

usage: scene.py <neon-bars|wire-city|data-wall> [--size WxH] [--t T] [--part all|base|calm] > scene.svg

neon-bars  the title artwork (art/title/scene.py) without the wordmark, under a calm centre
wire-city  an invented isometric city block in red wireframe solids, cyan roads, dark navy
data-wall  a dark navy field of dot-matrix columns on a thin grid, a few cyan highlights

Every scene keeps the central 60% of the screen low-contrast (the `calm` veil, or
sparser and dimmer detail toward the middle) so windows on top read well; the busy
detail sits toward the edges. `--t` is the neon-bars intro time (see art/title/scene.py);
`--part base` leaves the veil out and `--part calm` draws only the veil and `--part bars` only the neon-bars
bars, unblurred, as masks for render-video.
Colours come from design/tokens.json.
"""
import argparse, importlib.util, json, math, os, random, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SCENES = ['neon-bars', 'wire-city', 'data-wall']


def tokens():
    tok = json.load(open(os.path.join(ROOT, 'design', 'tokens.json')))['color']
    return {n: (v['value'] if isinstance(v, dict) else v) for n, v in tok.items()}


def svg(w, h, defs, body):
    return '\n'.join(['<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" '
                      'width="%d" height="%d" viewBox="0 0 %d %d">' % (w, h, w, h), '<defs>%s</defs>' % defs] + body + ['</svg>'])


def calm(w, h, c, strength):
    """A soft veil of the background colour over the middle 60% of the screen."""
    defs = ('<radialGradient id="gCalm" cx="0.5" cy="0.5" r="0.5" gradientTransform="translate(0.5 0.5) scale(1.25 1.1) translate(-0.5 -0.5)">'
            '<stop offset="0" stop-color="{bg}" stop-opacity="{a:.2f}"/><stop offset="0.5" stop-color="{bg}" stop-opacity="{b:.2f}"/>'
            '<stop offset="0.85" stop-color="{bg}" stop-opacity="0"/></radialGradient>').format(bg=c['bgDeep'], a=strength, b=strength * 0.85)
    return defs, '<rect width="%d" height="%d" fill="url(#gCalm)"/>' % (w, h)


# ---- 1 neon bars ------------------------------------------------------------
def neon_bars(w, h, t, part):
    spec = importlib.util.spec_from_file_location('title_scene', os.path.join(ROOT, 'art', 'title', 'scene.py'))
    title = importlib.util.module_from_spec(spec); spec.loader.exec_module(title)
    c = tokens()
    plain = ['ground', 'panel', 'bars', 'matrix', 'plus', 'grime']
    layers = {'calm': [], 'bars': ['bars']}.get(part, plain)
    doc = title.Scene(w, h, t).render(layers, part not in ('calm', 'bars'))
    if part in ('base', 'bars'):
        return doc
    d, r = calm(w, h, c, 0.8)
    head, tail = doc.rsplit('</svg>', 1)
    return head + '<defs>%s</defs>%s</svg>' % (d, r) + tail


# ---- 2 wire city --------------------------------------------------------------
def wire_city(w, h, part):
    c, rnd = tokens(), random.Random(2077_2)
    k = h / 2160.0
    cell = 74 * k                                   # one grid cell, screen px along an isometric axis
    ox, oy = w * 0.5, h * 0.5
    def iso(gx, gy, z=0.0):                         # grid -> screen, 2:1 isometric, z in cells
        return ox + (gx - gy) * cell * 0.866, oy + (gx + gy) * cell * 0.5 - z * cell
    def poly(pts):
        return 'M' + 'L'.join('%.1f %.1f' % p for p in pts) + 'z'
    def centre_weight(x, y):                        # 0 in the middle of the screen, 1 at the edges
        dx, dy = (x - w / 2) / (w * 0.42), (y - h / 2) / (h * 0.4)
        return min(1.0, max(0.0, (math.hypot(dx, dy) - 0.45) / 0.65))
    # a canal runs through the middle, diagonally; blocks keep off it
    def canal(gx, gy):
        return abs((gx - gy) * 0.6 + (gx + gy) * 0.12) < 2.2
    N, roads = 28, set(range(-28, 29, 4))
    boxes = []
    def add(a0, a1, b0, b1, z, e):
        boxes.append((a0 + a1 + b0 + b1, a0, a1, b0, b1, z, e))
    for lx in range(-N, N, 4):
        for ly in range(-N, N, 4):
            x, y = iso(lx + 2, ly + 2)
            if not (-cell * 6 < x < w + cell * 6 and -cell * 6 < y < h + cell * 8):
                continue
            e = centre_weight(x, y)
            cells = [(gx, gy) for gx in range(lx + 1, lx + 4) for gy in range(ly + 1, ly + 4) if not canal(gx + 0.5, gy + 0.5)]
            if not cells or rnd.random() > 0.3 + 0.7 * e:
                continue
            tall = lambda: (0.2 + rnd.random() ** 2.4 * 5.0) * (0.2 + 0.95 * e)
            pat = rnd.random()
            if pat < 0.25 and len(cells) == 9:              # one podium, maybe a tower on it
                z = 0.3 + 0.5 * rnd.random() * e
                add(lx + 1.1, lx + 3.9, ly + 1.1, ly + 3.9, z, e)
                if rnd.random() < 0.6:
                    gx, gy = lx + 1 + rnd.randint(0, 1), ly + 1 + rnd.randint(0, 1)
                    add(gx + 0.25, gx + 1.75, gy + 0.25, gy + 1.75, z + tall(), e)
            elif pat < 0.55 and len(cells) == 9:            # two slabs
                cut = lx + 1 + rnd.randint(1, 2)
                add(lx + 1.1, cut - 0.1, ly + 1.1, ly + 3.9, tall(), e)
                add(cut + 0.1, lx + 3.9, ly + 1.1, ly + 3.9, tall(), e)
            else:                                           # separate buildings
                for gx, gy in cells:
                    if rnd.random() < 0.75:
                        ins = rnd.uniform(0.08, 0.2)
                        add(gx + ins, gx + 1 - ins, gy + ins, gy + 1 - ins, tall(), e)
    boxes.sort()
    body = ['<rect width="%d" height="%d" fill="%s"/>' % (w, h, c['fieldAlt']),
            '<rect width="%d" height="%d" fill="url(#gNavy)"/>' % (w, h)]
    # roads: thin cyan double lines along the free grid lines, brighter toward the edges
    rd = {0: '', 1: '', 2: ''}
    for i in sorted(roads):
        for a in range(-N, N):
            for axis in (0, 1):
                g0 = (i, a) if axis == 0 else (a, i)
                g1 = (i, a + 1) if axis == 0 else (a + 1, i)
                x0, y0 = iso(*g0); x1, y1 = iso(*g1)
                if not (-cell < x0 < w + cell and -cell < y0 < h + cell):
                    continue
                band = min(2, int(centre_weight((x0 + x1) / 2, (y0 + y1) / 2) * 3))
                for off in (-0.08, 0.08):
                    p0 = iso(g0[0] + (off if axis == 1 else 0), g0[1] + (off if axis == 0 else 0))
                    p1 = iso(g1[0] + (off if axis == 1 else 0), g1[1] + (off if axis == 0 else 0))
                    rd[band] += 'M%.1f %.1fL%.1f %.1f' % (p0 + p1)
    for band, col, op, sw in ((0, 'cyanDim', 0.35, 2.0), (1, 'cyanDim', 0.75, 2.6), (2, 'cyanSoft', 0.9, 3.2)):
        if rd[band]:
            body.append('<path d="%s" stroke="%s" stroke-width="%.1f" opacity="%.2f" fill="none" filter="url(#glowC)"/>' % (rd[band], c[col], sw * k, op))
    # canal: navy water between two banks
    banks = []
    for s in (-1, 1):
        pts = []
        for a in range(-40, 41):
            gx, gy = a * 0.5, a * 0.5                   # walk along the canal axis and offset to the bank
            # solve (gx-gy)*0.6+(gx+gy)*0.12 = s*2.2 along the normal (1,-1)
            off = (s * 2.2 - (gx + gy) * 0.12) / 1.2
            pts.append(iso(gx + off, gy - off))
        banks.append(pts)
    body.append('<path d="M%s" fill="%s" opacity="0.9"/>' % ('L'.join('%.1f %.1f' % p for p in banks[0] + banks[1][::-1]), c['bgViolet']))
    for pts in banks:
        body.append('<path d="M%s" stroke="%s" stroke-width="%.1f" fill="none" opacity="0.5"/>' % ('L'.join('%.1f %.1f' % p for p in pts), c['cyanDim'], 2 * k))
    # blocks: translucent red faces, red edges, a lit roof
    for _, a0, a1, b0, b1, z, e in boxes:
        top = [iso(a0, b0, z), iso(a1, b0, z), iso(a1, b1, z), iso(a0, b1, z)]
        left = [iso(a0, b1, 0), iso(a1, b1, 0), iso(a1, b1, z), iso(a0, b1, z)]
        right = [iso(a1, b0, 0), iso(a1, b1, 0), iso(a1, b1, z), iso(a1, b0, z)]
        op = 0.25 + 0.75 * e
        body.append('<g opacity="%.2f">' % op)
        body.append('<path d="%s" fill="%s" fill-opacity="0.78"/>' % (poly(left), c['redDark']))
        body.append('<path d="%s" fill="%s" fill-opacity="0.82"/>' % (poly(right), c['redRow']))
        body.append('<path d="%s" fill="%s" fill-opacity="0.9"/>' % (poly(top), c['redMid']))
        # floor lines on the tall faces
        fl = ''
        f = 0.35
        while f < z:
            p, q, r_ = iso(a0, b1, f), iso(a1, b1, f), iso(a1, b0, f)
            fl += 'M%.1f %.1fL%.1f %.1fL%.1f %.1f' % (p + q + r_); f += 0.35
        if fl:
            body.append('<path d="%s" stroke="%s" stroke-width="%.1f" fill="none" opacity="0.35"/>' % (fl, c['red'], 1 * k))
        edges = poly(top) + 'M%.1f %.1fL%.1f %.1fM%.1f %.1fL%.1f %.1fM%.1f %.1fL%.1f %.1f' % (
            iso(a0, b1, 0) + iso(a0, b1, z) + iso(a1, b1, 0) + iso(a1, b1, z) + iso(a1, b0, 0) + iso(a1, b0, z))
        body.append('<path d="%s" stroke="%s" stroke-width="%.1f" fill="none" stroke-linejoin="miter"/>' % (edges, c['red'], 1.4 * k))
        body.append('</g>')
    # a few cyan route marks on the roads near the edges
    for _ in range(7):
        i = rnd.choice(sorted(roads)); a = rnd.randint(-N, N - 6); ln = rnd.randint(3, 6)
        p = [iso(i, a + j) for j in range(ln + 1)]
        x, y = p[0]
        if centre_weight(x, y) < 0.6:
            continue
        body.append('<path d="M%s" stroke="%s" stroke-width="%.1f" fill="none" filter="url(#glowC)"/>' % ('L'.join('%.1f %.1f' % q for q in p), c['cyan'], 3 * k))
    defs = ('<radialGradient id="gNavy" cx="0.5" cy="0.5" r="0.75"><stop offset="0" stop-color="{navy}" stop-opacity="1"/>'
            '<stop offset="1" stop-color="{deep}" stop-opacity="0.6"/></radialGradient>'
            '<linearGradient id="gTop" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}" stop-opacity="0.75"/>'
            '<stop offset="0.5" stop-color="{top}" stop-opacity="0"/></linearGradient>'
            '<filter id="glowC" x="-5%" y="-5%" width="110%" height="110%"><feGaussianBlur stdDeviation="{g:.1f}" result="a"/>'
            '<feMerge><feMergeNode in="a"/><feMergeNode in="SourceGraphic"/></feMerge></filter>'
            '<radialGradient id="gVig" cx="0.5" cy="0.5" r="0.75"><stop offset="0.6" stop-color="{deep}" stop-opacity="0"/>'
            '<stop offset="1" stop-color="{deep}" stop-opacity="0.85"/></radialGradient>').format(
        navy=c['bgViolet'], deep=c['bgDeep'], top=c['bgRedTop'], g=3 * k)
    body.append('<rect width="%d" height="%d" fill="url(#gVig)"/>' % (w, h))
    if part != 'base':
        d, r = calm(w, h, c, 0.45); defs += d; body.append(r)
    return svg(w, h, defs, body)


# ---- 3 data wall -----------------------------------------------------------------
def data_wall(w, h, part):
    c, rnd = tokens(), random.Random(2077_3)
    k = h / 2160.0
    pitch, dot = 9 * k, 5.2 * k                      # dot-matrix pitch and dot size
    colw = 7 * pitch + 22 * k                        # a column: 7 dots wide plus a gutter
    grid = 120 * k
    body = ['<rect width="%d" height="%d" fill="%s"/>' % (w, h, c['bg']),
            '<rect width="%d" height="%d" fill="url(#gTop)"/>' % (w, h)]
    g = ''
    x = (w % grid) / 2
    while x < w:
        g += 'M%.1f 0V%d' % (x, h); x += grid
    y = (h % grid) / 2
    while y < h:
        g += 'M0 %.1fH%d' % (y, w); y += grid
    body.append('<path d="%s" stroke="%s" stroke-width="%.1f" fill="none" opacity="0.7"/>' % (g, c['cyanFaint'], max(1.0, 1.2 * k)))
    def weight(x, y):
        dx, dy = (x - w / 2) / (w * 0.3), (y - h / 2) / (h * 0.3)
        return min(1.0, max(0.0, (max(abs(dx), abs(dy)) - 0.75) / 0.5))
    dim, mid, hot, cy = '', '', '', ''
    ncol = int(w / colw) + 1
    x0 = (w - ncol * colw) / 2
    for ci in range(ncol):
        cx = x0 + ci * colw
        nrun = rnd.randint(1, 3)
        for _ in range(nrun):
            start = rnd.uniform(-0.1, 0.8) * h
            length = rnd.uniform(0.15, 0.6) * h
            rows = int(length / pitch)
            for rr in range(rows):
                yy = start + rr * pitch
                if not (0 <= yy < h):
                    continue
                wgt = weight(cx, yy)
                fade = rr / max(1, rows)                    # a typed column: bright head, fading tail
                for dc in range(7):
                    if rnd.random() > 0.55:
                        continue
                    xx = cx + dc * pitch
                    q = 'M%.1f %.1fh%.1fv%.1fh-%.1fz' % (xx, yy, dot, dot, dot)
                    lvl = wgt * (0.35 + 0.65 * fade) + rnd.uniform(-0.1, 0.1)
                    if lvl > 0.62: hot += q
                    elif lvl > 0.3: mid += q
                    else: dim += q
            if rnd.random() < 0.09:                         # a few cyan highlights near a column head
                hy = start + rows * pitch
                if 0 < hy < h and weight(cx, hy) > 0.3:
                    for rr in range(rnd.randint(2, 5)):
                        for dc in range(7):
                            if rnd.random() < 0.6:
                                cy += 'M%.1f %.1fh%.1fv%.1fh-%.1fz' % (cx + dc * pitch, hy + rr * pitch, dot, dot, dot)
    body.append('<path d="%s" fill="%s" opacity="0.5"/>' % (dim, c['redFaint']))
    body.append('<path d="%s" fill="%s" opacity="0.8"/>' % (mid, c['redDim']))
    body.append('<path d="%s" fill="%s" opacity="0.9" filter="url(#glow)"/>' % (hot, c['red']))
    body.append('<path d="%s" fill="%s" filter="url(#glow)"/>' % (cy, c['cyan']))
    # thin cyan rules at a few grid lines near the edges, with small tick labels as bars
    ticks = ''
    for yy in (grid * 2 + (h % grid) / 2, h - grid * 2 - (h % grid) / 2):
        ticks += 'M%.1f %.1fH%.1fM%.1f %.1fH%.1f' % (grid * 0.5, yy, w * 0.18, w * 0.82, yy, w - grid * 0.5)
    body.append('<path d="%s" stroke="%s" stroke-width="%.1f" fill="none" opacity="0.55"/>' % (ticks, c['cyanDim'], 1.5 * k))
    defs = ('<linearGradient id="gTop" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}" stop-opacity="0.85"/>'
            '<stop offset="0.5" stop-color="{top}" stop-opacity="0"/></linearGradient>'
            '<filter id="glow" x="-2%" y="-2%" width="104%" height="104%"><feGaussianBlur stdDeviation="{g:.1f}" result="a"/>'
            '<feMerge><feMergeNode in="a"/><feMergeNode in="SourceGraphic"/></feMerge></filter>').format(top=c['bgRedTop'], g=4 * k)
    if part != 'base':
        d, r = calm(w, h, c, 0.35); defs += d; body.append(r)
    return svg(w, h, defs, body)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('scene', choices=SCENES)
    ap.add_argument('--size', default='3840x2160')
    ap.add_argument('--t', type=float, default=1.0)
    ap.add_argument('--part', choices=['all', 'base', 'calm', 'bars'], default='all')
    a = ap.parse_args()
    w, h = (int(x) for x in a.size.lower().split('x'))
    if a.scene == 'neon-bars':
        out = neon_bars(w, h, a.t, a.part)
    elif a.scene == 'wire-city':
        out = wire_city(w, h, a.part)
    else:
        out = data_wall(w, h, a.part)
    sys.stdout.write(out)


if __name__ == '__main__':
    main()
