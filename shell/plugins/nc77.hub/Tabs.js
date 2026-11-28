.pragma library
// The hub's tabs, in the order the strip shows them. A tab is one file in
// tabs/ (a Tab: rows as data, side buttons) and one line here; nothing else
// changes. `id` is the public name a caller opens the hub on
// (omarchy-shell shell summon nc77.hub '{"tab":"sound"}', ADR-007); an id
// that is not listed opens the first tab. `title` is the English label, also
// the fallback for the translation key "tab.<id>".
//
// The tabs T08 and T09 build are listed already, on the stub tab, so the
// strip is complete; their tasks replace the file name.
var list = [
  { id: "sound", title: "Sound", file: "tabs/Sound.qml" },
  { id: "network", title: "Network", file: "tabs/Stub.qml" },
  { id: "display", title: "Display", file: "tabs/Stub.qml" },
  { id: "graphics", title: "Graphics", file: "tabs/Graphics.qml" },
  { id: "power", title: "Power", file: "tabs/Stub.qml" },
  { id: "interface", title: "Interface", file: "tabs/Stub.qml" },
  { id: "keybindings", title: "Key Bindings", file: "tabs/Stub.qml" },
  { id: "journal", title: "Journal", file: "tabs/Stub.qml" }
]
