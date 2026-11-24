#!/usr/bin/env python3
"""Pixel tools over 8-bit RGB/RGBA PNG. Palette PNGs are supported (colours are then quantised to that image's 256-entry palette). Pure standard library, no dependencies.
usage:
  px.py at FILE x,y [x,y ...]            -> hex colour at points
  px.py avg FILE x0,y0,x1,y1 [...]       -> mean colour of boxes
  px.py top FILE x0,y0,x1,y1 [n] [q]     -> n most common colours in box (quantised to q, default 8)
  px.py row FILE y x0 x1                 -> run-length colours along a row
  px.py col FILE x y0 y1                 -> run-length colours along a column
"""
import struct, sys
from collections import Counter
def load(p):
    import zlib
    d = open(p, 'rb').read()
    assert d[:8] == b'\x89PNG\r\n\x1a\n', 'not a PNG'
    i = 8; idat = b''
    while i < len(d):
        n, = struct.unpack_from('>I', d, i); t = d[i+4:i+8]; body = d[i+8:i+8+n]; i += 12 + n
        if t == b'IHDR':
            w, h, bd, ct, _, _, il = struct.unpack('>IIBBBBB', body)
            assert bd == 8 and il == 0 and ct in (2, 3, 6), 'unsupported PNG (need 8-bit RGB/RGBA/palette, non-interlaced)'
            B = {2: 3, 3: 1, 6: 4}[ct]
        elif t == b'PLTE': pal = body
        elif t == b'IDAT': idat += body
    raw = zlib.decompress(idat); stride = w * B
    out = bytearray(h * stride); prev = bytearray(stride); pos = 0
    for y in range(h):
        f = raw[pos]; line = bytearray(raw[pos+1:pos+1+stride]); pos += 1 + stride
        if f == 1:
            for x in range(B, stride): line[x] = (line[x] + line[x-B]) & 255
        elif f == 2:
            for x in range(stride): line[x] = (line[x] + prev[x]) & 255
        elif f == 3:
            for x in range(stride): line[x] = (line[x] + (((line[x-B] if x >= B else 0) + prev[x]) >> 1)) & 255
        elif f == 4:
            for x in range(stride):
                a = line[x-B] if x >= B else 0; b = prev[x]; c = prev[x-B] if x >= B else 0
                pa = abs(b - c); pb = abs(a - c); pc = abs(a + b - 2 * c)
                line[x] = (line[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        out[y*stride:(y+1)*stride] = line; prev = line
    def get(x, y):
        k = y * stride + x * B
        if B == 1:
            j = out[k] * 3
            return pal[j], pal[j+1], pal[j+2]
        return out[k], out[k+1], out[k+2]
    return w, h, get
hx = lambda c: '#%02x%02x%02x' % tuple(int(round(v)) for v in c)
def runs(seq, tol=10):
    out = []; start = 0; cur = seq[0]; acc = [cur]
    for i, c in enumerate(seq[1:], 1):
        if max(abs(a - b) for a, b in zip(c, cur)) > tol:
            m = [sum(v[k] for v in acc) / len(acc) for k in range(3)]
            out.append((start, i - 1, hx(m))); start = i; acc = []
        cur = c; acc.append(c)
    m = [sum(v[k] for v in acc) / len(acc) for k in range(3)]
    out.append((start, len(seq) - 1, hx(m)))
    return out
cmd, f = sys.argv[1], sys.argv[2]
w, h, get = load(f)
a = sys.argv[3:]
if cmd == 'at':
    for p in a:
        x, y = map(int, p.split(',')); print(p, hx(get(x, y)))
elif cmd == 'avg':
    for p in a:
        x0, y0, x1, y1 = map(int, p.split(','))
        px = [get(x, y) for y in range(y0, y1) for x in range(x0, x1)]
        print(p, hx([sum(c[k] for c in px) / len(px) for k in range(3)]))
elif cmd == 'top':
    x0, y0, x1, y1 = map(int, a[0].split(','))
    n = int(a[1]) if len(a) > 1 else 8; q = int(a[2]) if len(a) > 2 else 8
    c = Counter()
    for y in range(y0, y1):
        for x in range(x0, x1):
            r, g, b = get(x, y); c[(r // q * q + q // 2, g // q * q + q // 2, b // q * q + q // 2)] += 1
    tot = sum(c.values())
    for col, k in c.most_common(n): print(hx(col), '%.1f%%' % (100 * k / tot))
elif cmd == 'row':
    y, x0, x1 = map(int, a[:3])
    for s, e, col in runs([get(x, y) for x in range(x0, x1)]): print(x0 + s, x0 + e, e - s + 1, col)
elif cmd == 'col':
    x, y0, y1 = map(int, a[:3])
    for s, e, col in runs([get(x, y) for y in range(y0, y1)]): print(y0 + s, y0 + e, e - s + 1, col)
