#!/usr/bin/env python3
"""Title artwork as a layered SVG scene. Standard library only.

usage: scene.py [--size WxH] [--t T] [--layers a,b,...] [--no-grade] > scene.svg

Everything sits on one tilted plane. Plane coordinates (u, v) are the cells of
art/wordmark-pixel.svg: the wordmark occupies u 0..81, v 0..19, and every bar,
dot column and plus mark is placed in the same units, then projected to the
screen by one homography (CORNERS below, measured on the 1672x941 reference).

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
# Screen position (reference px) of the plane points (0,1) (81,1) (81,17) (0,17).
PLANE = [(0, 1), (81, 1), (81, 17), (0, 17)]
CORNERS = [(267, 219), (1578, 410), (1562, 664), (229, 427)]
LAYERS = ['ground', 'panel', 'bars', 'matrix', 'plus', 'wordmark', 'grime']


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
        x, y = self.proj(u, v)
        return x * self.sx, y * self.sy

    def quad(self, u0, v0, u1, v1):
        pts = [self.P(u0, v0), self.P(u1, v0), self.P(u1, v1), self.P(u0, v1)]
        return 'M' + 'L'.join('%.1f %.1f' % p for p in pts) + 'z'

    def path(self, d, fill, opacity=1, extra=''):
        o = '' if opacity >= 1 else ' opacity="%.2f"' % opacity
        return '<path d="%s" fill="%s"%s%s/>' % (d, fill, o, extra)

    # ---- layers -----------------------------------------------------------
    def ground(self):
        c = self.c
        return ['<rect width="%d" height="%d" fill="%s"/>' % (self.w, self.h, c['bgDeep']),
                '<rect width="%d" height="%d" fill="url(#gGround)"/>' % (self.w, self.h),
                self.path(self.quad(-40, 20.5, 110, 33), c['cyanFaint'], 0.9),
                self.path(self.quad(-40, -30, 110, -5.5), c['bg'], 0.55)]

    def panel(self):
        c, r, o = self.c, self.rnd, []
        e = ease(self.t / 0.45)
        if e <= 0:
            return o
        top, bot = -5.5, 20.5
        u1 = -40 + 150 * e                           # band wipes in from the left
        o.append('<g>')
        o.append(self.path(self.quad(-40, top, u1, bot), 'url(#gBand)'))
        for _ in range(70):                          # long streaks: the band is brushed light, not flat
            v = r.uniform(top, bot - 0.3); hh = r.choice([0.12, 0.2, 0.35, 0.6, 1.1, 1.8])
            ua = r.uniform(-40, 70); ub = min(u1, ua + r.uniform(15, 90))
            if ub <= ua: continue
            col = r.choice([c['cyanSoft'], c['cyan'], c['cyan'], c['bgDeep'], c['cyanFaint']])
            o.append(self.path(self.quad(ua, v, ub, min(bot, v + hh)), col, r.uniform(0.10, 0.38)))
        d = ''
        v = top
        while v < bot:                               # scanlines
            d += self.quad(-40, v, u1, v + 0.085); v += 0.25
        o.append(self.path(d, c['bgDeep'], 0.42))
        o.append('</g>')
        edge = self.quad(-40, bot - 0.06, u1, bot + 0.12) + self.quad(-40, top - 0.1, u1, top + 0.03)
        o.append(self.path(edge, c['cyan'], 0.95, ' filter="url(#glowS)"'))
        return o

    BARS = [  # v, height, colour token, [(u0, u1), ...]
        (-10.9, 0.5, 'red', [(-16, 13.5), (26, 33.5), (34.6, 41)]),
        (-7.9, 0.55, 'red', [(-18, 8), (10.3, 33.3), (35.4, 43), (44.4, 47), (48.4, 60), (63, 72), (73.4, 76.4), (78, 110)]),
        (-6.3, 0.3, 'red', [(-4, 6), (9, 22), (24, 31)]),
        (30.4, 0.7, 'red', [(-40, 60), (62.5, 71)]),
        (33.6, 1.0, 'cyanSoft', [(22.9, 46), (49.8, 66.3)]),
        (36.2, 1.3, 'cyanSoft', [(-40, 17)]),
        (39.2, 0.8, 'cyanSoft', [(-40, 9), (12, 30)]),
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
                o.append(self.path(d, c[col], 0.85, ' filter="url(#blurL)"'))
                o.append(self.path(d, c[col], 1, ' filter="url(#glow)"'))
                if col == 'red':                         # hot core
                    o.append(self.path(d, c['redHot'], 0.9))
        e = ease((self.t - 0.2) / 0.3)
        if e > 0:                                        # the one solid block, top left of centre
            pts = [(15.2, -13.2), (17.6, -19.6), (22.2, -19.6), (24, -14.6), (22.4, -11.6), (16.4, -11.6)]
            d = 'M' + 'L'.join('%.1f %.1f' % self.P(*p) for p in pts) + 'z'
            o.append(self.path(d, c['red'], 0.6 * e, ' filter="url(#blurL)"'))
            o.append(self.path(d, c['red'], e, ' filter="url(#glow)"'))
        return o

    MATRIX = [  # u0, v0, columns, rows, opacity
        (-16.5, 1.5, 7, 59, 0.75), (-12, 6, 8, 36, 0.9), (4.5, 17.2, 9, 12, 0.85), (9.5, 18.2, 5, 16, 0.6),
        (20, -4, 5, 35, 0.35), (28, 18.4, 12, 10, 0.85), (40, -4.5, 7, 40, 0.3), (52.6, -5, 9, 24, 0.7),
        (64, 0.5, 5, 43, 0.3), (75, 18, 9, 17, 0.85), (33, 21.5, 7, 21, 0.45), (58, 21.5, 8, 13, 0.4),
        (-6, 21.5, 11, 18, 0.4),
    ]

    def matrix(self):
        c, r, o = self.c, self.rnd, []
        pitch, dot = 0.31, 0.18
        typed = ease((self.t - 0.3) / 0.5)
        for u0, v0, cols, rows, op in self.MATRIX:
            d = ''
            for cc in range(cols):
                n = int(rows * r.uniform(0.55, 1.0))
                for rr in range(rows):
                    on = r.random() < 0.72
                    if rr < n and on and rr < typed * rows:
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
        arm, th, d = 0.55, 0.055, ''
        v = -24.0
        while v < -15.5:
            u = 48.0
            while u < 100:
                d += self.quad(u - arm, v - th, u + arm, v + th) + self.quad(u - th * 0.8, v - arm, u + th * 0.8, v + arm)
                u += 4.4
            v += 3.3
        for u in range(48, 100, 2):                    # dashed rule through the grid
            d += self.quad(u, -19.1, u + 1.2, -19.02)
        o.append(self.path(d, c['cyan'], 0.75 * e))
        return o

    def wordmark(self):
        e = ease((self.t - 0.62) / 0.2)
        if e <= 0:
            return []
        svg = open(os.path.join(ROOT, 'art', 'wordmark-pixel.svg')).read()
        d = re.search(r'id="wordmark"[^>]* d="([^"]+)"', svg).group(1)
        out = ''
        for x, y, w, h in re.findall(r'M(\d+) (\d+)h(\d+)v(\d+)h-\d+z', d):
            x, y, w, h = int(x), int(y), int(w), int(h)
            out += self.quad(x, y, x + w, y + h)
        col = self.c['bgDeep']
        # the hairline stroke closes the antialiasing seams between neighbouring cells
        return [self.path(out, col, 0.96 * e, ' stroke="%s" stroke-width="%.2f" stroke-linejoin="miter"' % (col, 2.0 * self.k))]

    def grime(self):
        c, r, o, k = self.c, self.rnd, [], self.k
        W, H = self.w, self.h
        # thin red interference lines across the lettering
        d = self.quad(27, 7.6, 46, 7.72) + self.quad(55, 8.5, 82, 8.62) + self.quad(-2, 5.2, 9, 5.3) + self.quad(60, 10.1, 81, 10.18)
        o.append(self.path(d, c['red'], 0.6))
        d, v = '', 0.0
        while v < 19:                                  # the panel's scanlines show faintly through the lettering
            d += self.quad(-0.5, v, 81.5, v + 0.07); v += 0.25
        o.append(self.path(d, c['cyanDim'], 0.3))
        d = ''
        for _ in range(700):                           # worn print: specks of panel showing through the letters
            u, v = r.uniform(0, 81), r.uniform(0, 19); a = r.uniform(0.06, 0.3)
            d += self.quad(u, v, u + a, v + a * r.uniform(0.4, 1.6))
        o.append(self.path(d, c['cyanDim'], 0.55))
        fine, bold = [], []
        for i in range(330):                           # scratches
            x, y = r.uniform(-0.05, 1.05) * W, r.uniform(-0.05, 1.05) * H
            ang = math.radians(r.choice([r.gauss(-32, 14), r.gauss(-32, 14), r.gauss(12, 6), r.gauss(-75, 10), r.uniform(0, 180)]))
            ln = min(900, r.lognormvariate(4.2, 0.9)) * k * (3.5 if i < 9 else 1)
            seg = 'M%.1f %.1f' % (x, y)
            n = r.randint(1, 3)
            for _ in range(n):
                ang += r.gauss(0, 0.06)
                x += math.cos(ang) * ln / n; y += math.sin(ang) * ln / n
                seg += 'L%.1f %.1f' % (x, y)
            (bold if r.random() < 0.4 else fine).append(seg)
        o.append('<path d="%s" fill="none" stroke="%s" stroke-width="%.2f" stroke-linecap="round" opacity="0.45"/>' % (''.join(fine), c['paper'], 1.1 * k))
        o.append('<path d="%s" fill="none" stroke="%s" stroke-width="%.2f" stroke-linecap="round" opacity="0.8"/>' % (''.join(bold), c['paper'], 2.4 * k))
        for op, lo, hi, n in [(0.35, 0.8, 1.8, 900), (0.7, 1.2, 3.2, 320)]:   # dust, thicker toward the corners
            d = ''
            for _ in range(n):
                x, y = r.random(), r.random()
                if r.random() < 0.5:
                    x, y = x ** 0.5 if r.random() < 0.6 else 1 - x ** 0.5, y ** 2.2
                rad = r.uniform(lo, hi) * k
                d += 'M%.1f %.1fh%.1fv%.1fh-%.1fz' % (x * W, y * H, rad, rad * r.uniform(0.6, 1.4), rad)
            o.append(self.path(d, c['paper'], op))
        for _ in range(14):                            # out-of-focus specks
            x, y = r.uniform(0.02, 0.98) * W, r.uniform(0.02, 0.98) * H
            o.append('<circle cx="%.0f" cy="%.0f" r="%.1f" fill="%s" opacity="%.2f" filter="url(#blurS)"/>' % (x, y, r.uniform(5, 13) * k, c['cyan'], r.uniform(0.25, 0.7)))
        return o

    # ---- document ---------------------------------------------------------
    def render(self, layers, grade=True):
        c, k, W, H = self.c, self.k, self.w, self.h
        bx0, by0 = self.P(-40, -5.5); bx1, by1 = self.P(-40 + 0.001, 20.5)
        defs = '''<defs>
<radialGradient id="gGround" cx="0.45" cy="0.4" r="0.8"><stop offset="0" stop-color="{bgAlt}"/><stop offset="1" stop-color="{bgDeep}"/></radialGradient>
<linearGradient id="gBand" gradientUnits="userSpaceOnUse" x1="{bx0:.0f}" y1="{by0:.0f}" x2="{bx1:.0f}" y2="{by1:.0f}"><stop offset="0" stop-color="{cyanSoft}"/><stop offset="0.22" stop-color="{cyan}"/><stop offset="0.5" stop-color="{cyanSoft}"/><stop offset="0.72" stop-color="{cyanDim}"/><stop offset="1" stop-color="{cyanSoft}"/></linearGradient>
<filter id="glow" x="-20%" y="-300%" width="140%" height="700%"><feGaussianBlur stdDeviation="{g1:.1f}" result="a"/><feGaussianBlur in="SourceGraphic" stdDeviation="{g2:.1f}" result="b"/><feMerge><feMergeNode in="a"/><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
<filter id="glowS" x="-10%" y="-100%" width="120%" height="300%"><feGaussianBlur stdDeviation="{g2:.1f}" result="a"/><feMerge><feMergeNode in="a"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
<filter id="blurL" x="-30%" y="-600%" width="160%" height="1300%"><feGaussianBlur stdDeviation="{g3:.1f}"/></filter>
<filter id="blurS"><feGaussianBlur stdDeviation="{g2:.1f}"/></filter>
<filter id="dof" x="0" y="0" width="100%" height="100%"><feGaussianBlur stdDeviation="{g4:.1f}"/></filter>
<linearGradient id="gFall" x1="0" y1="0" x2="0" y2="1"><stop offset="0.60" stop-color="#000"/><stop offset="0.86" stop-color="#fff"/></linearGradient>
<radialGradient id="gFallTL" cx="0" cy="0" r="0.42"><stop offset="0.35" stop-color="#fff"/><stop offset="1" stop-color="#000"/></radialGradient>
<mask id="mFall" maskUnits="userSpaceOnUse" x="0" y="0" width="{W}" height="{H}"><rect width="{W}" height="{H}" fill="url(#gFall)"/><rect width="{W}" height="{H}" fill="url(#gFallTL)" style="mix-blend-mode:lighten"/></mask>
<radialGradient id="gVig" cx="0.5" cy="0.46" r="0.75"><stop offset="0.55" stop-color="{bgDeep}" stop-opacity="0"/><stop offset="1" stop-color="{bgDeep}" stop-opacity="0.8"/></radialGradient>
<linearGradient id="gTint" x1="0" y1="0" x2="0" y2="1"><stop offset="0.7" stop-color="{bgRedTop}" stop-opacity="0"/><stop offset="1" stop-color="{bgRedTop}" stop-opacity="0.7"/></linearGradient>
</defs>'''.format(W=W, H=H, bx0=bx0, by0=by0, bx1=bx1, by1=by1, g1=7 * k, g2=2.2 * k, g3=22 * k, g4=11 * k, **c)
        body = []
        for name in LAYERS:                              # always walk every layer so the random stream is stable
            part = getattr(self, name)()
            if name in layers:
                body.append('<g id="%s">%s</g>' % (name, '\n'.join(part)))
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
