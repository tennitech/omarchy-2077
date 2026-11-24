.pragma library

// Outline of a rectangle with 45-degree corner cuts, an optional raised tab at
// the left of the top edge and an optional notch in the middle of the left
// edge, inset by `inset` on every side (half the line width for a stroke, so
// the line lies inside the item on whole pixels).
// Returns a closed list of points, clockwise from the top-left.
function points(w, h, tl, tr, br, bl, inset, tabWidth, tabDepth, notchLength, notchDepth) {
  var k = 2 - Math.SQRT2
  function cut(c) {
    return c > 0 ? Math.max(0, c - inset * k) : 0
  }
  tl = cut(tl); tr = cut(tr); br = cut(br); bl = cut(bl)
  var x0 = inset, y0 = inset, x1 = w - inset, y1 = h - inset
  if (x1 <= x0 || y1 <= y0) return [Qt.point(0, 0), Qt.point(0, 0)]
  var p = [Qt.point(x0 + tl, y0)]
  var top = y0
  if (tabWidth > 0 && tabDepth > 0) {
    var tx = tabWidth - inset * (Math.SQRT2 - 1)
    top = y0 + tabDepth
    p.push(Qt.point(tx, y0), Qt.point(tx + tabDepth, top))
  }
  p.push(Qt.point(x1 - tr, top), Qt.point(x1, top + tr),
         Qt.point(x1, y1 - br), Qt.point(x1 - br, y1),
         Qt.point(x0 + bl, y1), Qt.point(x0, y1 - bl))
  if (notchLength > 0 && notchDepth > 0) {
    var cy = (y0 + y1) / 2, half = notchLength / 2
    p.push(Qt.point(x0, cy + half + notchDepth), Qt.point(x0 + notchDepth, cy + half),
           Qt.point(x0 + notchDepth, cy - half), Qt.point(x0, cy - half - notchDepth))
  }
  p.push(Qt.point(x0, y0 + tl), Qt.point(x0 + tl, y0))
  return p
}

// A band of the given thickness along a chord of length w that bows by `sag`
// at its centre (a circular arc; positive bows down). Closed list of points.
function band(w, thickness, sag, step) {
  var s = Math.abs(sag), n = s > 0 ? Math.max(2, Math.ceil(w / step)) : 1
  var r = s > 0 ? (w * w / 4 + s * s) / (2 * s) : 0
  function y(x) {
    if (s === 0) return 0
    var a = Math.sqrt(Math.max(0, r * r - (x - w / 2) * (x - w / 2))) - (r - s)
    return sag > 0 ? a : s - a
  }
  var p = [], i
  for (i = 0; i <= n; i++) p.push(Qt.point(w * i / n, y(w * i / n)))
  for (i = n; i >= 0; i--) p.push(Qt.point(w * i / n, y(w * i / n) + thickness))
  p.push(p[0])
  return p
}

// Small deterministic generator, so decoration is the same on every run.
function rng(seed) {
  var h = 1779033703 ^ seed.length, i
  for (i = 0; i < seed.length; i++) {
    h = Math.imul(h ^ seed.charCodeAt(i), 3432918353)
    h = h << 13 | h >>> 19
  }
  return function() {
    h = Math.imul(h ^ (h >>> 16), 2246822507)
    h = Math.imul(h ^ (h >>> 13), 3266489909)
    h ^= h >>> 16
    return (h >>> 0) / 4294967296
  }
}

// One line of pseudo-text about `chars` long: hex pairs and digit groups only,
// so it never spells a word.
function microLine(next, chars) {
  var hex = "0123456789ABCDEF", out = "", n, i
  while (out.length < chars) {
    if (out.length) out += next() < 0.2 ? "  " : " "
    var kind = next()
    if (kind < 0.15) {
      // A serial: four digits, a dash, a hex digit and two digits.
      for (i = 0; i < 4; i++) out += hex.charAt(Math.floor(next() * 10))
      out += "-" + hex.charAt(10 + Math.floor(next() * 6))
      for (i = 0; i < 2; i++) out += hex.charAt(Math.floor(next() * 10))
    } else if (kind < 0.4) {
      n = 3 + Math.floor(next() * 3)
      for (i = 0; i < n; i++) out += hex.charAt(Math.floor(next() * 10))
    } else {
      out += hex.charAt(Math.floor(next() * 16)) + hex.charAt(Math.floor(next() * 16))
    }
  }
  return out.substring(0, chars)
}

// Bar widths (in line units) for a barcode-like block of `count` bars.
function microBars(next, count) {
  var out = [], i
  for (i = 0; i < count; i++) out.push({ w: 1 + Math.floor(next() * 3), gap: 1 + Math.floor(next() * 2), on: next() > 0.12 })
  return out
}
