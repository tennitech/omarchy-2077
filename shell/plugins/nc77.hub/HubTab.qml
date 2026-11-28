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
// get() and set(value) read and write the real state; get() is read in a
// binding, so the control follows changes made elsewhere. options and text
// (and label) may be functions. Optional on any control: enabled() (false dims the row
// and skips it), reset (the value DEFAULTS and F1 set). Build the list from
// structure only (which devices exist), never from values, so it is not
// rebuilt while a value changes.
//
// side: up to two buttons right of the column, [{ label, key, run }]; the
// key works from the keyboard too.
import QtQuick

Item {
  // The frame (Hub.qml): t(key, english) for strings, run(argv), sfx(event).
  property var hub: null
  property var rows: []
  property var side: []
  // Anything the tab wants the frame's IPC state to carry (scene checks).
  property var info: ({})

  function t(key, english) {
    return hub ? hub.t(key, english) : english
  }
}
