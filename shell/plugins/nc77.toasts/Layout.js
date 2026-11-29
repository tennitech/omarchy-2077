// Where every card sits: rows in, placements out (nc77: the stack layout is
// ours, ADR-003). Upstream collapses each app's cards into a deck; the game
// stacks its HUD messages one under another. So: newest on top, every card at
// its own height, `gap` apart, at most `max` drawn, and the rest counted by
// the "+N" chip under the last one drawn. The interface Service.qml reads is
// upstream's: groupKeyFor(row), and compute(rows, opts) giving decks (here
// one per card, in screen order, so the keyboard walks the cards top to
// bottom), placements and the height the stack takes, plus `more` (cards not
// drawn) and `moreY` (top of the chip).
.pragma library

var MAX = 4             // cards drawn before the chip counts the rest

function groupKeyFor(row) {
  return String(row.groupKey || row.source || row.app || "?")
}

// Rows are newest-first. opts: gap, max, heightOf(key), chipHeight.
function compute(rows, opts) {
  var gap = opts.gap === undefined ? 12 : opts.gap
  var max = opts.max || MAX
  var chip = opts.chipHeight || 0
  var heightOf = opts.heightOf || function() { return 76 }
  var decks = []
  var placements = {}
  var y = 0
  var last = 0

  for (var i = 0; i < rows.length; i++) {
    var row = rows[i]
    var tall = heightOf(row.key)
    var drawn = i < max
    decks.push({ key: groupKeyFor(row), rows: [row] })
    // A card past the limit waits, unseen, where the last drawn one is, so
    // it does not fly in from the top when one above it goes.
    placements[row.key] = {
      y: drawn ? y : last, height: tall, scale: 1, opacity: drawn ? 1 : 0,
      z: 1000 - i, front: true, hidden: !drawn, index: i
    }
    if (drawn) {
      last = y
      y += tall + gap
    }
  }

  var more = Math.max(0, rows.length - max)
  var total = Math.max(0, y - gap)
  var moreY = rows.length ? y : 0
  if (more > 0 && chip > 0) total = moreY + chip

  return { decks: decks, placements: placements, height: total, more: more, moreY: moreY }
}
