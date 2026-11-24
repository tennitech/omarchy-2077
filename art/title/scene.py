#!/usr/bin/env python3
"""Title artwork as a layered SVG scene. Standard library only.

usage: scene.py [--size WxH] [--t T] [--layers a,b,...] [--no-grade] > scene.svg

Everything sits on one tilted plane. Plane coordinates (u, v) are the cells of
art/wordmark-pixel.svg: the wordmark occupies u 0..81, v 0..19, and every bar,
dot column and plus mark is placed in the same units, then projected to the
screen by one homography (CORNERS below, fitted to the lettering of the 1672x941
reference) plus the measured SKEW of the rules.

Layers, back to front: ground, panel, bars, matrix, plus, wordmark, grime.
`--layers` picks a subset (transparent where nothing is drawn), which is how
title-plain.png and the intro-video layers are made. `--t` is the intro time,
0 (empty) to 1 (settled still, the default): bars slide in along the plane,
dot columns type down, the wordmark cuts in last.

Colours come from design/tokens.json; nothing is copied from the reference image.
"""
import argparse, json, math, os, random, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
REF_W, REF_H = 1672.0, 941.0
# Screen position (reference px) of the plane points (0,1) (81,1) (81,17) (0,17): a least-squares fit of the
# projected wordmark to the lettering in the reference (all seven letters, not four hand-picked corners).
PLANE = [(0, 1), (81, 1), (81, 17), (0, 17)]
CORNERS = [(292.0, 220.4), (1562.4, 418.0), (1542.5, 672.1), (240.9, 434.2)]
# The reference's rules are not parallel to its lettering: a rule at height v drifts by SKEW(v) cells per cell
# of u. Measured on the bars and the two panel edges; zero across the lettering itself.
SKEW = [(-10.5, -0.037), (-7.4, -0.029), (-4.3, -0.024), (0, 0), (19, 0), (20.1, 0.0055), (29.5, 0.023)]
# The reference sets each letter slightly off the official mark's spacing (its O is wider and sits higher). Per
# letter: first and last column, shift and scale in u about the letter's centre, shift and scale in v about row 9.5;
# fitted to the reference one letter at a time. art/wordmark-pixel.svg itself keeps the official geometry.
LETTERS = [(0, 9, -0.244, 1.177, -0.354, 0.984), (11, 26, -0.013, 0.98, 0.227, 1.001), (27, 37, -0.175, 1.03, 0.255, 0.996),
           (38, 48, 0.097, 1.02, 0.382, 1.008), (50, 71, 0.027, 1.002, 0.127, 0.963), (72, 81, 0.028, 1.046, 0.017, 0.993)]
# The reference's lettering also differs from the official mark by a few cells at the corners of A, R, C, H and Y.
# The title scene draws those cells where the reference has them (column, row); the SVG keeps the official mark.
ADD = [(40, 1), (39, 2), (38, 10), (53, 3), (57, 11), (58, 12), (62, 1), (68, 1), (61, 2), (70, 9), (73, 1), (79, 1)]
DROP = [(35, 1), (36, 1), (47, 1), (47, 11), (47, 12), (58, 1), (59, 9)]
LAYERS = ['ground', 'panel', 'bars', 'matrix', 'plus', 'wordmark', 'grime']
# Measured against the reference: shift in cells of each vertical edge of the wordmark, {cell x: (shift at each
# knee)}, linear between the knees (rows) and constant beyond them. The reference's stems lean a little off the plane.
KNEES = (5, 9, 13)
# and the same for the horizontal edges, one table per letter: {cell row: shift in rows}
ROWS = [{1: -0.06, 2: 0.21, 3: 0.24}, {0: 0.11, 1: -0.04, 2: 0.05, 3: 0.15},
        {1: -0.13, 2: 0.05, 3: 0.07, 8: -0.04, 10: 0.14},
        {1: 0.03, 2: 0.26, 3: 0.22, 8: -0.14, 9: 0.06, 10: 0.02, 11: 0.04, 13: -0.60},
        {1: 0.05, 2: 0.24, 3: 0.30, 4: -0.62, 5: 0.03, 6: -0.02, 7: -0.07, 8: 0.03, 10: 0.12, 11: -0.28, 12: 0.07, 15: -0.52, 17: 0.08},
        {3: 0.50, 8: 0.05, 10: 0.13, 11: 0.04, 12: 0.42, 15: -0.39, 16: -0.04}]
