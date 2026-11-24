#!/usr/bin/env python3
"""Motion for the neon-bars wallpaper: light flowing along the bars, slow dust, intro glitches.

usage: motion.py still <base.png> <bars.png> <calm.png> <out.png>
       motion.py loop  <base.png> <bars.png> <calm.png> --frames N          > raw rgb24 frames
       motion.py intro <frames-dir> <bars.png> <calm.png> --frames N --fps F > raw rgb24 frames

base.png is the settled scene (scene.py neon-bars), bars.png the bars alone and calm.png
the centre veil alone (both on transparent). The still is the loop's first frame, the loop
is periodic in its phase so it repeats without a seam, and the intro's last frame is the
still. Everything is a pure function of the frame number: no clock, fixed seeds.
Needs python3 with numpy and Pillow (render time only; nothing here ships).
"""
import argparse, glob, math, os, sys
import numpy as np
from PIL import Image

ANGLE = math.atan2(198, 1270)          # the bars' direction on screen (art/title/scene.py CORNERS)


def load(path, mode='RGB'):
    return np.asarray(Image.open(path).convert(mode), dtype=np.float32) / 255.0


class Flow:
    def __init__(self, bars, calm):
        h, w = bars.shape[:2]
        self.h, self.w, self.k = h, w, h / 2160.0
        a = bars[..., 3:4]
        self.light = bars[..., :3] * a * (1.0 - calm[..., 3:4])
        ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
        u = xs * math.cos(ANGLE) + ys * math.sin(ANGLE)         # along the bars
        v = -xs * math.sin(ANGLE) + ys * math.cos(ANGLE)        # across them
        self.u = (u / (w * 0.55) + 0.35 * np.sin(v / (h * 0.09))).astype(np.float32)
        self.quiet = (1.0 - calm[..., 3]).astype(np.float32)
        rng = np.random.default_rng(2077)
        n = 240
        self.dust = dict(x=rng.uniform(0, w, n), y=rng.uniform(0, h, n), r=rng.uniform(1.2, 3.2, n) * self.k,
                         orbit=rng.uniform(30, 110, n) * self.k, ecc=rng.uniform(0.3, 0.8, n),
                         th=rng.uniform(0, 2 * math.pi, n), spin=rng.choice([-1, 1], n),
                         tw=rng.choice([1, 2, 3], n), ph=rng.uniform(0, 2 * math.pi, n),
                         lum=rng.uniform(0.25, 0.7, n), cyan=rng.random(n) < 0.35)

    def overlay(self, phase):
        """Additive light for loop phase 0..1; overlay(0) == overlay(1)."""
        band = np.cos(2 * math.pi * (self.u - phase))
        band = np.clip(band, 0, None) ** 10
        out = self.light * band[..., None] * 0.9
        d = self.dust
        tau = 2 * math.pi * phase
        cx = d['x'] + d['orbit'] * np.cos(d['spin'] * tau + d['th'])
        cy = d['y'] + d['orbit'] * d['ecc'] * np.sin(d['spin'] * tau + d['th'])
        lum = d['lum'] * (0.55 + 0.45 * np.cos(d['tw'] * tau + d['ph']))
        paper, cyan = np.array([0.84, 0.93, 0.92], np.float32), np.array([0.37, 0.96, 1.0], np.float32)
        for i in range(len(cx)):
            r = d['r'][i] * 3
            x0, x1 = int(max(0, cx[i] - r)), int(min(self.w, cx[i] + r + 1))
            y0, y1 = int(max(0, cy[i] - r)), int(min(self.h, cy[i] + r + 1))
            if x0 >= x1 or y0 >= y1:
                continue
            yy, xx = np.mgrid[y0:y1, x0:x1].astype(np.float32)
            g = np.exp(-((xx - cx[i]) ** 2 + (yy - cy[i]) ** 2) / (2 * d['r'][i] ** 2)) * lum[i]
            g *= self.quiet[y0:y1, x0:x1] * 0.7 + 0.3
            out[y0:y1, x0:x1] += g[..., None] * (cyan if d['cyan'][i] else paper)
        return out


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
    return np.clip(out * 1.12, 0, 1)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('mode', choices=['still', 'loop', 'intro'])
    ap.add_argument('src'); ap.add_argument('bars'); ap.add_argument('calm')
    ap.add_argument('out', nargs='?')
    ap.add_argument('--frames', type=int, default=288)
    ap.add_argument('--fps', type=int, default=24)
    a = ap.parse_args()
    flow = Flow(load(a.bars, 'RGBA'), load(a.calm, 'RGBA'))
    if a.mode == 'still':
        Image.fromarray(to8(load(a.src) + flow.overlay(0.0))).save(a.out)
        return
    sink = sys.stdout.buffer
    if a.mode == 'loop':
        base = load(a.src)
        for i in range(a.frames):
            sink.write(to8(base + flow.overlay(i / a.frames)).tobytes())
        return
    # intro: frames-dir holds f0000.png.. (scene at t = 0..1); after the last the scene holds
    frames = sorted(glob.glob(os.path.join(a.src, 'f*.png')))
    still = to8(load(frames[-1]) + flow.overlay(0.0))
    light = flow.overlay(0.0)
    fps, n = a.fps, a.frames
    hits = {int(1.9 * fps): 1, int(1.9 * fps) + 1: 2, int(1.9 * fps) + 2: 3,
            int(3.3 * fps): 4, int(3.3 * fps) + 1: 5, int(3.3 * fps) + 2: 6}
    fade0, fade1 = int(n - 1.6 * fps), int(n - 0.4 * fps)
    for i in range(n):
        if i >= fade1:
            sink.write(still.tobytes()); continue
        img = load(frames[min(i, len(frames) - 1)])
        if i >= fade0:
            img = img + light * ((i - fade0) / (fade1 - fade0))
        if i in hits:
            img = glitch(img, hits[i], flow.k)
        sink.write(to8(img).tobytes())


if __name__ == '__main__':
    main()
