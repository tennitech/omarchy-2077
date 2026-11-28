// A tab whose screen is not built yet: one band and one line. Listed in
// Tabs.js for the tabs a later task fills in.
import QtQuick
import ".."

Tab {
  rows: [
    { band: t("stub.band", "Not available yet") },
    { label: t("stub.note", "This page arrives with a later update."), control: "note" }
  ]
}