EDGES = {0: (0.27, 0.11, 0.11), 3: (-0.03, -0.07, -0.33), 6: (0.21, 0.15, 0.18), 9: (-0.03, -0.16, -0.21),
         11: (0.16, 0.07, 0.15), 14: (0.20, 0.15, 0.12), 17: (-0.02, -0.06, -0.04), 20: (-0.07, 0.10, 0.06),
         23: (-0.16, -0.17, -0.05), 26: (0.02, 0.03, 0.04), 27: (0.08, 0.15, 0.27), 28: (-0.07, -0.10, 0.02),
         31: (-0.07, -0.06, -0.12), 32: (0.23, 0.23, 0.22), 33: (-0.16, -0.16, -0.16), 34: (0.02, 0.07, 0.15),
         37: (-0.01, 0.07, 0.09), 38: (-0.11, -0.05, -0.09), 39: (-0.31, -0.34, -0.23), 42: (-0.25, -0.23, -0.43),
         44: (-0.34, -0.34, -0.35), 45: (0.00, -0.11, -0.22), 46: (-0.20, -0.16, -0.08), 47: (-0.42, -0.02, -0.28),
         48: (-0.02, -0.25, -0.60), 50: (0.05, -0.02, -0.04), 53: (0.06, 0.06, -0.04), 56: (0.21, 0.30, 0.40),
         57: (-0.01, 0.14, 0.40), 58: (-0.04, -0.31, -0.14), 59: (-0.12, -0.60, 0.23), 60: (0.11, -0.13, 0.42),
         61: (-0.26, -0.20, -0.21), 64: (-0.22, -0.17, -0.18), 67: (0.04, -0.04, 0.04), 70: (0.13, -0.03, 0.03),
         71: (-0.60, -0.21, -0.28), 72: (-0.13, -0.11, 0.30), 73: (0.39, 0.51, 0.52), 75: (-0.29, -0.18, 0.24),
         78: (-0.05, -0.25, 0.05), 81: (0.03, -0.04, -0.09)}


def skew(v):
    if v <= SKEW[0][0]: return SKEW[0][1]
    for (v0, s0), (v1, s1) in zip(SKEW, SKEW[1:]):
        if v <= v1:
            return s0 + (s1 - s0) * (v - v0) / (v1 - v0)
    return SKEW[-1][1]


def solve(A, b):
    n = len(A)
    M = [r[:] + [b[i]] for i, r in enumerate(A)]
    for i in range(n):
        p = max(range(i, n), key=lambda r: abs(M[r][i]))
        M[i], M[p] = M[p], M[i]
        for r in range(n):
            if r != i:
                f = M[r][i] / M[i][i]
                M[r] = [a - f * c for a, c in zip(M[r], M[i])]
    return [M[i][n] / M[i][i] for i in range(n)]


def homography(src, dst):
    A, b = [], []
    for (u, v), (x, y) in zip(src, dst):
        A.append([u, v, 1, 0, 0, 0, -u * x, -v * x]); b.append(x)
        A.append([0, 0, 0, u, v, 1, -u * y, -v * y]); b.append(y)
    h = solve(A, b)
    return lambda u, v: ((h[0] * u + h[1] * v + h[2]) / (h[6] * u + h[7] * v + 1),
                         (h[3] * u + h[4] * v + h[5]) / (h[6] * u + h[7] * v + 1))


def ease(x):
    x = min(1.0, max(0.0, x))
    return 1 - (1 - x) ** 3


