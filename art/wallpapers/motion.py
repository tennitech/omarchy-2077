#!/usr/bin/env python3
"""Light and motion for the neon-bars wallpaper.

usage: motion.py still <dir> <out.png>
       motion.py loop  <dir> --frames N            > raw rgb24 frames
       motion.py intro <dir> --frames N --fps F    > raw rgb24 frames

<dir> holds the masks from `scene.py neon-bars --part ...`: emit.png, detail.png, grime.png,
calm.png, and for the intro emit-0000.png.. / detail-0000.png.. (the scene at t = 0..1).
The masks say where things are; this file makes them light: a hot core and three radii of
bloom on every bar, spill and haze on the ground around them, depth of field (near and far
ends out of focus), scratches on the glass, grade. The still is the loop's first frame, the
loop is periodic in its phase so it repeats without a seam, and the intro's last frames are
the still. Everything is a pure function of the frame number: no clock, fixed seeds.
Colours come from design/tokens.json. Needs python3 with numpy and Pillow (render time only).
"""
import argparse, collections, concurrent.futures, glob, json, math, os, sys
import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ANGLE = math.atan2(198, 1270)          # the bars' direction on screen (art/title/scene.py CORNERS)


def tokens():
    tok = json.load(open(os.path.join(ROOT, 'design', 'tokens.json')))['color']
    hexes = {n: (v['value'] if isinstance(v, dict) else v) for n, v in tok.items()}
    return {n: np.array([int(v[i:i + 2], 16) for i in (1, 3, 5)], np.float32) / 255.0 for n, v in hexes.items() if len(v) == 7}


def load(path):
    return np.asarray(Image.open(path).convert('RGB'), dtype=np.float32) / 255.0


def resize(a, w, h, how):
    if a.ndim == 2:
        return np.asarray(Image.fromarray(a, 'F').resize((w, h), how))
    return np.dstack([resize(a[..., i], w, h, how) for i in range(a.shape[2])])


def box(a, r, axis):
    if r < 1:
        return a
    pad = [(0, 0)] * a.ndim; pad[axis] = (r + 1, r)
    c = np.cumsum(np.pad(a, pad, mode='edge'), axis=axis, dtype=np.float64)
    n = a.shape[axis]
    hi = np.take(c, range(2 * r + 1, 2 * r + 1 + n), axis=axis); lo = np.take(c, range(0, n), axis=axis)
    return ((hi - lo) / (2 * r + 1)).astype(np.float32)


