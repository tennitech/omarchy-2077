#!/usr/bin/env python3
"""Wallpaper scenes as SVG. Standard library only, deterministic (fixed seeds).

usage: scene.py <neon-bars|wire-city|data-wall> [--size WxH] [--t T] [--part PART] > scene.svg

neon-bars  the title artwork's plane (art/title/scene.py) without the wordmark, seen from closer,
           as light masks: motion.py turns them into the picture
wire-city  an invented city map: districts of dark glass blocks with lit red edges, wide cyan
           roads bending between them, open water in the middle
data-wall  a dark navy field of dot-matrix columns on a thin grid, a few cyan highlights

Every scene keeps the central 60% of the screen low-contrast (the `calm` veil, or
sparser and dimmer detail toward the middle) so windows on top read well; the busy
detail sits toward the edges. `--t` is the neon-bars intro time (see art/title/scene.py).
`--part`: neon-bars takes emit, detail, grime or calm (its masks, see neon_bars);
the other two take base (no veil) or all. The mask pictures use pure channel colours.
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
def _title():
    spec = importlib.util.spec_from_file_location('title_scene', os.path.join(ROOT, 'art', 'title', 'scene.py'))
    mod = importlib.util.module_from_spec(spec); spec.loader.exec_module(mod)
    return mod


def neon_bars(w, h, t, part):
    """The title artwork's plane (art/title/scene.py) without lettering, as light masks for motion.py.

    part  emit    red: the red bars and the block; green: the cyan bars, the rule under the band and
                  the cross grid; blue: the band's brightness (scanlines, streaks, hotter to the right)
          detail  red: the dot-matrix columns; green: the lined desk the light falls on
          grime   scratches, chips and dust on the glass (white on black)
          calm    the centre veil alone
    The pictures are black where nothing is; motion.py turns them into light (cores, bloom, spill,
    depth of field). The camera sits closer than the title's: ZOOM about PIVOT.
    """
    title = _title()
    c = tokens()
    if part == 'calm':
        d, r = calm(w, h, c, 1.0)
        return svg(w, h, d, [r])
    ZOOM, PIVOT = 1.16, (0.5 * w, 0.47 * h)

    class Plane(title.Scene):
        def P(self, u, v):
            x, y = title.Scene.P(self, u, v)
            return PIVOT[0] + (x - PIVOT[0]) * ZOOM, PIVOT[1] + (y - PIVOT[1]) * ZOOM

    sc = Plane(w, h, t)
    ease = title.ease
    black = '<rect width="%d" height="%d" fill="#000"/>' % (w, h)
    chan = lambda body: '<g style="mix-blend-mode:screen;isolation:isolate">%s</g>' % ''.join(body)
    if part == 'grime':
        body = [black]
        for seed, op in ((2077, 1.0), (4154, 0.8)):          # the title's glass, laid twice: heavy wear
            sc.rnd = random.Random(seed)
            marks = [m for m in sc.grime() if not m.startswith('<circle')]
            body.append('<g opacity="%.2f">%s</g>' % (op, ''.join(marks).replace(c['paper'], '#fff')))
        return svg(w, h, '', body)
    top, bot = sc.TOP, sc.BOT
    u1 = -70 + 220 * ease(t / 0.45)                           # the band wipes in from the left
    if part == 'detail':
        sc.rnd = random.Random(2077)
        dots = ''.join(m.replace(c['red'], '#f00') for m in sc.matrix())
        desk = sc.path(sc.quad(-70, bot, 150, 80), '#0f0', 0.55) + sc.path(sc.lines(-70, 150, bot + 0.3, 80, 0.45, 0.22), '#000', 0.75)
        over = sc.path(sc.lines(-70, 150, -40, top - 0.3, 0.45, 0.2), '#0f0', 0.3)
        return svg(w, h, '', [black, chan([over, desk]), chan(['<g opacity="1">%s</g>' % dots.replace('opacity="0.', 'data-o="0.')])])
    # emit
    red, cyan, i = '', '', 0
    for v, hh, col, segs in sc.BARS:
        for u0, ub in segs:
            e = ease((t - 0.05 - 0.02 * (i % 9)) / 0.5); i += 1
            if e <= 0:
                continue
            off = (1 - e) * (140 if i % 2 else -140)          # alternate bars arrive from either side
            if u0 <= -15: u0 -= 40                            # the long bars run off the left edge
            if ub >= 110: ub += 40
            q = sc.quad(u0 + off, v, ub + off, v + hh * 1.15)
            if col == 'red': red += q
            else: cyan += q
    e = ease((t - 0.2) / 0.3)
    block = ''
    if e > 0:                                                 # the one solid block, top left of centre
        pts = [(13.6, -11.6), (16.6, -18.6), (21.4, -18.9), (23.6, -13.4), (22.2, -10.4), (14.2, -10.3)]
        block = '<path d="M%sz" fill="#f00" opacity="%.2f"/>' % ('L'.join('%.1f %.1f' % sc.P(*p) for p in pts), e)
    R = [sc.path(red, '#f00') if red else '', block]
    G = [sc.path(cyan, '#0f0') if cyan else '']
    B = []
    if u1 > -70:
        G.append(sc.path(sc.quad(-70, bot - 0.1, u1, bot + 0.12), '#0f0', 0.9))          # the rule under the band
        full = sc.quad(-70, top, u1, bot)
        r = random.Random(2077_1)
        x0, y0 = sc.P(-20, 8); x1, y1 = sc.P(95, 8)
        bx0, by0 = sc.P(20, top); bx1, by1 = sc.P(20, bot)
        defs = ('<linearGradient id="gAlong" gradientUnits="userSpaceOnUse" x1="%.0f" y1="%.0f" x2="%.0f" y2="%.0f">'
                '<stop offset="0" stop-color="#000" stop-opacity="0.5"/><stop offset="0.45" stop-color="#000" stop-opacity="0.3"/>'
                '<stop offset="0.8" stop-color="#000" stop-opacity="0.08"/><stop offset="1" stop-color="#000" stop-opacity="0"/></linearGradient>'
                '<linearGradient id="gAcross" gradientUnits="userSpaceOnUse" x1="%.0f" y1="%.0f" x2="%.0f" y2="%.0f">'
                '<stop offset="0" stop-color="#000" stop-opacity="0.25"/><stop offset="0.07" stop-color="#000" stop-opacity="0"/>'
                '<stop offset="0.5" stop-color="#000" stop-opacity="0.1"/><stop offset="0.72" stop-color="#000" stop-opacity="0.5"/>'
                '<stop offset="1" stop-color="#000" stop-opacity="0.8"/></linearGradient>' % (x0, y0, x1, y1, bx0, by0, bx1, by1))
        B += [sc.path(full, '#00f'), sc.path(full, 'url(#gAlong)'), sc.path(full, 'url(#gAcross)')]
        for _ in range(70):                                   # streaks along the band: brushed light, dark gaps
            v = r.uniform(top, bot - 0.4); hh = r.choice([0.15, 0.25, 0.4, 0.6, 0.9, 1.4])
            ua = r.uniform(-70, 80); ub = min(u1, ua + r.uniform(30, 150))
            if ub <= ua: continue
            dark = r.random() < 0.6
            B.append(sc.path(sc.quad(ua, v, ub, min(bot, v + hh)), '#000' if dark else '#00f', r.uniform(0.15, 0.5) if dark else r.uniform(0.3, 0.8)))
        for v in (-1.1, 3.4, 9.2, 13.1, 16.4):               # the gaps between the bars of light
            B.append(sc.path(sc.quad(-70, v, u1, v + r.choice([0.18, 0.28, 0.4])), '#000', r.uniform(0.45, 0.7)))
        B.append(sc.path(sc.lines(-70, u1, top, bot, 0.45, 0.17), '#000', 0.42))          # scanlines
    else:
        defs = ''
    pl = ''
    ep = ease((t - 0.25) / 0.4)
    if ep > 0:
        sc.rnd = random.Random(1)
        pl = '<g opacity="%.2f">%s</g>' % (ep, ''.join(sc.plus()).replace(c['cyanSoft'], '#0f0').replace(c['cyanDim'], '#0f0')
                                              .replace('opacity="0.50"', 'opacity="0.75"').replace('opacity="0.60"', 'opacity="0.8"'))
    return svg(w, h, defs, [black, chan(R), chan(G + [pl]), chan(B)])


# ---- 2 wire city --------------------------------------------------------------
def wire_city(w, h, part):
    """Districts of dark glass blocks with lit red edges, wide cyan roads between them, open water in the middle."""
    c, rnd = tokens(), random.Random(2077_2)
    k = h / 2160.0
    TILT = 0.82                                     # ground y is foreshortened; height goes straight up the screen
    def centre_weight(x, y):                        # 0 in the middle of the screen, 1 at the edges
        dx, dy = (x - w / 2) / (w * 0.42), (y - h / 2) / (h * 0.4)
        return min(1.0, max(0.0, (math.hypot(dx, dy) - 0.5) / 0.6))
    def pts(p):
        return 'L'.join('%.1f %.1f' % q for q in p)
    # districts: centre (fraction of the screen), radii, street-grid angle, density, typical height
    districts = [(0.12, 0.36, 0.19, 0.34, 0.10, 0.97, 1.0), (0.81, 0.52, 0.19, 0.40, 0.52, 1.0, 1.25),
                 (0.42, 0.10, 0.20, 0.13, -0.06, 0.8, 0.7), (0.30, 0.93, 0.22, 0.12, 0.03, 0.75, 0.8),
                 (0.97, 0.12, 0.10, 0.16, 0.22, 0.6, 0.6), (0.62, 0.97, 0.12, 0.08, -0.3, 0.6, 0.6),
                 (0.02, 0.86, 0.09, 0.14, -0.2, 0.7, 0.9)]
    boxes = []
    for fx, fy, rx, ry, ang, dens, tall in districts:
        cx, cy, ca, sa = fx * w, fy * h, math.cos(ang), math.sin(ang)
        lot = 118 * k
        n = int(max(rx * w, ry * h) / lot) + 2
        for i in range(-n, n + 1):
            for j in range(-n, n + 1):
                if i % 4 == 0 or j % 5 == 0:                # streets inside the district
                    continue
                gx, gy = i * lot, j * lot
                x, y = cx + gx * ca - gy * sa, cy + (gx * sa + gy * ca) * TILT
                d = math.hypot((x - cx) / (rx * w), (y - cy) / (ry * h)) + rnd.uniform(-0.18, 0.18)
                e = centre_weight(x, y)
                if d > 1.18 or e <= 0.02 or rnd.random() > dens * (0.75 + 0.25 * e):
                    continue
                if not (-lot * 2 < x < w + lot * 2 and -lot * 2 < y < h + lot * 4):
                    continue
                span = rnd.choice([1, 1, 1, 2]) if (i + 1) % 4 and (j + 1) % 5 else 1
                hw, hd = lot * rnd.uniform(0.40, 0.49) * span, lot * rnd.uniform(0.40, 0.49)
                z = lot * (0.25 + rnd.random() ** 2.2 * 2.6) * tall * (1.15 - 0.6 * d) * (0.4 + 0.6 * e)
                base = [(x + (sx * hw) * ca - (sy * hd) * sa, y + ((sx * hw) * sa + (sy * hd) * ca) * TILT)
                        for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
                boxes.append((y, base, z, e))
                if z > lot * 1.2 and rnd.random() < 0.5:    # a set-back upper storey
                    boxes.append((y + 0.1, [(x + (q[0] - x) * 0.6, q[1] + (y - q[1]) * 0.4 - z) for q in base], z * rnd.uniform(0.25, 0.6), e))
    boxes.sort(key=lambda b: b[0])
    body = ['<rect width="%d" height="%d" fill="%s"/>' % (w, h, c['bgDeep']),
            '<rect width="%d" height="%d" fill="url(#gNavy)"/>' % (w, h)]
    # roads: a few wide ribbons that bend between the districts and run off the edges
    def ribbon(way, width, lum):
        q = [(x * w, y * h) for x, y in way]
        d = 'M%.1f %.1f' % q[0]                              # rounded bends: curves through the midpoints
        for a, b in zip(q[1:-1], q[2:]):
            d += 'Q%.1f %.1f %.1f %.1f' % (a[0], a[1], (a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        d += 'L%.1f %.1f' % q[-1]
        sm = ' stroke-linejoin="round" stroke-linecap="round" fill="none"'
        return ('<path d="%s" stroke="%s" stroke-width="%.1f" stroke-opacity="%.2f"%s filter="url(#glowC)"/>'
                '<path d="%s" stroke="%s" stroke-width="%.1f"%s/><path d="%s" stroke="%s" stroke-width="%.1f"%s/>'
                % (d, c['cyan'], width * 0.8 * k, 0.5 * lum, sm, d, c['cyan'], width * 0.4 * k, sm, d, c['cyanHot'], width * 0.12 * k, sm))
    ways = [([(-0.02, 0.62), (0.08, 0.64), (0.19, 0.70), (0.27, 0.80), (0.33, 0.84), (0.47, 0.86), (0.56, 0.90), (0.60, 1.03)], 46, 0.9),
            ([(0.27, -0.03), (0.28, 0.12), (0.26, 0.24), (0.29, 0.36), (0.27, 0.52), (0.22, 0.66), (0.19, 0.70)], 40, 0.85),
            ([(0.28, 0.20), (0.40, 0.23), (0.52, 0.22), (0.60, 0.26), (0.66, 0.36), (0.66, 0.50), (0.63, 0.66), (0.66, 0.80), (0.72, 0.90), (0.74, 1.03)], 52, 0.95),
            ([(0.60, 0.26), (0.68, 0.18), (0.80, 0.14), (0.90, 0.20), (1.03, 0.24)], 34, 0.7),
            ([(0.95, -0.03), (0.93, 0.14), (0.96, 0.34), (0.94, 0.56), (0.97, 0.78), (0.95, 1.03)], 30, 0.8),
            ([(-0.02, 0.10), (0.10, 0.08), (0.20, 0.12), (0.28, 0.12)], 26, 0.55),
            ([(0.47, 0.86), (0.50, 0.80), (0.58, 0.78), (0.63, 0.66)], 22, 0.7),
            ([(0.04, 1.03), (0.07, 0.86), (0.08, 0.64)], 24, 0.7),
            ([(0.66, 0.50), (0.74, 0.47), (0.82, 0.50), (0.94, 0.56)], 20, 0.6),
            ([(0.52, 0.22), (0.54, 0.10), (0.52, -0.03)], 24, 0.5)]
    def off_road(base):                                      # blocks keep clear of the roads
        x, y = sum(q[0] for q in base) / 4, sum(q[1] for q in base) / 4
        for way, width, _ in ways:
            for (ax, ay), (bx, by) in zip(way, way[1:]):
                ax, ay, bx, by = ax * w, ay * h, bx * w, by * h
                t = max(0.0, min(1.0, ((x - ax) * (bx - ax) + (y - ay) * (by - ay)) / ((bx - ax) ** 2 + (by - ay) ** 2)))
                if math.hypot(x - ax - t * (bx - ax), y - ay - t * (by - ay)) < (width * 0.5 + 62) * k:
                    return False
        return True
    boxes = [b for b in boxes if off_road(b[1])]
    for way, width, lum in sorted(ways, key=lambda r: r[1]):
        body.append(ribbon(way, width, lum))
    # blocks: dark glass, lit edges, a brighter roofline
    glow, edge, faces = '', [], []
    for _, base, z, e in boxes:
        top = [(x, y - z) for x, y in base]
        g = ['<g opacity="%.2f">' % (0.3 + 0.7 * e)]
        for a in range(4):
            p, q = base[a], base[(a + 1) % 4]
            nx = q[1] - p[1]                                     # which way the wall faces, for its shade
            if (q[0] - p[0]) >= 0:                               # back walls: skip
                continue
            g.append('<path d="M%sz" fill="%s" fill-opacity="%.2f"/>' % (pts([p, q, top[(a + 1) % 4], top[a]]), c['redDark'] if nx > 0 else c['redRow'], 0.72 if nx > 0 else 0.6))
        g.append('<path d="M%sz" fill="%s" fill-opacity="0.5"/>' % (pts(top), c['redMid']))
        roof = 'M%sz' % pts(top)
        walls = ''.join('M%.1f %.1fL%.1f %.1f' % (base[a] + top[a]) for a in range(4) if base[a][1] >= min(b[1] for b in base) + 1)
        g.append('</g><g opacity="%.2f">' % (0.6 + 0.4 * e))  # the lit edges fade less than the glass toward the centre
        g.append('<path d="%s" stroke="%s" stroke-width="%.1f" fill="none"/>' % (walls, c['red'], 3.2 * k))
        g.append('<path d="%s" stroke="%s" stroke-width="%.1f" fill="none" stroke-linejoin="miter"/>' % (roof, c['red'], 5 * k))
        g.append('<path d="%s" stroke="%s" stroke-width="%.1f" fill="none" stroke-linejoin="miter"/>' % (roof, c['redHot'], 1.6 * k))
        g.append('</g>')
        faces.append(''.join(g))
        if e > 0.35:
            glow += roof
    body.append('<path d="%s" stroke="%s" stroke-width="%.1f" fill="none" opacity="0.9" filter="url(#glowR)"/>' % (glow, c['red'], 9 * k))
    body += faces
    defs = ('<radialGradient id="gNavy" cx="0.5" cy="0.55" r="0.8"><stop offset="0" stop-color="{navy}" stop-opacity="0.9"/>'
            '<stop offset="1" stop-color="{deep}" stop-opacity="0.3"/></radialGradient>'
            '<linearGradient id="gFar" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{deep}" stop-opacity="0.92"/>'
            '<stop offset="0.22" stop-color="{deep}" stop-opacity="0.55"/><stop offset="0.5" stop-color="{deep}" stop-opacity="0"/></linearGradient>'
            '<filter id="glowC" x="-5%" y="-5%" width="110%" height="110%"><feGaussianBlur stdDeviation="{g:.1f}" result="a"/>'
            '<feMerge><feMergeNode in="a"/><feMergeNode in="SourceGraphic"/></feMerge></filter>'
            '<filter id="glowR" x="-5%" y="-5%" width="110%" height="110%"><feGaussianBlur stdDeviation="{r:.1f}"/></filter>'
            '<radialGradient id="gVig" cx="0.5" cy="0.5" r="0.75"><stop offset="0.6" stop-color="{deep}" stop-opacity="0"/>'
            '<stop offset="1" stop-color="{deep}" stop-opacity="0.45"/></radialGradient>').format(
        navy=c['bgViolet'], deep=c['bgDeep'], g=5 * k, r=9 * k)
    body.append('<rect width="%d" height="%d" fill="url(#gFar)"/>' % (w, h))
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
    defs = ('<linearGradient id="gTop" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}" stop-opacity="0.6"/><stop offset="0.18" stop-color="{top}" stop-opacity="0.32"/>'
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
    ap.add_argument('--part', choices=['all', 'base', 'calm', 'emit', 'detail', 'grime'], default='all')
    a = ap.parse_args()
    w, h = (int(x) for x in a.size.lower().split('x'))
    if a.scene == 'neon-bars':
        out = neon_bars(w, h, a.t, a.part if a.part in ('calm', 'detail', 'grime') else 'emit')
    elif a.scene == 'wire-city':
        out = wire_city(w, h, a.part)
    else:
        out = data_wall(w, h, a.part)
    sys.stdout.write(out)


if __name__ == '__main__':
    main()
