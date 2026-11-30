// What a hub tab is: data, drawn by the frame. A tab file (<Name>Tab.qml)
// is a HubTab that sets `rows` and, if it has any, `side`; the frame sets `hub` before
// the tab is shown and draws the rows in the scrolling column.
//
// rows: the column, top to bottom. Each entry is one of
//   { band: "Output" }                                   section band
//   { label, control: "note" }                           a line of text
//   { label, control: "selector", options, get, set }    get() is the index
//   { label, control: "slider", get, set, from, to, step, text }
//   { label, control: "toggle", get, set }
//   { control: "picture", source, activate, span }       a framed picture
//                                                        `span` rows tall; Enter
//                                                        or a click activate()s it
//   { label, control: "field", get, set, placeholder }   a line of text; set(text)
//                                                        as it is typed; the
//                                                        cursor on it gives it the keys
//   { label, control: "stat", text, level }              a reading (NcReadout),
//                                                        level 0..1 draws its bar
//   { label, control: "keys", keys }                     a key binding: chords,
//                                                        each a list of { label }
//                                                        or { icon }
//   { label, control: "item", value, locked, bars, active, actions }
//                                                        a list row (NcListRow,
//                                                        the column's width):
//                                                        value text, lock mark,
//                                                        strength bars 0..4;
//                                                        actions() gives
//                                                        [{ key, label, run }],
//                                                        the first on Enter, the
//                                                        rest on their keys
// get() and set(value) read and write the real state; get() is read in a
// binding, so the control follows changes made elsewhere. options, text,
// level, keys, placeholder (and label) may be functions. Optional on any
// row: enabled() (false dims the row and skips it), shown() (false takes it
// out of the column, for a filter), reset (the value DEFAULTS and F1 set).
// Build the list from structure only (which devices exist), never from
// values, so it is not rebuilt while a value changes; a filter hides rows
// with shown() instead.
//
// side: up to two buttons right of the column, [{ label, key, run }]; the
// key works from the keyboard too.
//
// A tab that is not a column of settings (JOURNAL: a list and a pane) sets
// `body` instead of rows: the frame draws it under the tab strip in place of
// the column, the side buttons and DEFAULTS, gives every key but Esc, 1 and 3
// to `keyHandler(key)` first (true: taken), and puts `hints`
// ([{ key, label, run }]) on the hint bar before Close.
import QtQuick

Item {
  // The frame (Hub.qml): t(key, english) for strings, run(argv), sfx(event),
  // ask(spec, yes, no) for a question (NcConfirm), preview (test rows).
  property var hub: null
  property var rows: []
  property var side: []
  property Component body: null
  property var keyHandler: null
  property var hints: []
  // Anything the tab wants the frame's IPC state to carry (scene checks).
  property var info: ({})

  function t(key, english) {
    return hub ? hub.t(key, english) : english
  }
}
