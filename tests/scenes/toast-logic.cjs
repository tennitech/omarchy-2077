// Unit tests for nc77.toasts' own pure JS (T10): the template choice
// (Templates.js), the stack (Layout.js), and that a body's markup reaches the
// card as the literal characters it is (Store's bodyLine, which the card
// draws as plain text). Run on the host by the toast-info scene:
//   node tests/scenes/toast-logic.cjs
const assert = require('node:assert/strict')
const load = require('./toast-upstream/loader.cjs')
const T = load('Templates'), Layout = load('Layout'), Store = load('Store')

// ------------------------------------------------------------- templates
const pick = (urgency, hints = {}, extra = {}) => T.choose({ urgency, hints, ...extra })

// Critical wins over everything a sender can add.
assert.equal(pick(2), 'critical')
assert.equal(pick(2, { value: 40, category: 'im.received', success: true }), 'critical')
// A value hint is progress, at any other urgency, 0 included.
assert.equal(pick(1, { value: 0 }), 'progress')
assert.equal(pick(0, { value: 62, category: 'transfer.complete' }), 'progress')
assert.equal(pick(1, { value: '80' }), 'progress')
// ...but not a value that is not a number.
assert.equal(pick(1, { value: 'soon' }), 'info')
assert.equal(pick(1, { value: true }), 'info')
assert.equal(T.percentOf({ value: 140 }), 100)
assert.equal(T.percentOf({ value: -3 }), 0)
assert.equal(T.percentOf({ value: 41.6 }), 42)
assert.equal(T.percentOf({}), -1)
// Success needs low urgency and a success mark.
assert.equal(pick(0, { success: true }), 'success')
assert.equal(pick(0, { success: 1 }), 'success')
assert.equal(pick(0, { category: 'transfer.complete' }), 'success')
assert.equal(pick(0, { category: 'x-nc77.success' }), 'success')
assert.equal(pick(1, { success: true }), 'info', 'a normal one stays info')
assert.equal(pick(0, {}), 'info', 'low without the mark stays info')
assert.equal(pick(0, { success: false }), 'info')
// Conversations, by category or by the sender's picture.
for (const c of ['im', 'im.received', 'email.arrived', 'call.incoming', 'IM.RECEIVED'])
  assert.equal(pick(1, { category: c }), 'message', c)
assert.equal(pick(1, { category: 'imaginary' }), 'info', 'a prefix is not a category')
assert.equal(pick(1, {}, { hasImage: true }), 'message')
assert.equal(pick(1, { 'image-path': '/tmp/a.png' }), 'message')
assert.equal(pick(1, { 'image-data': [1] }), 'message')
assert.equal(pick(0, { 'image-path': '/tmp/a.png', success: true }), 'success', 'success before message')
// Everything else, and nothing at all.
assert.equal(pick(1, { category: 'device.added' }), 'info')
assert.equal(T.choose({}), 'info')
assert.equal(T.choose(null), 'info')

// ------------------------------------------------------------- the stack
const rows = n => Array.from({ length: n }, (_, i) => ({ key: 'n' + i, app: 'A' + i, groupKey: 'app:a' }))
const heights = { n0: 80, n1: 60, n2: 100, n3: 70, n4: 90, n5: 50 }
const opts = { gap: 12, max: 4, chipHeight: 28, heightOf: k => heights[k] }

{ // Newest on top, each at its own height, gap apart; one deck per card in screen order.
  const out = Layout.compute(rows(3), opts)
  assert.deepEqual(['n0', 'n1', 'n2'].map(k => out.placements[k].y), [0, 92, 164])
  assert.deepEqual([...out.decks].map(d => d.rows[0].key), ['n0', 'n1', 'n2'])
  assert.ok(Object.values(out.placements).every(p => p.front && !p.hidden && p.opacity === 1 && p.scale === 1))
  assert.equal(out.height, 264)
  assert.equal(out.more, 0)
}

{ // Four drawn, then the chip counts the rest; the rest wait where the last one is.
  const out = Layout.compute(rows(6), opts)
  assert.deepEqual(['n0', 'n1', 'n2', 'n3'].map(k => out.placements[k].hidden), [false, false, false, false])
  assert.deepEqual(['n4', 'n5'].map(k => out.placements[k].hidden), [true, true])
  assert.equal(out.placements.n4.y, out.placements.n3.y)
  assert.equal(out.placements.n4.opacity, 0)
  assert.equal(out.more, 2)
  assert.equal(out.moreY, 80 + 60 + 100 + 70 + 4 * 12)
  assert.equal(out.height, out.moreY + 28)
  // Upstream's z order: newer above.
  assert.ok(out.placements.n0.z > out.placements.n1.z)
}

{ // Nothing, and a card nobody measured yet.
  const none = Layout.compute([], opts)
  assert.deepEqual([none.decks.length, Object.keys(none.placements).length, none.height, none.more, none.moreY], [0, 0, 0, 0, 0])
  const out = Layout.compute([{ key: 'x' }], { gap: 12 })
  assert.equal(out.placements.x.height, 76)
  assert.equal(Layout.groupKeyFor({ app: 'Signal' }), 'Signal')
}

// ------------------------------------------------- markup is shown literally
{
  const n = { id: 1, appName: 'Fixture', summary: '<b>Head</b>',
              body: '<b>bold</b> <img src="x"> &amp; <a href="javascript:alert(1)">link</a> <script>x()</script>',
              urgency: 1, hints: {} }
  const row = Store.snapshot(n, 'k', { Normal: 1 })
  // The card draws bodyLine and the summary, both as plain text.
  assert.equal(row.bodyLine, 'bold <img src="x"> & link <script>x()</script>')
  assert.equal(row.summary, '<b>Head</b>', 'a summary is never markup')
  assert.ok(!/javascript:/.test(row.bodyLine))
}

console.log('toast logic: passed')
