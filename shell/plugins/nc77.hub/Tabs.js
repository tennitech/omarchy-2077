.pragma library
// The hub's tabs, in the order the strip shows them. A tab is one file,
// <Name>Tab.qml (a HubTab: rows as data, side buttons), and one line here;
// nothing else changes. `id` is the public name a caller opens the hub on
// (omarchy-shell shell summon nc77.hub '{"tab":"sound"}', ADR-007); an id
// that is not listed opens the first tab. `title` is the English label, also
// the fallback for the translation key "tab.<id>".
//
// The tabs T08 and T09 build are listed already, on the stub tab, so the
// strip is complete; their tasks replace the file name.
var list = [
  { id: "sound", title: "Sound", file: "SoundTab.qml" },
  { id: "network", title: "Network", file: "NetworkTab.qml" },
  { id: "display", title: "Display", file: "DisplayTab.qml" },
  { id: "graphics", title: "Graphics", file: "GraphicsTab.qml" },
  { id: "power", title: "Power", file: "PowerTab.qml" },
  { id: "interface", title: "Interface", file: "InterfaceTab.qml" },
  { id: "keybindings", title: "Key Bindings", file: "KeyBindingsTab.qml" },
  { id: "journal", title: "Journal", file: "JournalTab.qml" }
]