def blur(a, sigma):
    """Gaussian blur (three box passes) done at a size where sigma is about 4 px."""
    h, w = a.shape[:2]
    f = max(1, int(sigma / 4))
    s = resize(a, max(1, w // f), max(1, h // f), Image.BOX) if f > 1 else a
    r = max(1, int(round(sigma / f * 0.98)))
    for _ in range(3):
        s = box(box(s, r, 0), r, 1)
    return resize(s, w, h, Image.BILINEAR) if f > 1 else s


class Light:
    def __init__(self, src):
        self.c = tokens()
        self.grime = load(os.path.join(src, 'grime.png'))[..., 0]
        self.calm = np.asarray(Image.open(os.path.join(src, 'calm.png')).convert('RGBA'), dtype=np.float32)[..., 3] / 255.0
        h, w = self.grime.shape
        self.h, self.w, self.k = h, w, h / 2160.0
        ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
        a, b = xs / w, ys / h
        u = xs * math.cos(ANGLE) + ys * math.sin(ANGLE)         # along the bars
        v = -xs * math.sin(ANGLE) + ys * math.cos(ANGLE)        # across them
        self.u = (u / (w * 0.55) + 0.35 * np.sin(v / (h * 0.09))).astype(np.float32)
        # out of focus: the near end (bottom left) and the far ends (top left corner, top right)
        near = np.clip((0.42 - a) * 1.3 + (b - 0.60) * 1.6, 0, None) * 2.6
        far = np.clip((0.34 - a) + (0.30 - b) * 1.2, 0, None) * 4.2 + np.clip((a - 0.80) * 1.4 + (0.2 - b), 0, None) * 2.0
        self.focus = np.clip(near + far, 0, 2).astype(np.float32)
        # hotter toward the right edge of the band, where the reference burns out
        self.hot = (1.0 + 1.1 * np.clip((a - 0.55) / 0.45, 0, 1) ** 1.6).astype(np.float32)
        # the band is dark and streaked on the left and only burns toward the right
        rng = np.random.default_rng(2077_3)
        rows = np.repeat(rng.random(int(h / (5 * self.k)) + 2, dtype=np.float32), max(1, int(5 * self.k)))
        streak = rows[np.clip(v + h * 0.4, 0, len(rows) - 1).astype(np.int32)]
        ramp = np.clip((a - 0.18) / 0.5, 0, 1) ** 1.4
        self.hot *= (0.30 + 0.70 * ramp) * (1.0 - (0.75 - 0.45 * ramp) * (streak < 0.45))
        vig = np.hypot((a - 0.5) / 0.75, (b - 0.46) / 0.75)
        self.vig = (1.0 - 0.6 * np.clip((vig - 0.55) / 0.45, 0, 1) ** 1.5).astype(np.float32)
        self.tint = np.clip((b - 0.7) / 0.3, 0, 1).astype(np.float32) * 0.55
        rng = np.random.default_rng(2077)
        self.dither = (rng.random((h, w, 1), dtype=np.float32) - 0.5) / 255.0
        n = 240
        self.dust = dict(x=rng.uniform(0, w, n), y=rng.uniform(0, h, n), r=rng.uniform(1.2, 3.2, n) * self.k,
                         orbit=rng.uniform(30, 110, n) * self.k, ecc=rng.uniform(0.3, 0.8, n),
                         th=rng.uniform(0, 2 * math.pi, n), spin=rng.choice([-1, 1], n),
                         tw=rng.choice([1, 2, 3], n), ph=rng.uniform(0, 2 * math.pi, n),
                         lum=rng.uniform(0.25, 0.7, n), cyan=rng.random(n) < 0.35)
        m = 22                                                  # out-of-focus specks on the glass
        self.bokeh = dict(x=rng.uniform(0.02, 0.98, m) * w, y=rng.uniform(0.02, 0.98, m) * h,
                          r=rng.uniform(6, 20, m) * self.k, lum=rng.uniform(0.25, 0.8, m))
        s = self.grime
        k2 = max(1, int(round(2 * self.k)))
        self.scratch = np.dstack([np.roll(s, k2, 1), s, np.roll(s, -k2, 1)]) * self.c['paper'] * 0.4
        self.scratch += blur(s, 5 * self.k)[..., None] * self.c['paper'] * 0.2
        self.specks = self.discs(self.bokeh['x'], self.bokeh['y'], self.bokeh['r'], self.bokeh['lum'], None, soft=False)

    def discs(self, cx, cy, rad, lum, cyan, soft=True):
        out = np.zeros((self.h, self.w, 3), np.float32)
        paper, cy_ = self.c['paper'], self.c['cyan']
        for i in range(len(cx)):
            r = rad[i] * 3 if soft else rad[i] * 1.6
            x0, x1 = int(max(0, cx[i] - r)), int(min(self.w, cx[i] + r + 1))
            y0, y1 = int(max(0, cy[i] - r)), int(min(self.h, cy[i] + r + 1))
            if x0 >= x1 or y0 >= y1:
                continue
            yy, xx = np.mgrid[y0:y1, x0:x1].astype(np.float32)
            d2 = (xx - cx[i]) ** 2 + (yy - cy[i]) ** 2
            if soft:
                g = np.exp(-d2 / (2 * rad[i] ** 2)) * lum[i]
            else:
                g = np.clip((rad[i] - np.sqrt(d2)) / (0.35 * rad[i]), 0, 1) * lum[i] * 0.55
            out[y0:y1, x0:x1] += g[..., None] * (cy_ if (cyan is None or cyan[i]) else paper)
        return out

    def frame(self, emit, detail, phase=0.0, flow=1.0, power=1.0, dust=True):
        """The picture for one pair of masks. phase 0..1 is the loop's; frame(.., 0) == frame(.., 1)."""
        c, k = self.c, self.k
        stack = np.dstack([emit, detail[..., :2]])              # red bars, cyan bars, band, matrix, desk
        f = self.focus[..., None]
        soft, softer = blur(stack, 7 * k), blur(stack, 20 * k)
        stack = np.where(f < 1, stack + (soft - stack) * f, soft + (softer - soft) * (f - 1))
        red, cyan, band, dots, desk = (stack[..., i] for i in range(5))
        wave = np.clip(np.cos(2 * math.pi * (self.u - phase)), 0, None) ** 10 * flow
        band = band * self.hot * (1.0 + 0.35 * wave)
        bars = 1.0 + 0.9 * wave
        light = (red * bars)[..., None] * c['red'] * 0.9 + (cyan * bars)[..., None] * c['cyan'] * 0.7
        light += band[..., None] * (c['teal'] * 0.30 + c['cyanSoft'] * 0.30)
        dotl = dots[..., None]
        light = light * (1 - 0.8 * dotl) + dotl * c['red'] * 0.95
        light *= power
        img = light.copy()
        light = light + (red * bars * power)[..., None] * c['redMid'] * 1.4      # the red tubes throw a deeper red than their cores
        img += blur(light, 9 * k) * 0.30
        img += blur(light, 34 * k) * 0.30
        wide = blur(light, 120 * k)
        img += wide * 0.14
        haze = blur(light, 330 * k)
        ground = 0.45 + 1.4 * desk[..., None]                   # the lined desk takes more light than the gaps
        img += (wide * 0.16 + haze * 0.30) * ground
        img += c['bgDeep']
        img = img * self.vig[..., None]
        img = img + (c['bgRedTop'] - img) * (self.tint[..., None] * np.clip(1 - img.max(axis=2, keepdims=True) * 1.5, 0, 1))
        img += self.scratch * (0.75 + 0.6 * np.clip(img.mean(axis=2, keepdims=True) * 2, 0, 1)) + self.specks
        if dust:
            d = self.dust
            tau = 2 * math.pi * phase
            cx = d['x'] + d['orbit'] * np.cos(d['spin'] * tau + d['th'])
            cy = d['y'] + d['orbit'] * d['ecc'] * np.sin(d['spin'] * tau + d['th'])
            img += self.discs(cx, cy, d['r'], d['lum'] * (0.55 + 0.45 * np.cos(d['tw'] * tau + d['ph'])), d['cyan'])
        veil = self.calm[..., None] * 0.22
        img = img + (c['bgDeep'] - img) * veil
        # light past full scale keeps its colour: scale it back instead of letting channels clip to pink
        img = img / np.maximum(1.0, img.max(axis=2, keepdims=True))
        return to8(img + self.dither)


def to8(img):
    return (np.clip(img, 0, 1) * 255 + 0.5).astype(np.uint8)


def glitch(img, seed, k):
    """A short digital hit: shifted horizontal slices and a red/cyan split."""
    rng = np.random.default_rng(seed)
    out = img.copy()
    h, w = img.shape[:2]
    for _ in range(rng.integers(6, 12)):
        y = int(rng.uniform(0, h)); hh = int(rng.uniform(8, 120) * k); dx = int(rng.uniform(-160, 160) * k)
        out[y:y + hh] = np.roll(img[y:y + hh], dx, axis=1)
    s = int(14 * k)
    out[..., 0] = np.roll(out[..., 0], s, axis=1)
    out[..., 2] = np.roll(out[..., 2], -s, axis=1)
    return np.clip(out.astype(np.float32) * 1.12, 0, 255).astype(np.uint8)


LIGHT = None
JOB = None


def _init(src, job):
    global LIGHT, JOB
    LIGHT, JOB = Light(src), job
    JOB['still'] = dict(emit=load(os.path.join(src, 'emit.png')), detail=load(os.path.join(src, 'detail.png')))


def _loop(i):
    return LIGHT.frame(JOB['still']['emit'], JOB['still']['detail'], i / JOB['frames']).tobytes()


def _intro(i):
    fps, n, steps = JOB['fps'], JOB['frames'], JOB['steps']
    hits = {int(1.9 * fps): 1, int(1.9 * fps) + 1: 2, int(1.9 * fps) + 2: 3,
            int(3.3 * fps): 4, int(3.3 * fps) + 1: 5, int(3.3 * fps) + 2: 6}
    fade0, fade1 = int(n - 1.6 * fps), int(n - 0.4 * fps)       # the loop's light comes up, then the still holds
    j = min(i, steps - 1)
    if j == steps - 1:
        emit, detail = JOB['still']['emit'], JOB['still']['detail']
    else:
        emit, detail = load(os.path.join(JOB['src'], 'emit-%04d.png' % j)), load(os.path.join(JOB['src'], 'detail-%04d.png' % j))
    flow = min(1.0, max(0.0, (i - fade0) / (fade1 - fade0)))
    # the tubes strike: a flicker in the first second, full power after
    sec = i / fps
    power = 1.0 if sec > 1.1 else (0.25 + 0.75 * sec / 1.1) * (0.55 if int(sec * 24) % 5 == 1 else 1.0)
    img = LIGHT.frame(emit, detail, 0.0, flow, power)
    if i in hits:
        img = glitch(img, hits[i], LIGHT.k)
    return img.tobytes()


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('mode', choices=['still', 'loop', 'intro'])
    ap.add_argument('src')
    ap.add_argument('out', nargs='?')
    ap.add_argument('--frames', type=int, default=288)
    ap.add_argument('--fps', type=int, default=24)
    ap.add_argument('--jobs', type=int, default=min(6, os.cpu_count() or 1))
    a = ap.parse_args()
    job = dict(src=a.src, frames=a.frames, fps=a.fps, steps=len(glob.glob(os.path.join(a.src, 'emit-*.png'))))
    if a.mode == 'still':
        _init(a.src, job)
        Image.fromarray(LIGHT.frame(JOB['still']['emit'], JOB['still']['detail'], 0.0)).save(a.out)
        return
    sink = sys.stdout.buffer
    render = _loop if a.mode == 'loop' else _intro
    # A worker that dies (out of memory) breaks the pool and fails the run instead of hanging it.
    with concurrent.futures.ProcessPoolExecutor(a.jobs, initializer=_init, initargs=(a.src, job)) as pool:
        ahead = collections.deque()
        for i in range(a.frames):
            ahead.append(pool.submit(render, i))
            if len(ahead) > 2 * a.jobs:
                sink.write(ahead.popleft().result())
        while ahead:
            sink.write(ahead.popleft().result())


if __name__ == '__main__':
    main()
