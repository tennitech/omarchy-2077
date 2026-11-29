// Which of the game's HUD messages a notification is drawn as (T10,
// docs/SURFACES.md S08). A pure function of what the sender said: urgency,
// the freedesktop category, and hints. Unit-tested by
// tests/scenes/toast-logic.cjs (run by the toast-info scene).
//
//   critical  urgency critical: the red ATTENTION card; it waits for you.
//   progress  a "value" hint (0..100): the bar with its percent.
//   success   low urgency with a success mark (the "success" hint, or a
//             category that reports something finished): the cyan banner.
//   message   a conversation (im.*, email.*, call.*), or a sender's picture
//             (image-path / image-data): portrait, sender, body.
//   info      everything else: icon box, gold category, the title.
.pragma library

var CRITICAL = 2
var LOW = 0

var MESSAGE = /^(im|email|call|x-nc77\.message)(\.|$)/
var SUCCESS = ["transfer.complete", "x-omarchy.success", "x-nc77.success"]

function truthy(v) {
  return v === true || v === 1 || v === "1" || v === "true"
}

// The "value" hint as a whole percent, or -1 when there is none.
function percentOf(hints) {
  var v = hints ? hints.value : undefined
  if (v === undefined || v === null || v === "" || typeof v === "boolean") return -1
  var n = Number(v)
  if (!isFinite(n)) return -1
  return Math.max(0, Math.min(100, Math.round(n)))
}

function categoryOf(n) {
  var hints = (n && n.hints) || {}
  return String((n && n.category) || hints.category || "").toLowerCase()
}

function isSuccess(n) {
  var hints = (n && n.hints) || {}
  return truthy(hints.success) || truthy(hints["x-nc77-success"]) || SUCCESS.indexOf(categoryOf(n)) >= 0
}

function hasPicture(n) {
  var hints = (n && n.hints) || {}
  return !!(n && n.hasImage) || !!hints["image-path"] || !!hints["image_path"] ||
         !!hints["image-data"] || !!hints["image_data"]
}

// n: { urgency, category, hints, hasImage }. Returns the template's name.
function choose(n) {
  var urgency = Number(n && n.urgency)
  if (urgency === CRITICAL) return "critical"
  if (percentOf((n && n.hints) || {}) >= 0) return "progress"
  if (urgency === LOW && isSuccess(n)) return "success"
  if (MESSAGE.test(categoryOf(n)) || hasPicture(n)) return "message"
  return "info"
}

if (typeof module !== "undefined") {
  module.exports = { choose: choose, percentOf: percentOf, isSuccess: isSuccess, categoryOf: categoryOf }
}