class Scene:
    def __init__(self, w, h, t):
        self.w, self.h, self.t = w, h, t
        self.sx, self.sy = w / REF_W, h / REF_H
        self.k = h / 2160.0                      # px scale relative to 4K
        self.proj = homography(PLANE, CORNERS)
        tok = json.load(open(os.path.join(ROOT, 'design', 'tokens.json')))['color']
        self.c = {n: (v['value'] if isinstance(v, dict) else v) for n, v in tok.items()}
        self.rnd = random.Random(2077)

    def P(self, u, v):
        x, y = self.proj(u, v + u * skew(v))
        return x * self.sx, y * self.sy

    def quad(self, u0, v0, u1, v1):
        pts = [self.P(u0, v0), self.P(u1, v0), self.P(u1, v1), self.P(u0, v1)]
        return 'M' + 'L'.join('%.1f %.1f' % p for p in pts) + 'z'

    def path(self, d, fill, opacity=1, extra=''):
        o = '' if opacity >= 1 else ' opacity="%.2f"' % opacity
        return '<path d="%s" fill="%s"%s%s/>' % (d, fill, o, extra)

    # ---- layers -----------------------------------------------------------
    TOP, BOT = -4.25, 20.1                           # panel edges, in cells (measured)

    def lines(self, u0, u1, v0, v1, pitch, th):
        d, v = '', v0
        while v < v1:
            d += self.quad(u0, v, u1, min(v1, v + th)); v += pitch
        return d

    def ground(self):
        c = self.c
        return ['<rect width="%d" height="%d" fill="%s"/>' % (self.w, self.h, c['bgDeep']),
                '<rect width="%d" height="%d" fill="url(#gGround)"/>' % (self.w, self.h),
                self.path(self.quad(-60, self.BOT, 130, 70), c['cyanFaint'], 0.85),      # the desk below the panel
                self.path(self.lines(-60, 130, self.BOT + 0.3, 70, 0.45, 0.2), c['bgDeep'], 0.8)]

    def panel(self):
        c, r, o = self.c, self.rnd, []
        e = ease(self.t / 0.45)
        if e <= 0:
            return o
        top, bot = self.TOP, self.BOT
        u1 = -60 + 190 * e                           # band wipes in from the left
        full = self.quad(-60, top, u1, bot)
        o.append('<g>')
        o.append(self.path(full, c['cyanDim']))
        o.append(self.path(full, 'url(#gLift)'))                                # bright toward the top edge
        o.append(self.path(full, 'url(#gSink)'))                                # dark teal toward the bottom edge
        o.append(self.path(self.quad(-60, 11, min(u1, 30), bot), 'url(#gLeft)'))
        if u1 > 62:
            o.append(self.path(self.quad(62, top, u1, 12), 'url(#gRight)'))             # hottest at the near end # and darker again lower left
        for _ in range(46):                          # broad bands: the panel is brushed light, not flat
            v = r.uniform(top, bot - 0.5); hh = r.choice([0.3, 0.5, 0.8, 1.2, 1.8, 2.6])
            ua = r.uniform(-60, 70); ub = min(u1, ua + r.uniform(25, 120))
            if ub <= ua: continue
            col = r.choice([c['teal'], c['cyanSoft'], c['cyanFaint'], c['cyanFaint'], c['bgDeep']])
            o.append(self.path(self.quad(ua, v, ub, min(bot, v + hh)), col, r.uniform(0.10, 0.32)))
        o.append(self.path(self.lines(-60, u1, top, bot, 0.45, 0.16), c['bgDeep'], 0.24))   # scanlines
        o.append('</g>')
        o.append(self.path(self.quad(-60, bot - 0.08, u1, bot + 0.1), c['cyan'], 0.95, ' filter="url(#glowS)"'))
        o.append(self.path(self.quad(-60, top - 0.25, u1, top + 0.25), c['cyanSoft'], 0.5, ' filter="url(#blurS)"'))
        return o

    BARS = [  # v of the top edge, height, colour token, [(u0, u1), ...]; measured on the reference
        (-10.45, 0.9, 'red', [(-15, 12), (24.5, 31.1), (31.5, 40.6)]),
        (-7.35, 0.85, 'red', [(-16.1, 5.7), (8.2, 26.5), (27.1, 31.8), (34.7, 44.1), (44.6, 47.6), (48.2, 59.6),
                              (62.5, 72.9), (73.4, 76.7), (77.2, 110)]),
        (29.45, 0.85, 'red', [(-60, 34)]),
        (33.0, 1.0, 'cyanSoft', [(22.9, 46), (49.8, 66.3)]),
        (35.6, 1.3, 'cyanSoft', [(-60, 11.5)]),
        (38.4, 0.8, 'cyanSoft', [(-60, 4), (12, 30)]),
        (43.5, 0.5, 'cyanDim', [(-30, 2), (20, 52)]),
    ]

    def bars(self):
        c, o, i = self.c, [], 0
        for v, hh, col, segs in self.BARS:
            d = ''
            for u0, u1 in segs:
                e = ease((self.t - 0.05 - 0.02 * (i % 9)) / 0.5); i += 1
                if e <= 0: continue
                off = (1 - e) * (140 if i % 2 else -140)   # alternate bars arrive from either side
                d += self.quad(u0 + off, v, u1 + off, v + hh)
            if d:
                o.append(self.path(d, c[col], 1, ' filter="url(#blurL)"'))
                o.append(self.path(d, c[col], 1, ' filter="url(#glow)"'))
                if col == 'red':                         # hot core
                    o.append(self.path(d, c['redHot'], 0.9))
        e = ease((self.t - 0.2) / 0.3)
        if e > 0:                                        # the one solid block, top left of centre
            pts = [(13.6, -11.6), (16.6, -18.6), (21.4, -18.9), (23.6, -13.4), (22.2, -10.4), (14.2, -10.3)]
            d = 'M' + 'L'.join('%.1f %.1f' % self.P(*p) for p in pts) + 'z'
            o.append(self.path(d, c['red'], 0.7 * e, ' filter="url(#blurL)"'))
            o.append(self.path(d, c['red'], e, ' filter="url(#glow)"'))
        return o

    MATRIX = [  # u0, v0, columns, rows, opacity: long columns down the panel, clusters under the letters
        (-13.2, -4, 13, 80, 0.5), (-4.6, -4, 5, 80, 0.3), (-22, 2, 9, 60, 0.6), (9.6, -3.6, 3, 76, 0.28),
        (26.2, -4, 4, 78, 0.24), (48.2, -4, 5, 34, 0.3), (62.3, -4, 6, 30, 0.35), (75.6, -3.5, 6, 78, 0.3),
        (84.5, -4, 8, 80, 0.4), (1.5, 17.3, 12, 11, 0.7), (16, 18.2, 9, 9, 0.55), (28, 18.4, 12, 9, 0.7),
        (52, 17.6, 8, 10, 0.5), (70, 18.4, 10, 9, 0.6), (33, 21.5, 7, 21, 0.4), (58, 21.5, 8, 13, 0.35),
        (-6, 21.5, 11, 18, 0.35),
    ]

    def matrix(self):
        c, r, o = self.c, self.rnd, []
        pitch, dot = 0.31, 0.19
        typed = ease((self.t - 0.3) / 0.5)
        for u0, v0, cols, rows, op in self.MATRIX:
            d = ''
            for cc in range(cols):
                a, b = sorted((r.uniform(0, 0.35) ** 2, r.uniform(0.75, 1.0)))
                for rr in range(rows):
                    on = r.random() < 0.7
                    if a * rows <= rr < b * rows and on and rr < typed * rows:
                        u, v = u0 + cc * pitch, v0 + rr * pitch
                        d += self.quad(u, v, u + dot, v + dot)
            if d:
                o.append(self.path(d, c['red'], op))
        return o

    def plus(self):
        c, o = self.c, []
        e = ease((self.t - 0.25) / 0.4)
        if e <= 0:
            return o
        arm, th, d, dots = 0.42, 0.045, '', ''
        v = -26.0
        while v < -15.0:
            u = 46.0
            while u < 104:
                d += self.quad(u - arm, v - th, u + arm, v + th) + self.quad(u - th * 0.8, v - arm, u + th * 0.8, v + arm)
                dots += self.quad(u + 1.7, v + 1.3, u + 1.9, v + 1.5)
                u += 3.6
            v += 2.7
        for u in range(46, 104, 2):                    # dashed rule through the grid
            d += self.quad(u, -19.4, u + 1.2, -19.33)
        o.append(self.path(d, c['cyanSoft'], 0.5 * e))
        o.append(self.path(dots, c['cyanDim'], 0.6 * e))
        return o

    def rects(self):
        svg = open(os.path.join(ROOT, 'art', 'wordmark-pixel.svg')).read()
        d = re.search(r'id="wordmark"[^>]* d="([^"]+)"', svg).group(1)
        cells = set()
        for x, y, w, h in (tuple(int(n) for n in m) for m in re.findall(r'M(\d+) (\d+)h(\d+)v(\d+)h-\d+z', d)):
            cells |= {(i, j) for i in range(x, x + w) for j in range(y, y + h)}
        cells = (cells | set(ADD)) - set(DROP)
        out = []                                         # back to rectangles: one per run of cells in a column
        for x in sorted({c[0] for c in cells}):
            ys = sorted(j for i, j in cells if i == x)
            y0 = prev = ys[0]
            for j in ys[1:] + [None]:
                if j != prev + 1:
                    out.append((x, y0, 1, prev - y0 + 1))
                    y0 = j
                prev = j
        return out

    def set(self, x, y):
        """Wordmark cell coordinates to plane coordinates, letter by letter (LETTERS)."""
        for (a, b, du, su, dv, sv), rows in zip(LETTERS, ROWS):
            if a <= x <= b:
                cu, j = (a + b) / 2, int(y)
                r0, r1 = rows.get(j, 0), rows.get(j + 1, 0)
                return cu + du + (x - cu) * su + self.nudge(x, y), 9.5 + dv + (y - 9.5) * sv + r0 + (r1 - r0) * (y - j)
        return x, y

    def nudge(self, x, y):
        """Per-stem correction (EDGES): each vertical edge leans as the reference's does."""
        def at(i):
            e = EDGES.get(i)
            if not e: return 0.0
            if y <= KNEES[0]: return e[0]
            for k in range(1, len(KNEES)):
                if y <= KNEES[k]:
                    return e[k - 1] + (e[k] - e[k - 1]) * (y - KNEES[k - 1]) / float(KNEES[k] - KNEES[k - 1])
            return e[-1]
        i = int(x)
        return at(i) * (1 - (x - i)) + at(i + 1) * (x - i)

    def cell(self, x, y, w, h):
        ys = [y] + [k for k in KNEES if y < k < y + h] + [y + h]       # the stems bend where nudge() does
        pts = [self.P(*self.set(x, v)) for v in ys] + [self.P(*self.set(x + w, v)) for v in reversed(ys)]
        return 'M' + 'L'.join('%.1f %.1f' % p for p in pts) + 'z'

    def wordmark(self):
        e = ease((self.t - 0.62) / 0.2)
        if e <= 0:
            return []
        out = ''.join(self.cell(*q) for q in self.rects())
        col = self.c['bgDeep']
        # the hairline stroke closes the antialiasing seams between neighbouring cells
        return [self.path(out, col, 0.96 * e, ' stroke="%s" stroke-width="%.2f" stroke-linejoin="miter"' % (col, 12.0 * self.k))]

    def blob(self, u, v, a, b, n=6):
        """An irregular chip in plane cells, about a x b."""
        pts = []
        for i in range(n):
            ang = 2 * math.pi * i / n + self.rnd.uniform(-0.4, 0.4); q = self.rnd.uniform(0.35, 1.0)
            pts.append(self.P(u + math.cos(ang) * a * q, v + math.sin(ang) * b * q))
        return 'M' + 'L'.join('%.1f %.1f' % p for p in pts) + 'z'

    def stroke(self, x, y, ang, ln, w0, w1, bend=0.05, steps=7):
        """A scratch as a filled ribbon whose width wanders between w0 and w1 (screen px)."""
        up, dn = [], []
        for i in range(steps + 1):
            f = i / steps
            w = (w0 + (w1 - w0) * self.rnd.random()) * math.sin(math.pi * (0.08 + 0.84 * f)) / 2
            nx, ny = -math.sin(ang), math.cos(ang)
            up.append((x + nx * w, y + ny * w)); dn.append((x - nx * w, y - ny * w))
            ang += self.rnd.gauss(0, bend)
            x += math.cos(ang) * ln / steps; y += math.sin(ang) * ln / steps
        return 'M' + 'L'.join('%.1f %.1f' % p for p in up + dn[::-1]) + 'z'

    def grime(self):
        c, r, o, k = self.c, self.rnd, [], self.k
        W, H = self.w, self.h
        # thin red interference lines across the lettering
        d = self.quad(27, 7.6, 46, 7.72) + self.quad(55, 8.5, 82, 8.62) + self.quad(-2, 5.2, 9, 5.3) + self.quad(60, 10.1, 81, 10.18)
        # everything that follows the letter shapes goes out with the wordmark layer, not with the grime,
        # so the plain artwork carries no trace of the lettering
        e = ease((self.t - 0.62) / 0.2)
        worn = self.worn = []
        worn.append(self.path(d, c['red'], 0.6 * e))
        worn.append(self.path(self.lines(-0.5, 81.5, 0, 19, 0.45, 0.1), c['cyanDim'], 0.18 * e))  # scanlines show through the ink
        rects = self.rects()
        chips, flecks = '', ''
        for _ in range(260):                           # chipped print: bites out of the letter edges
            x, y, w, h = r.choice(rects)
            side = r.random()
            u = x + (0 if side < 0.25 else w if side < 0.5 else r.uniform(0, w))
            v = y + (r.uniform(0, h) if side < 0.5 else 0 if side < 0.75 else h)
            u, v = self.set(u, v)
            chips += self.blob(u, v, r.uniform(0.06, 0.2), r.uniform(0.06, 0.22))
        for _ in range(420):                           # and finer wear inside the strokes
            x, y, w, h = r.choice(rects)
            flecks += self.blob(*self.set(x + r.uniform(0, w), y + r.uniform(0, h)), r.uniform(0.05, 0.22), r.uniform(0.05, 0.3), 5)
        worn.append(self.path(chips, c['cyanDim'], 0.95 * e))
        worn.append(self.path(flecks, c['cyanSoft'], 0.75 * e))
        if e <= 0:
            del worn[:]
        long_, hair = '', ''
        for i in range(34):                            # a few long scratches of uneven width
            x, y = r.uniform(-0.05, 0.95) * W, r.uniform(0.0, 1.0) * H
            ang = math.radians(r.choice([r.gauss(-30, 10), r.gauss(-30, 10), r.gauss(14, 6), r.gauss(-72, 10)]))
            long_ += self.stroke(x, y, ang, r.uniform(220, 900) * k, 0.6 * k, r.uniform(2.5, 7) * k, 0.035, 9)
        for i in range(150):                           # hairlines
            x, y = r.uniform(-0.05, 1.05) * W, r.uniform(-0.05, 1.05) * H
            ang = math.radians(r.choice([r.gauss(-32, 14), r.gauss(12, 8), r.gauss(-75, 10), r.uniform(0, 180)]))
            hair += self.stroke(x, y, ang, min(500, r.lognormvariate(4.2, 0.8)) * k, 0.5 * k, r.uniform(1, 2.6) * k, 0.08, 4)
        o.append(self.path(hair, c['paper'], 0.85))
        o.append(self.path(long_, c['paper']))
        smear = ''
        for _ in range(48):                            # smears: knots of short scuffs and chips
            cx, cy = r.uniform(0.02, 0.98) * W, r.uniform(0.02, 0.98) * H
            ang0, sp = r.uniform(0, math.pi), r.uniform(25, 90) * k
            for _ in range(r.randint(6, 22)):
                x, y = cx + r.gauss(0, sp), cy + r.gauss(0, sp * 0.6)
                if r.random() < 0.55:
                    smear += self.stroke(x, y, ang0 + r.gauss(0, 0.5), r.uniform(8, 60) * k, 0.8 * k, r.uniform(2, 6) * k, 0.25, 3)
                else:
                    q = r.uniform(1.5, 7) * k
                    smear += 'M%.1f %.1fl%.1f %.1fl%.1f %.1fl%.1f %.1fz' % (x, y, q, r.uniform(-q, q) * 0.5, r.uniform(-q, q) * 0.4, q * r.uniform(0.4, 1.2), -q * r.uniform(0.3, 1), r.uniform(0, q) * 0.5)
        o.append(self.path(smear, c['paper']))
        for op, lo, hi, n in [(0.4, 0.8, 1.8, 900), (1, 1.4, 3.6, 520)]:   # dust, thicker toward the corners
            d = ''
            for _ in range(n):
                x, y = r.random(), r.random()
                if r.random() < 0.5:
                    x, y = x ** 0.5 if r.random() < 0.6 else 1 - x ** 0.5, y ** 2.2
                rad = r.uniform(lo, hi) * k
                d += 'M%.1f %.1fh%.1fv%.1fh-%.1fz' % (x * W, y * H, rad, rad * r.uniform(0.6, 1.4), rad)
            o.append(self.path(d, c['paper'], op))
        for _ in range(16):                            # out-of-focus specks
            x, y = r.uniform(0.02, 0.98) * W, r.uniform(0.02, 0.98) * H
            o.append('<circle cx="%.0f" cy="%.0f" r="%.1f" fill="%s" opacity="%.2f" filter="url(#blurS)"/>' % (x, y, r.uniform(5, 13) * k, c['cyan'], r.uniform(0.3, 0.8)))
        return o

    # ---- document ---------------------------------------------------------
    def render(self, layers, grade=True):
        c, k, W, H = self.c, self.k, self.w, self.h
        bx0, by0 = self.P(20, self.TOP); bx1, by1 = self.P(20, self.BOT)
        lx0, ly0 = self.P(-25, 14); lx1, ly1 = self.P(30, 14)
        rx0, ry0 = self.P(62, 4); rx1, ry1 = self.P(84, 4)
        defs = '''<defs>
<radialGradient id="gGround" cx="0.5" cy="0.35" r="0.9"><stop offset="0" stop-color="{cyanFaint}" stop-opacity="0.55"/><stop offset="1" stop-color="{cyanFaint}" stop-opacity="0"/></radialGradient>
<linearGradient id="gLift" gradientUnits="userSpaceOnUse" x1="{bx0:.0f}" y1="{by0:.0f}" x2="{bx1:.0f}" y2="{by1:.0f}"><stop offset="0" stop-color="{teal}" stop-opacity="0.3"/><stop offset="0.08" stop-color="{teal}" stop-opacity="0.62"/><stop offset="0.6" stop-color="{teal}" stop-opacity="0.5"/><stop offset="0.8" stop-color="{teal}" stop-opacity="0"/></linearGradient>
<linearGradient id="gSink" gradientUnits="userSpaceOnUse" x1="{bx0:.0f}" y1="{by0:.0f}" x2="{bx1:.0f}" y2="{by1:.0f}"><stop offset="0.68" stop-color="{cyanFaint}" stop-opacity="0"/><stop offset="0.8" stop-color="{cyanFaint}" stop-opacity="0.45"/><stop offset="0.93" stop-color="{cyanFaint}" stop-opacity="0.82"/><stop offset="1" stop-color="{cyanFaint}" stop-opacity="0.8"/></linearGradient>
<linearGradient id="gLeft" gradientUnits="userSpaceOnUse" x1="{lx0:.0f}" y1="{ly0:.0f}" x2="{lx1:.0f}" y2="{ly1:.0f}"><stop offset="0" stop-color="{cyanFaint}" stop-opacity="0.6"/><stop offset="1" stop-color="{cyanFaint}" stop-opacity="0"/></linearGradient>
<linearGradient id="gRight" gradientUnits="userSpaceOnUse" x1="{rx0:.0f}" y1="{ry0:.0f}" x2="{rx1:.0f}" y2="{ry1:.0f}"><stop offset="0" stop-color="{cyan}" stop-opacity="0"/><stop offset="1" stop-color="{cyan}" stop-opacity="0.55"/></linearGradient>
<filter id="glow" x="-20%" y="-300%" width="140%" height="700%"><feGaussianBlur stdDeviation="{g1:.1f}" result="a"/><feGaussianBlur in="SourceGraphic" stdDeviation="{g2:.1f}" result="b"/><feMerge><feMergeNode in="a"/><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
<filter id="glowS" x="-10%" y="-100%" width="120%" height="300%"><feGaussianBlur stdDeviation="{g2:.1f}" result="a"/><feMerge><feMergeNode in="a"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
<filter id="blurL" x="-30%" y="-600%" width="160%" height="1300%"><feGaussianBlur stdDeviation="{g3:.1f}"/></filter>
<filter id="blurS" x="-20%" y="-200%" width="140%" height="500%"><feGaussianBlur stdDeviation="{g2:.1f}"/></filter>
<filter id="dof" x="0" y="0" width="100%" height="100%"><feGaussianBlur stdDeviation="{g4:.1f}"/></filter>
<linearGradient id="gFall" x1="0" y1="0" x2="0" y2="1"><stop offset="0.80" stop-color="{paper}" stop-opacity="0"/><stop offset="1" stop-color="{paper}"/></linearGradient>
<mask id="mFall" maskUnits="userSpaceOnUse" x="0" y="0" width="{W}" height="{H}"><rect width="{W}" height="{H}" fill="url(#gFall)"/></mask>
<radialGradient id="gVig" cx="0.5" cy="0.46" r="0.75"><stop offset="0.55" stop-color="{bgDeep}" stop-opacity="0"/><stop offset="1" stop-color="{bgDeep}" stop-opacity="0.8"/></radialGradient>
<linearGradient id="gTint" x1="0" y1="0" x2="0" y2="1"><stop offset="0.7" stop-color="{bgRedTop}" stop-opacity="0"/><stop offset="1" stop-color="{bgRedTop}" stop-opacity="0.7"/></linearGradient>
</defs>'''.format(W=W, H=H, bx0=bx0, by0=by0, bx1=bx1, by1=by1, lx0=lx0, ly0=ly0, lx1=lx1, ly1=ly1, rx0=rx0, ry0=ry0, rx1=rx1, ry1=ry1, g1=7 * k, g2=2.2 * k, g3=22 * k, g4=7 * k, **c)
        parts = {name: getattr(self, name)() for name in LAYERS}   # always walk every layer: stable random stream
        parts['wordmark'] += self.worn
        body = ['<g id="%s">%s</g>' % (name, '\n'.join(parts[name])) for name in LAYERS if name in layers]
        out = ['<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="%d" height="%d" viewBox="0 0 %d %d">' % (W, H, W, H), defs,
               '<g id="scene">', '\n'.join(body), '</g>']
        if grade:
            out.append('<use xlink:href="#scene" href="#scene" filter="url(#dof)" mask="url(#mFall)"/>')
            if 'ground' in layers:
                out.append('<rect width="%d" height="%d" fill="url(#gTint)"/><rect width="%d" height="%d" fill="url(#gVig)"/>' % (W, H, W, H))
        out.append('</svg>')
        return '\n'.join(out)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--size', default='3840x2160')
    ap.add_argument('--t', type=float, default=1.0)
    ap.add_argument('--layers', default=','.join(LAYERS))
    ap.add_argument('--no-grade', action='store_true')
    a = ap.parse_args()
    w, h = (int(x) for x in a.size.lower().split('x'))
    layers = [x for x in a.layers.split(',') if x]
    bad = [x for x in layers if x not in LAYERS]
    if bad:
        sys.exit('scene.py: unknown layer(s) %s; choose from %s' % (bad, LAYERS))
    sys.stdout.write(Scene(w, h, a.t).render(layers, not a.no_grade))


if __name__ == '__main__':
    main()
