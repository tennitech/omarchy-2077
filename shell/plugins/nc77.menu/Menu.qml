// Omarchy 2077 menu (docs/SURFACES.md S04, S05): a clone of upstream's
// omarchy.menu (ADR-002). The registry routes the omarchy.menu id here while
// this plugin is enabled, so Super+Space, `omarchy menu ...`, user extensions
// and omarchy-menu-select all land in this file.
//
// The model, guards, providers, select/input modes and IPC are upstream's
// shell/plugins/menu/Menu.qml at compat/pin, kept statement for statement
// down to the "nc77: the view" marker, with three kinds of edit: loops
// declare their counters with let and functions that return a value say so
// (": var"), which tools/check's qmllint needs (it exits without a word on
// upstream's form), and the keybindings records command (marked "nc77:").
// MenuModel.js is byte-identical, BarWidget.qml all but one line.
// Only the view under the marker is ours.
pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "MenuModel.js" as MenuModel
import "kit"

Item {
  id: root

  // Injected by omarchy-shell when this plugin is summoned.
  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var shell: null
  property var manifest: null

  // Plugin lifecycle hooks. The host calls open(payloadJson) after
  // `omarchy-shell shell summon omarchy.menu ...` and close() when hidden.
  property string pendingInitialMenu: "root"

  function open(payloadJson) {
    var payload = ({})
    try { payload = JSON.parse(payloadJson || "{}") } catch (e) { payload = ({}) }

    if (payload.fontFamily) root.fontFamily = payload.fontFamily
    // A shell that started mid-update may never have read the shipped menu
    // whole; reading it again here keeps the menu from opening empty.
    if (root.defaultMenuItems.length === 0) defaultMenuFile.reload()

    if (payload.mode === "keybindings") {
      root.openKeybindings()
    } else if (payload.mode === "select" || payload.mode === "input") {
      root.openDmenu(payload)
    } else {
      root.openRoute(payload.initialMenu || payload.menu || "root")
    }
  }

  function close() {
    root.cancel()
  }

  function refresh(): var {
    defaultMenuFile.reload()
    userMenuFile.reload()
    languageFile.reload()
    menuCatalogFile.reload()
    root.refreshKeybindings()
    return "ok"
  }

  function ping(): var { return "ok" }

  // Upstream reads these groups member by member. They are QtObject-typed, so
  // the linter cannot see their members; read through a var and the lookups
  // are the same at run time and lint clean.
  readonly property var upFont: Style.font
  readonly property var upSpacing: Style.spacing
  readonly property var upMenu: Commons.Color.menu
  property string fontFamily: root.upFont.menuFamily
  // JSONC menu definitions. The shell parses both at startup and merges
  // the user file on top of the defaults, so the keybind → IPC → visible
  // path doesn't have to shell out to bash + jq on every open.
  property string defaultMenuPath: omarchyPath + "/default/omarchy/omarchy-menu.jsonc"
  property string userMenuPath: Quickshell.env("HOME") + "/.config/omarchy/extensions/omarchy-menu.jsonc"
  // Display language for the shipped rows. The code lives in
  // ~/.config/omarchy/language (omarchy-language owns it); a missing file
  // means English. The catalog at default/i18n/<code>/menu.json is applied
  // to the default items before the user extension merges on top, so a
  // user's own rows and retitles always win.
  property string language: "en"
  property var menuCatalog: ({})
  readonly property string languagePath: Quickshell.env("OMARCHY_LANGUAGE_FILE") || ((Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/omarchy/language")
  property var defaultMenuItems: []
  property var userMenuItems: []
  // Whether each file has answered once, loaded or (the user's) missing. At
  // startup both arrive separately, and evaluating guards for the first alone
  // would run the whole batch twice; an open before then evaluates anyway.
  property bool defaultMenuSettled: false
  property bool userMenuSettled: false
  property bool opened: false
  property string mode: "menu"
  readonly property bool dmenuActive: mode === "select" || mode === "input" || mode === "keybindings"
  property string dmenuPrompt: ""
  property var dmenuOptions: []
  property string keybindingsRaw: ""
  property var keybindingsEntries: []
  property var keybindingsOptions: []
  property bool keybindingsLoaded: false
  property bool keybindingsRefreshPending: false
  property var displayRows: []
  property bool dmenuMultiple: false
  property var dmenuSelected: []
  // What the last confirmed change applied; a failed change returns the checks here.
  property var dmenuSaved: []
  property string dmenuChangeKey: ""
  property var dmenuOnChange: []
  property string selectionFile: ""
  property string doneFile: ""
  property int dmenuWidth: 300
  property int dmenuMaxHeight: 0
  property bool requestActive: false
  property bool rowsLoaded: false
  property string activeMenu: "root"
  property string filterText: ""
  // Resets of filterText reach the search line; its edits come back through setFilter.
  onFilterTextChanged: if (filterInput.text !== filterText) filterInput.text = filterText
  property int selectedIndex: 0
  property bool cursorActive: false
  // Rows with a `alt:` stand-in show and run it while this holds.
  property bool altHeld: false
  property int requestSerial: 0
  property int applySerial: 0
  property var items: ({})
  property var itemOrder: []
  property var navStack: []
  property var providersLoaded: ({})
  property var providerQueue: []
  property int providerRevision: 0

  // Shared application engine (entries, hidden filters, icons, launch,
  // removal), owned by the shell and also used by the standalone launcher.
  readonly property var appLibrary: root.shell ? root.shell.appLibrary : null
  property bool deleteConfirmOpen: false
  property var deleteTarget: null
  onOpenedChanged: if (!opened) { deleteConfirmOpen = false; deleteTarget = null }
  // Bound to the central [menu] section in shell.toml via Commons.Color.qml.
  // Each color already includes its alpha companion (composed in the
  // singleton), so consumers can drop them straight into a Rectangle.
  property color background: root.upMenu.background
  property color foreground: root.upMenu.text
  property color border: root.upMenu.border
  property var borderSpec: Border.surfaceSpec("menu", "border", border, Math.max(1, Style.space(2)))
  property color scrim: root.upMenu.scrim
  property color selectedBackground: root.upMenu.selectedBackground
  property color selectedText: root.upMenu.selectedText
  property color selectedBorder: root.upMenu.selectedBorder
  property var selectedBorderSpec: Border.surfaceSpec("menu", "selected-border", selectedBorder, 0)
  readonly property real rowReservedBorderLeft: Border.left(selectedBorderSpec)
  readonly property real rowReservedBorderRight: Border.right(selectedBorderSpec)
  readonly property int cornerRadius: Style.cornerRadius
  property int contentMargin: root.upSpacing.panelPadding
  property int headerHeight: Math.max(Style.space(34), root.upFont.title + root.upSpacing.controlPaddingY * 2)
  property int contentSpacing: root.upSpacing.md
  property int baseRowHeight: Math.max(Style.space(50), root.upFont.body + root.upSpacing.rowPaddingX * 2)
  property int detailRowHeight: Math.max(Style.space(58), root.upFont.body + root.upFont.caption + root.upSpacing.rowPaddingX * 2)
  // How much of the first hidden row stays visible at the fold — enough to
  // read as a cut-off row rather than a bottom border.
  property int rowPeek: Math.round(baseRowHeight * 0.55)
  property int rowSpacing: root.upSpacing.xs
  property int dividerHeight: Style.space(17)
  property bool searchDivider: false
  property int layoutSerial: 0
  property int cardWidth: Math.min(root.dmenuActive ? Style.space(root.dmenuWidth) : ((root.activeMenu === "trigger.capture.screenrecord" || root.activeMenu === "appearance.font" || root.activeMenu === "update.kernel") ? Style.space(520) : Style.space(300)), panel.width - Style.gapsOut * 2)
  property int visibleRowsHeight: root.dmenuActive ? dmenuRowListHeight(layoutSerial, filterText) : rowListHeight(layoutSerial, filterText, searchDivider)
  property int cardHeight: root.dmenuActive
    ? Math.min(contentMargin * 2 + headerHeight + (mode === "input" ? 0 : contentSpacing + visibleRowsHeight), panel.height - Style.gapsOut * 2)
    : Math.min(contentMargin * 2 + headerHeight + contentSpacing + visibleRowsHeight, panel.height - Style.gapsOut * 2)

  function finishRequest(selection) {
    if (!root.requestActive || !root.doneFile) {
      root.opened = false
      return
    }

    var activeSelectionFile = root.selectionFile
    var activeDoneFile = root.doneFile
    root.requestActive = false
    root.selectionFile = ""
    root.doneFile = ""

    if (selection === null || selection === undefined) {
      resultProc.command = ["bash", "-c", ": > " + Util.shellQuote(activeDoneFile)]
    } else {
      resultProc.command = ["bash", "-c", "printf '%s\\n' " + Util.shellQuote(selection) + " > " + Util.shellQuote(activeSelectionFile) + "; : > " + Util.shellQuote(activeDoneFile)]
    }
    resultProc.running = true
  }

  function runAction(action) {
    var command = String(action || "")
    if (!command) return

    var summon = MenuModel.summonAction(command)
    if (summon) {
      if (summon.id === "omarchy.menu") {
        root.open(summon.payload)
        return
      }
      if (root.shell && root.shell.summon(summon.id, summon.payload)) return
    }

    Util.execDetached(command)
  }

  // Menu rows only surface their detail while a search is narrowing them;
  // dmenu rows carry caller-supplied subtext that must always be visible.
  function rowHeightForDetail(detail): var {
    return (root.filterText || root.dmenuActive) && detail ? root.detailRowHeight : root.baseRowHeight
  }

  // Height the card can devote to rows before running off the screen — or
  // past the frozen top edge once a search has pinned the card in place.
  // Uses panel.cardTop rather than effectiveCardTop: the centered top is
  // derived from the card height, which this value feeds.
  function availableRowsHeight(): var {
    var top = panel.cardTop >= 0 ? panel.cardTop : Style.gapsOut
    var available = panel.height - top - Style.gapsOut - root.contentMargin * 2 - root.headerHeight - root.contentSpacing
    // The starting menu sets the ceiling along with the offset: drilling into
    // a longer submenu scrolls behind the fold instead of growing the card.
    if (panel.maxRowsHeight >= 0) available = Math.min(available, panel.maxRowsHeight)
    // A card that swallows the whole screen reads as a page, not a menu.
    return Math.min(available, Math.round(panel.height * 0.7))
  }

  // When every row fits, the list gets its full height. When they don't,
  // the card must end mid-row: a clipped row is what tells the eye there is
  // more below the fold, so never come out even on a row boundary.
  function foldedListHeight(totals, available): var {
    var count = totals.length
    if (count === 0) return root.baseRowHeight
    if (totals[count - 1] <= available) return totals[count - 1]

    var peek = root.rowPeek
    var full = 0
    while (full < count && totals[full] <= available) full++
    while (full > 1 && totals[full - 1] + root.rowSpacing + peek > available) full--
    if (full < 1) return Math.max(available, root.baseRowHeight)

    return totals[full - 1] + root.rowSpacing + peek
  }

  function rowListHeight(_serial, _filter, _divider): var {
    var rows = root.displayRows
    if (rows.length === 0) return root.baseRowHeight

    var totals = []
    var total = 0
    var previousSection = ""

    for (let i = 0; i < rows.length; i++) {
      let row = rows[i]
      if (i > 0) total += root.rowSpacing
      if (row.section === "drilldown" && previousSection !== "drilldown") total += root.dividerHeight
      total += root.rowHeightForDetail(row.detail)
      previousSection = row.section
      totals.push(total)
    }

    return foldedListHeight(totals, availableRowsHeight())
  }

  function dmenuRowListHeight(_serial, _filter): var {
    if (root.mode === "input") return 0
    var rows = root.displayRows
    if (rows.length === 0) return root.baseRowHeight

    var available = availableRowsHeight()
    if (root.dmenuMaxHeight > 0) available = Math.min(available, Style.space(root.dmenuMaxHeight))

    var totals = []
    var total = 0
    for (let i = 0; i < rows.length; i++) {
      if (i > 0) total += root.rowSpacing
      total += root.rowHeightForDetail(rows[i].detail)
      totals.push(total)
    }

    return foldedListHeight(totals, available)
  }

  function item(id): var {
    return root.items[id] || null
  }

  // ------------------------------------------------------------------
  // JSONC → normalized item array. Mirrors the bash bin's jq pipeline so
  // the on-disk authoring format stays untouched.
  // ------------------------------------------------------------------

  function stripJsonc(raw): var {
    return MenuModel.stripJsonc(raw)
  }

  function normalizeAliases(value): var {
    return MenuModel.normalizeAliases(value)
  }

  function normalizeItem(id, raw): var {
    return MenuModel.normalizeItem(id, raw)
  }

  function parseMenuJsonc(raw): var {
    return MenuModel.parseMenuJsonc(raw)
  }

  function parseCatalog(raw): var {
    try {
      let parsed = JSON.parse(raw || "{}")
      return (parsed && typeof parsed === "object" && !Array.isArray(parsed)) ? parsed : ({})
    } catch (e) {
      return ({})
    }
  }

  function setLanguage(raw) {
    var code = String(raw || "").trim()
    if (!/^[a-z]{2,3}(-[A-Za-z]{2})?$/.test(code)) code = "en"
    if (root.language === code) return
    root.language = code
    menuCatalogFile.reload()
    keybindingsPreloadTimer.stop()
    keybindingsRefreshTimer.restart()
  }

  // Merge defaults + user extension. Later entries override earlier ones
  // on a per-key basis (so the user can tweak label/icon/action without
  // re-declaring the whole row).
  // Catalog-only rebuilds pass skipGuards: retitling rows cannot change any
  // when/checked answer, so re-running the guard batch would be pure waste.
  function rebuildItemsFromSources(skipGuards) {
    var translatedDefaults = MenuModel.applyTranslations(root.defaultMenuItems, root.menuCatalog)
    // The root row is injected by the merge (it has no JSONC entry), so its
    // "Go" label comes from the catalog's root entry; the merge only uses
    // it for the injected row, never over a user-supplied heading.
    var rootCatalog = root.menuCatalog.root
    var mergedMenu = MenuModel.mergeMenuSources(translatedDefaults, root.userMenuItems, rootCatalog && rootCatalog.label)
    root.providerRevision += 1
    root.providersLoaded = ({})
    root.providerQueue = []
    root.items = mergedMenu.items
    root.itemOrder = mergedMenu.itemOrder
    root.rowsLoaded = true
    if (!skipGuards && root.defaultMenuSettled && root.userMenuSettled) root.evaluateGuards()
    if (root.opened) {
      root.rebuildDisplay()
      if (!root.dmenuActive) {
        if (root.filterText.trim()) root.loadProvidersForSearch()
        else root.loadProviderForMenu(root.activeMenu)
      }
    }
  }

  // Each known provider is a tiny bash one-liner that enumerates a list and
  // emits one tab-delimited row per item: `label\tvalue\tcurrent`. The shell
  // turns those into menu items children of `menuId`. A `volatile` provider
  // re-runs every time its submenu is entered, so a font installed since the
  // shell started shows up without restarting it.
  readonly property var providers: ({
    "fonts": {
      script: "current=$(omarchy-font-current 2>/dev/null); omarchy-font-list 2>/dev/null | while read -r f; do [[ -z $f ]] && continue; printf '%s\\t%s\\t%s\\n' \"$f\" \"$f\" \"$current\"; done",
      icon: "",
      volatile: true,
      actionFor: function(value) { return "omarchy-font-set " + Util.shellQuote(value) }
    },
    "power-profiles": {
      script: "current=$(powerprofilesctl get 2>/dev/null); omarchy-powerprofiles-list 2>/dev/null | while read -r p; do [[ -z $p ]] && continue; printf '%s\\t%s\\t%s\\n' \"$p\" \"$p\" \"$current\"; done",
      icon: "\udb81\udc0b",
      // Profile names are powerprofilesctl ids; only the label is translated,
      // and the id stays searchable through searchTerms.
      labelFor: function(value) {
        if (value === "power-saver") return Commons.I18n.t("menu.powerProfilePowerSaver")
        if (value === "balanced") return Commons.I18n.t("menu.powerProfileBalanced")
        if (value === "performance") return Commons.I18n.t("menu.powerProfilePerformance")
        return value
      },
      actionFor: function(value) { return "omarchy-powerprofiles-set autodetect " + Util.shellQuote(value) }
    },
    // Kernel names are package names, the same in every language.
    "kernels": {
      script: "current=$(omarchy-kernel get 2>/dev/null); omarchy-kernel list 2>/dev/null | while read -r k; do [[ -z $k ]] && continue; printf '%s\\t%s\\t%s\\n' \"$k\" \"$k\" \"$current\"; done",
      icon: "\uf17c",
      volatile: true,
      actionFor: function(value) { return "omarchy-kernel set " + Util.shellQuote(value) }
    },
    // Rows carry a fourth field (the English name) so searching "danish"
    // finds the row labeled with its native name; mergeProviderRows turns
    // it into an alias.
    "languages": {
      script: "current=$(omarchy-language 2>/dev/null); omarchy-language list 2>/dev/null | while IFS=$'\\t' read -r name code english; do [[ -z $code ]] && continue; printf '%s\\t%s\\t%s\\t%s\\n' \"$name\" \"$code\" \"$current\" \"$english\"; done",
      icon: "\uf1ab",
      volatile: true,
      actionFor: function(value) { return "omarchy-language " + Util.shellQuote(value) }
    }
  })

  function slugify(value): var {
    return MenuModel.slugify(value)
  }

  // The apps provider is QML-native: rows come from the shared AppLibrary
  // (DesktopEntries) instead of a bash enumeration, so they carry image
  // icons, launch feedback, and uninstall support like the launcher.
  function mergeAppRows() {
    if (!root.appLibrary) return

    var rows = root.appLibrary.sortedEntries("")
    var appRows = []
    for (let j = 0; j < rows.length; j++) {
      let entry = rows[j].entry
      let appId = String(entry.id || "")
      if (!appId) continue
      let subtext = root.appLibrary.entrySubtext(entry)
      let aliases = subtext ? [subtext] : []
      try {
        if (entry.keywords && typeof entry.keywords.join === "function") aliases = aliases.concat(entry.keywords)
      } catch (e) { }
      appRows.push({
        id: "apps." + appId,
        parent: "apps",
        kind: "app",
        icon: "",
        appIcon: String(entry.icon || ""),
        appId: appId,
        label: root.appLibrary.entryName(entry),
        title: "",
        target: "",
        description: subtext,
        action: "",
        provider: "",
        aliases: aliases,
        searchTerms: [],
        when: "",
        checked: "",
        disabled: "",
        order: 0
      })
    }

    var merged = MenuModel.mergeAppRows(root.items, root.itemOrder, appRows)
    root.items = merged.items
    root.itemOrder = merged.itemOrder
    if (root.opened) root.rebuildDisplay()
  }

  function startProviderForMenu(id) {
    var entry = root.item(id)
    if (!entry || !entry.provider || root.providersLoaded[id]) return
    if (entry.provider === "apps") {
      root.providersLoaded[id] = true
      root.mergeAppRows()
      return
    }
    var spec = root.providers[entry.provider]
    if (!spec) return

    root.providersLoaded[id] = true
    providerProc.menuId = id
    providerProc.providerKey = entry.provider
    providerProc.revision = root.providerRevision
    providerProc.collected = ""
    providerProc.command = ["bash", "-lc", spec.script]
    providerProc.running = true
  }

  function mergeProviderRows(rows, menuId, providerKey) {
    var spec = root.providers[providerKey]
    if (!spec) return
    var lines = String(rows || "").split("\n")
    var providerRows = []
    var takenIds = ({})
    for (let i = 0; i < lines.length; i++) {
      let line = lines[i].trim()
      if (!line) continue
      let parts = line.split("\t")
      let rawLabel = parts[0] || ""
      let label = spec.labelFor ? spec.labelFor(rawLabel) : rawLabel
      let value = parts[1] || parts[0] || ""
      let current = parts[2] || ""
      if (!label) continue
      // Distinct values can slugify alike — Fira Code and Fira-Code both give
      // fira-code — and a repeated id is dropped, which would silently lose a
      // row from the list. Nudge it until it is the row's own.
      let rowId = menuId + "." + root.slugify(value)
      while (takenIds[rowId]) rowId += "-"
      takenIds[rowId] = true

      providerRows.push({
        id: rowId,
        parent: menuId,
        kind: "action",
        icon: (value === current) ? "✓" : (spec.icon || ""),
        label: label,
        title: "",
        target: "",
        description: "",
        action: spec.actionFor(value),
        provider: "",
        aliases: [],
        searchTerms: (parts[3] ? [parts[3]] : []).concat(label !== rawLabel ? [rawLabel] : []),
        when: "",
        checked: "",
        disabled: "",
        order: 0
      })
    }
    var merged = MenuModel.swapProviderRows(root.items, root.itemOrder, menuId, providerRows)
    root.items = merged.items
    root.itemOrder = merged.itemOrder
    if (root.opened) root.rebuildDisplay()
  }

  function startNextProvider() {
    if (providerProc.running) return

    while (root.providerQueue.length > 0) {
      let id = root.providerQueue.shift()
      let entry = root.item(id)
      if (!entry || !entry.provider || root.providersLoaded[id]) continue

      root.startProviderForMenu(id)
      return
    }
  }

  // Entering a submenu is the one moment a volatile list is worth paying for
  // again: it may have been reshaped by the last pick from it. Search doesn't
  // invalidate, or every keystroke would restart the same enumeration.
  function invalidateVolatileProvider(id) {
    var entry = root.item(id)
    var spec = entry && entry.provider ? root.providers[entry.provider] : null
    if (spec && spec.volatile) root.providersLoaded[id] = false
  }

  function loadProviderForMenu(id) {
    var entry = root.item(id)
    if (!entry || !entry.provider || root.providersLoaded[id]) return

    // Native providers don't touch providerProc, so they never need to queue.
    if (entry.provider === "apps") {
      root.startProviderForMenu(id)
      return
    }

    if (providerProc.running) {
      if (root.providerQueue.indexOf(id) < 0) root.providerQueue = root.providerQueue.concat([id])
      return
    }

    root.startProviderForMenu(id)
  }

  function loadProvidersForSearch() {
    var active = root.item(root.activeMenu) ? root.activeMenu : "root"

    for (let i = 0; i < root.itemOrder.length; i++) {
      let entry = root.item(root.itemOrder[i])
      if (!entry || !entry.provider || root.providersLoaded[entry.id]) continue
      if (active !== "root" && entry.id !== active && !root.isDescendantOf(entry.id, active)) continue

      root.loadProviderForMenu(entry.id)
    }
  }

  function depthFor(id): var {
    return MenuModel.depthFor(root.items, id)
  }

  function pathFor(id): var {
    return MenuModel.pathFor(root.items, id)
  }

  function parentPathFor(id): var {
    return MenuModel.parentPathFor(root.items, id)
  }

  function isDescendantOf(id, ancestorId): var {
    return MenuModel.isDescendantOf(root.items, id, ancestorId)
  }

  function childCount(id): var {
    return MenuModel.childCount(root.items, root.itemOrder, id)
  }

  // Guarded items are hidden when their `when:` evaluates false. Static
  // submenus are also hidden when none of their descendants are visible;
  // provider-backed menus stay visible because their rows load on demand.
  function isVisible(entry): var {
    return MenuModel.isVisible(root.items, root.itemOrder, root.whenResults, entry)
  }

  // Label with the ✓ marker baked in when `checked:` or `disabled:` evaluated
  // truthy.
  function labelFor(entry): var {
    return MenuModel.labelFor(entry, root.checkedResults, root.disabledResults)
  }

  function searchableToken(value): var {
    return MenuModel.searchableToken(value)
  }

  function leafIdFor(id): var {
    return MenuModel.leafIdFor(id)
  }

  function nameSearchText(entry): var {
    return MenuModel.nameSearchText(entry)
  }

  function termInSearchWords(term, text): var {
    return MenuModel.termInSearchWords(term, text)
  }

  function descriptionTextMatches(query, text): var {
    return MenuModel.descriptionTextMatches(query, text)
  }

  // Rows whose `disabled:` evaluated truthy stay listed but dimmed, and the
  // cursor steps over them.
  function isDisabled(entry): var {
    return MenuModel.isDisabled(root.disabledResults, entry)
  }

  // A disabled row earns its place in the submenu it belongs to, where the
  // list around it is the point. Search is a list of what you can do, so it
  // leaves them out.
  function matchesQuery(entry, query): var {
    return MenuModel.matchesQuery(entry, query, root.isVisible(entry) && !root.isDisabled(entry))
  }

  function searchScore(entry, query): var {
    return MenuModel.searchScore(root.items, entry, query)
  }

  function displayRow(entry, detail, score, section): var {
    return MenuModel.displayRow(root.items, root.itemOrder, root.checkedResults, root.disabledResults, entry, detail, score, section)
  }

  function rowSelectable(index): var {
    if (index < 0 || index >= displayModel.count) return false
    return !displayModel.get(index).disabled
  }

  // First selectable row at or past `from`, continuing in the direction of
  // travel and wrapping. -1 when every row is disabled, which leaves the menu
  // with no cursor at all rather than one parked on a row Enter won't run.
  function nextSelectable(from, direction): var {
    var count = displayModel.count
    if (count === 0) return -1

    var step = direction < 0 ? -1 : 1
    var index = ((from % count) + count) % count
    for (let i = 0; i < count; i++) {
      if (root.rowSelectable(index)) return index
      index = (index + step + count) % count
    }

    return -1
  }

  // Park the cursor on a selectable row after the rows underneath it changed.
  // A menu with nothing selectable in it -- every app in it already installed
  // -- shows no cursor at all, and grows one the moment a row can take it.
  function settleCursor() {
    var target = root.nextSelectable(root.selectedIndex, 1)
    root.selectedIndex = target >= 0 ? target : 0
    root.cursorActive = target >= 0
  }

  function rebuildDmenuDisplay() {
    displayModel.clear()
    root.searchDivider = false

    if (root.mode === "input") {
      root.displayRows = []
      layoutSerial += 1
      return
    }

    var rows = []
    if (root.dmenuMultiple && root.dmenuOnChange.length === 0) {
      rows.push({
        itemId: "dmenu.apply", disabled: false, kind: "dmenu", icon: "", iconFont: "",
        appIcon: "", appId: "", label: Commons.I18n.t("common.apply"), target: "",
        detail: Commons.I18n.tn("menu.selectedCount", root.dmenuSelected.length).arg(Commons.I18n.formatNumber(root.dmenuSelected.length)), path: "", childCount: 0,
        action: "", provider: "", score: -1, section: ""
      })
    }
    var query = root.filterText.trim().toLowerCase()
    for (let i = 0; i < root.dmenuOptions.length; i++) {
      // An option is "<label>", "<glyph>\t<label>", or
      // "<glyph>\t<label>\t<subtext>". The glyph never comes back with the
      // selection; the subtext renders under the label, filters alongside it,
      // and returns with the selection as a stable key for same-named rows.
      let parts = String(root.dmenuOptions[i] || "").split("\t")
      let icon = parts.length > 1 ? parts.shift() : ""
      let label = parts.shift() || ""
      let detail = parts.join("\t")
      if (query && label.toLowerCase().indexOf(query) < 0
          && detail.toLowerCase().indexOf(query) < 0) continue
      rows.push({
        itemId: "dmenu." + i,
        disabled: false,
        kind: "dmenu",
        icon: root.dmenuMultiple ? (root.dmenuSelected.indexOf(MenuModel.dmenuValue(root.dmenuOptions[i])) !== -1 ? "✓" : "○") : icon,
        iconFont: "",
        appIcon: "",
        appId: "",
        label: label,
        target: "",
        detail: detail,
        path: "",
        childCount: 0,
        action: "",
        provider: "",
        score: i,
        section: ""
      })
    }

    root.displayRows = rows
    if (rows.length > 0) displayModel.append(rows)
    layoutSerial += 1

    if (displayModel.count === 0) selectedIndex = 0
    else if (selectedIndex >= displayModel.count) selectedIndex = displayModel.count - 1
    else if (selectedIndex < 0) selectedIndex = 0

    Qt.callLater(function() {
      if (displayModel.count > 0) root.revealCursor()
    })
  }

  function updateDmenuChecks() {
    for (let i = 0; i < displayModel.count; i++) {
      let row = displayModel.get(i)
      if (row.itemId === "dmenu.apply") {
        displayModel.setProperty(i, "detail", Commons.I18n.tn("menu.selectedCount", root.dmenuSelected.length).arg(Commons.I18n.formatNumber(root.dmenuSelected.length)))
      } else if (row.kind === "dmenu") {
        let value = MenuModel.dmenuValue(root.dmenuOptions[Number(row.itemId.substring(6))])
        displayModel.setProperty(i, "icon", root.dmenuSelected.indexOf(value) !== -1 ? "✓" : "○")
      }
    }
  }

  function rebuildDisplay(): var {
    if (root.dmenuActive) {
      root.rebuildDmenuDisplay()
      return
    }

    displayModel.clear()

    if (!root.rowsLoaded) return

    var active = root.item(root.activeMenu) ? root.activeMenu : "root"
    root.activeMenu = active
    var rows = []
    var query = root.filterText.trim()
    root.searchDivider = false

    if (query) {
      let currentRows = []
      let drilldownRows = []

      for (let i = 0; i < root.itemOrder.length; i++) {
        let entry = root.item(root.itemOrder[i])
        if (!entry || entry.id === "root") continue
        if (!root.isDescendantOf(entry.id, active)) continue
        if (!root.matchesQuery(entry, query)) continue

        let detail = root.parentPathFor(entry.id)
        let row = root.displayRow(entry, detail, root.searchScore(entry, query))
        if (entry.parent === active) currentRows.push(row)
        else drilldownRows.push(row)
      }

      let searchSort = function(a, b) {
        if (a.score !== b.score) return a.score - b.score
        return a.path.localeCompare(b.path)
      }

      currentRows.sort(searchSort)
      drilldownRows.sort(searchSort)
      root.searchDivider = currentRows.length > 0 && drilldownRows.length > 0
      if (root.searchDivider) {
        for (let d = 0; d < drilldownRows.length; d++) drilldownRows[d].section = "drilldown"
      }
      rows = currentRows.concat(drilldownRows)
    } else {
      // A Alt stand-in shows in place of its row, never beside it.
      let altVariants = MenuModel.altVariantIds(root.items, root.itemOrder)
      for (let j = 0; j < root.itemOrder.length; j++) {
        let child = root.item(root.itemOrder[j])
        if (!child || child.parent !== active) continue
        if (altVariants[child.id]) continue
        if (!root.isVisible(child)) continue
        rows.push(root.displayRow(child, child.description, child.order))
      }

      // DesktopEntries can reorder its values when an application starts.
      // Keep the Apps menu alphabetical independently of provider refreshes.
      if (active === "apps") {
        rows.sort(function(a, b) {
          var aLabel = String(a.label || "").toLowerCase()
          var bLabel = String(b.label || "").toLowerCase()
          if (aLabel < bLabel) return -1
          if (aLabel > bLabel) return 1
          var aId = String(a.itemId || "")
          var bId = String(b.itemId || "")
          if (aId < bId) return -1
          if (aId > bId) return 1
          return 0
        })
      }
    }

    root.displayRows = rows
    if (rows.length > 0) displayModel.append(rows)
    layoutSerial += 1

    root.settleCursor()

    Qt.callLater(function() {
      if (displayModel.count > 0) root.revealCursor()
    })
  }

  // Contain alone parks the cursor row flush with the viewport edge, hiding
  // the neighbor entirely and losing the fold affordance. Keep the next
  // hidden row peeking past the cursor in the direction of travel.
  function revealCursor() {
    if (displayModel.count === 0) return
    resultList.positionViewAtIndex(root.selectedIndex, ListView.Contain)

    var item = resultList.itemAtIndex(root.selectedIndex)
    if (!item) return

    var reach = root.rowPeek + root.rowSpacing
    if (root.selectedIndex < displayModel.count - 1) {
      let maxY = Math.max(resultList.originY, resultList.originY + resultList.contentHeight - resultList.height)
      let overhang = item.y + item.height + reach - (resultList.contentY + resultList.height)
      if (overhang > 0) resultList.contentY = Math.min(resultList.contentY + overhang, maxY)
    }
    if (root.selectedIndex > 0) {
      let underhang = resultList.contentY - (item.y - reach)
      if (underhang > 0) resultList.contentY = Math.max(resultList.contentY - underhang, resultList.originY)
    }
  }

  function select(delta) {
    if (displayModel.count === 0) return

    root.disarmPointer()
    var from = cursorActive ? selectedIndex + delta : (delta < 0 ? displayModel.count - 1 : 0)
    var target = root.nextSelectable(from, delta)
    if (target < 0) return

    cursorActive = true
    selectedIndex = target
    revealCursor()
  }

  function setFilter(nextFilter) {
    panel.freezeCardTop()
    root.filterText = nextFilter
    root.selectedIndex = 0
    root.cursorActive = root.mode !== "input"
    root.disarmPointer()
    if (!root.dmenuActive && root.filterText.trim()) root.loadProvidersForSearch()
    root.rebuildDisplay()
  }

  function setActiveMenu(id, pushHistory, fromPointer) {
    panel.freezeCardTop()
    if (!root.item(id)) id = "root"
    if (pushHistory && id !== root.activeMenu) root.navStack = root.navStack.concat([root.activeMenu])
    root.activeMenu = id
    root.filterText = ""
    root.selectedIndex = 0
    root.cursorActive = true
    if (fromPointer) pointerGate.allowInitialSample()
    else root.disarmPointer()
    root.rebuildDisplay()
    // A pointer that jumps onto a row and clicks in one event gets no hover on
    // the new row under it, so select that row from the click's own point.
    if (fromPointer && fromPointer.x !== undefined) root.selectUnderPointer(fromPointer)
    root.invalidateVolatileProvider(id)
    root.loadProviderForMenu(id)
  }

  function goBack(): var {
    if (root.activeMenu === "root") return false

    if (root.navStack.length > 0) {
      let previous = root.navStack[root.navStack.length - 1]
      root.navStack = root.navStack.slice(0, root.navStack.length - 1)
      root.setActiveMenu(previous, false)
      return true
    }

    var active = root.item(root.activeMenu)
    root.setActiveMenu((active && active.parent) ? active.parent : "root", false)
    return true
  }

  function activateIndex(index, fromPointer) {
    if (root.deleteConfirmOpen) return
    if (root.dmenuActive) {
      if (root.mode === "input") {
        root.applyDmenuSelection(root.filterText)
        return
      }
      if (index < 0 || index >= displayModel.count) return
      let picked = displayModel.get(index)
      if (root.mode === "keybindings") {
        let kbEntry = root.keybindingsEntries[Number(picked.itemId.substring(6))]
        applySerial = requestSerial
        opened = false
        filterText = ""
        if (kbEntry && kbEntry.dispatcher)
          Util.execArgv(["omarchy-menu-keybindings", "--dispatch", kbEntry.dispatcher, kbEntry.arg])
        return
      }
      if (root.dmenuMultiple) {
        if (picked.itemId === "dmenu.apply") {
          root.applyDmenuSelection(JSON.stringify(MenuModel.dmenuSelections(root.dmenuOptions, root.dmenuSelected)))
        } else {
          let value = MenuModel.dmenuValue(root.dmenuOptions[Number(picked.itemId.substring(6))])
          let selected = MenuModel.toggleDmenuSelection(selectionProc.requestedSelection(), value)
          if (root.dmenuOnChange.length > 0) {
            selectionProc.enqueue(selected)
          } else {
            root.dmenuSelected = selected
            root.updateDmenuChecks()
          }
        }
      } else {
        root.applyDmenuSelection(picked.detail ? picked.label + "\t" + picked.detail : picked.label)
      }
      return
    }

    if (!root.rowSelectable(index)) return

    var row = displayModel.get(index)
    if (row.kind === "menu" || row.kind === "link") {
      root.setActiveMenu(row.target || row.itemId, true, fromPointer)
    } else if (row.kind === "app") {
      let appId = row.appId
      let label = row.label
      applySerial = requestSerial
      opened = false
      filterText = ""
      if (root.appLibrary) root.appLibrary.launch(appId, label)
    } else {
      let variant = root.altHeld ? root.altVariantFor(row.itemId) : null
      if (variant) root.applySelected(variant.id, variant.action)
      else root.applySelected(row.itemId, row.action)
    }
  }

  function altVariantFor(id): var {
    return MenuModel.altVariant(root.items, root.whenResults, root.disabledResults, root.item(id))
  }

  function requestDeleteSelected() {
    if (!root.cursorActive || root.selectedIndex < 0 || root.selectedIndex >= displayModel.count) return
    var row = displayModel.get(root.selectedIndex)
    if (!row || row.kind !== "app") return
    root.deleteTarget = { appId: row.appId, label: row.label }
    deleteConfirm.selectedIndex = 1
    root.deleteConfirmOpen = true
  }

  function cancelDelete() {
    root.deleteConfirmOpen = false
    root.deleteTarget = null
    deleteConfirm.selectedIndex = 1
    root.disarmPointer()
    Qt.callLater(function() { filterInput.forceActiveFocus() })
  }

  function confirmDelete() {
    var target = root.deleteTarget
    root.deleteConfirmOpen = false
    root.deleteTarget = null
    if (!target) return
    // The menu stays open: the app drops out of the list once it is gone, and
    // only an uninstall that needs a terminal closes it.
    deleteConfirm.selectedIndex = 1
    root.disarmPointer()
    Qt.callLater(function() { filterInput.forceActiveFocus() })
    if (root.appLibrary) root.appLibrary.remove(target.appId, target.label)
  }

  function applyDmenuSelection(value) {
    applySerial = requestSerial
    opened = false
    filterText = ""
    root.finishRequest(value)
  }

  function applySelected(id, action) {
    if (!id) { cancel(); return }

    applySerial = requestSerial
    opened = false
    filterText = ""
    root.runAction(action)
  }

  function cancel() {
    if (root.dmenuActive) root.finishRequest(null)
    opened = false
    filterText = ""
    altHeld = false
  }

  function openExistingMenu(initialMenu) {
    altHeld = false
    requestSerial += 1
    mode = "menu"
    requestActive = false
    selectionFile = ""
    doneFile = ""
    activeMenu = root.item(initialMenu) ? initialMenu : "root"
    navStack = []
    filterText = ""
    selectedIndex = 0
    cursorActive = true
    root.disarmPointer()
    root.evaluateGuards()
    opened = true
    rebuildDisplay()
    invalidateVolatileProvider(activeMenu)
    loadProviderForMenu(activeMenu)
    // The shell may start before first-install packages have finished placing
    // their icons. Refresh here even when the desktop entry list did not change.
    if (root.appLibrary) root.appLibrary.refreshIcons()

    Qt.callLater(function() { filterInput.forceActiveFocus() })
  }

  function openDmenu(payload): var {
    requestSerial += 1
    mode = payload.mode === "input" ? "input" : "select"
    dmenuPrompt = String(payload.prompt || (mode === "input" ? Commons.I18n.t("menu.inputPrompt") : Commons.I18n.t("menu.selectPrompt")))
    dmenuOptions = Array.isArray(payload.options) ? payload.options : []
    dmenuMultiple = mode === "select" && payload.multiple === true
    dmenuOnChange = dmenuMultiple && Array.isArray(payload.onChange)
      && payload.onChange.every(function(arg) { return typeof arg === "string" }) ? payload.onChange : []
    dmenuChangeKey = String(payload.changeKey || JSON.stringify(dmenuOnChange))
    dmenuSelected = MenuModel.dmenuSelections(dmenuOptions, Array.isArray(payload.selected) ? payload.selected : [], dmenuOnChange.length > 0)
    dmenuSaved = dmenuSelected
    if (dmenuOnChange.length > 0)
      dmenuSelected = MenuModel.dmenuSelections(dmenuOptions, selectionProc.requestedSelection(), true)
    selectionFile = String(payload.selectionFile || "")
    doneFile = String(payload.doneFile || "")
    requestActive = !!doneFile
    dmenuWidth = Math.max(1, Number(payload.width || 300))
    dmenuMaxHeight = Math.max(0, Number(payload.maxHeight || 0))
    activeMenu = "root"
    navStack = []
    filterText = ""
    selectedIndex = 0
    cursorActive = mode !== "input"
    root.disarmPointer()
    opened = true
    rebuildDisplay()

    Qt.callLater(function() { filterInput.forceActiveFocus() })
  }

  function keybindingsTitle(): var {
    var entry = root.item("learn.keybindings")
    return (entry && entry.label) ? entry.label : "Keybindings"
  }

  function refreshKeybindings() {
    if (keybindingsProc.running) {
      root.keybindingsRefreshPending = true
      return
    }
    root.keybindingsRefreshPending = false
    keybindingsProc.collected = ""
    // nc77: the one changed line above the view. An Omarchy older than
    // compat/pin (the 4.5.0 image) has no --records and answers any other
    // argument by opening its own keybindings picker through this menu, every
    // time the records refresh; ask only a script that knows the flag.
    keybindingsProc.command = ["bash", "-c", "kb=$(command -v omarchy-menu-keybindings) && grep -q -e '== \"--records\"' \"$kb\" && exec \"$kb\" --records"]
    keybindingsProc.running = true
  }

  function openKeybindings() {
    altHeld = false
    requestSerial += 1
    mode = "keybindings"
    dmenuPrompt = root.keybindingsTitle()
    dmenuOptions = root.keybindingsOptions
    dmenuMultiple = false
    dmenuOnChange = []
    dmenuChangeKey = ""
    dmenuSelected = []
    dmenuSaved = []
    selectionFile = ""
    doneFile = ""
    requestActive = false
    dmenuWidth = 800
    dmenuMaxHeight = 500
    activeMenu = "root"
    navStack = []
    filterText = ""
    selectedIndex = 0
    cursorActive = true
    panel.cardTop = -1
    panel.maxRowsHeight = -1
    root.disarmPointer()
    opened = true
    rebuildDisplay()
    keybindingsPreloadTimer.stop()
    root.refreshKeybindings()

    Qt.callLater(function() { filterInput.forceActiveFocus() })
  }
  ListModel { id: displayModel }

  // ----------------------------------------------------------- route surface
  //
  // The menu is opened through the standard plugin lifecycle:
  // `omarchy-shell shell summon omarchy.menu '{"menu":"system"}'`.
  // Callers may pass a real id (`system`, `setup.power`) or an alias declared
  // in JSONC (`power`, `reminder-set`). Unknown strings fall through to the
  // id-as-route behavior so misspellings still attempt to open the literal id.
  function resolveRoute(input): var {
    return MenuModel.resolveRoute(root.items, root.itemOrder, input)
  }

  function openRoute(initialMenu): var {
    var id = root.resolveRoute(initialMenu)
    var entry = root.items[id]
    // If the resolved id is an action (i.e. the user invoked an alias for
    // a leaf, e.g. `omarchy menu summon screenrecord-stop`), run it directly
    // instead of opening an action with no children.
    if (entry && entry.kind === "action" && entry.action) {
      root.cancel()
      root.runAction(entry.action)
      return "ok"
    }
    // If it's a link (a redirect to another menu), follow the link.
    if (entry && entry.kind === "link" && entry.target) id = entry.target
    root.pendingInitialMenu = id
    root.openExistingMenu(id)
    return "ok"
  }

  function disarmPointer() {
    pointerGate.reset()
  }

  function selectUnderPointer(point) {
    resultList.forceLayout()
    var at = resultList.contentItem.mapFromItem(null, point.x, point.y)
    var index = resultList.indexAt(at.x, at.y)
    var item = resultList.itemAtIndex(index)
    if (item) root.selectFromPointer(index, item, item.mapFromItem(null, point.x, point.y))
  }

  function selectFromPointer(index, item, mouse) {
    if (!pointerGate.moved(item, mouse)) return
    if (!root.rowSelectable(index)) return
    root.cursorActive = true
    root.selectedIndex = index
  }

  Process {
    id: providerProc
    property string menuId: ""
    property string providerKey: ""
    property string collected: ""
    property int revision: 0
    stdout: SplitParser {
      onRead: function(data) { providerProc.collected += data + "\n" }
    }
    onExited: {
      if (providerProc.revision === root.providerRevision) {
        root.mergeProviderRows(providerProc.collected, providerProc.menuId, providerProc.providerKey)
        if (root.filterText.trim()) root.loadProvidersForSearch()
      }
      root.startNextProvider()
    }
  }

  Process {
    id: selectionProc
    property int serial: 0
    property string changeKey: ""
    property var selected: []
    property var queue: []
    property string collected: ""

    function requestedSelection(): var {
      for (let i = queue.length - 1; i >= 0; i--) {
        if (queue[i].key === root.dmenuChangeKey) return queue[i].selected
      }
      if (running && changeKey === root.dmenuChangeKey) return selected
      return root.dmenuSelected
    }

    function enqueue(values) {
      var selected = MenuModel.dmenuSelections(root.dmenuOptions, values, true)
      queue = queue.concat([{
        serial: root.requestSerial, key: root.dmenuChangeKey, selected: selected,
        command: root.dmenuOnChange.concat([JSON.stringify(selected)])
      }])
      if (!running) startNext()
    }

    function startNext() {
      if (queue.length === 0) return
      var change = queue[0]
      queue = queue.slice(1)
      serial = change.serial
      changeKey = change.key
      selected = change.selected
      collected = ""
      command = change.command
      running = true
    }

    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: selectionProc.collected = text
    }
    onExited: function(exitCode) {
      if (changeKey === root.dmenuChangeKey && root.dmenuActive && root.dmenuOnChange.length > 0) {
        if (exitCode === 0) {
          let applied = selected
          if (collected.trim()) {
            try { applied = JSON.parse(collected) } catch (error) { applied = root.dmenuSelected }
          }
          if (Array.isArray(applied))
            root.dmenuSelected = MenuModel.dmenuSelections(root.dmenuOptions, applied, true)
          root.dmenuSaved = root.dmenuSelected
        } else {
          root.dmenuSelected = root.dmenuSaved
        }
        root.updateDmenuChecks()
      }
      startNext()
    }
  }

  Process {
    id: resultProc
    onExited: {
      if (root.applySerial === root.requestSerial)
        root.opened = false
    }
  }

  // Keep keybinding records warm in memory so SUPER+K opens on the first frame
  // with no subprocess in the open path. Preloaded once after startup settles
  // and refreshed on Hyprland config/layout changes or language switches.
  Process {
    id: keybindingsProc
    property string collected: ""
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: keybindingsProc.collected = text
    }
    onExited: function(exitCode, exitStatus) {
      if (exitCode === 0 && exitStatus === 0 && keybindingsProc.collected.length > 0) {
        let firstLoad = !root.keybindingsLoaded
        if (keybindingsProc.collected !== root.keybindingsRaw) {
          let parsed = MenuModel.parseKeybindingsRecords(keybindingsProc.collected)
          root.keybindingsRaw = keybindingsProc.collected
          root.keybindingsEntries = parsed.entries
          root.keybindingsOptions = parsed.options
          root.keybindingsLoaded = true
          if (root.opened && root.mode === "keybindings") {
            if (firstLoad) {
              panel.cardTop = -1
              panel.maxRowsHeight = -1
            }
            root.dmenuOptions = root.keybindingsOptions
            root.rebuildDisplay()
          }
        } else if (firstLoad) {
          root.keybindingsLoaded = true
        }
      }
      if (root.keybindingsRefreshPending) Qt.callLater(function() { root.refreshKeybindings() })
    }
  }

  Timer {
    id: keybindingsPreloadTimer
    interval: 1000  // nc77-lint: allow upstream timer
    repeat: false
    running: true
    onTriggered: root.refreshKeybindings()
  }

  Timer {
    id: keybindingsRefreshTimer
    interval: 250  // nc77-lint: allow upstream timer
    repeat: false
    onTriggered: root.refreshKeybindings()
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (!event || !event.name) return
      var name = String(event.name)
      if (name === "configreloaded" || name.indexOf("activelayout") !== -1)
        keybindingsRefreshTimer.restart()
    }
  }

  PointerMoveGate {
    id: pointerGate
    referenceItem: card
  }

  Connections {
    target: root.appLibrary
    function onAppsChanged() {
      if (root.providersLoaded["apps"]) root.mergeAppRows()
    }
    function onRemovalNeedsTerminal() {
      if (root.opened) root.cancel()
    }
  }

  // The JSONC sources are watched so live edits to the default file (or the
  // user extension at ~/.config/omarchy/extensions/omarchy-menu.jsonc) take
  // effect without restarting the shell.
  FileView {
    id: defaultMenuFile
    path: root.defaultMenuPath
    watchChanges: true
    printErrors: false
    onLoaded: { root.defaultMenuItems = MenuModel.keepMenuRows(root.defaultMenuItems, text(), true); root.defaultMenuSettled = true; root.rebuildItemsFromSources() }
    // A user file that loaded first held its evaluation for this one.
    onLoadFailed: { root.defaultMenuSettled = true; if (root.userMenuSettled) root.evaluateGuards() }
    onFileChanged: reload()
  }

  FileView {
    id: userMenuFile
    path: root.userMenuPath
    watchChanges: true
    printErrors: false
    onLoaded: { root.userMenuItems = MenuModel.keepMenuRows(root.userMenuItems, text(), false); root.userMenuSettled = true; root.rebuildItemsFromSources() }
    onLoadFailed: { root.userMenuItems = []; root.userMenuSettled = true; root.rebuildItemsFromSources() }
    onFileChanged: reload()
  }

  // The language choice and its catalog are watched the same way, so
  // picking a language under Setup retitles the menu with no shell restart.
  FileView {
    id: languageFile
    path: root.languagePath
    watchChanges: true
    printErrors: false
    onLoaded: root.setLanguage(text())
    onLoadFailed: root.setLanguage("")
    onFileChanged: reload()
  }

  FileView {
    id: menuCatalogFile
    path: root.omarchyPath + "/default/i18n/" + root.language + "/menu.json"
    watchChanges: true
    printErrors: false
    onLoaded: { root.menuCatalog = root.parseCatalog(text()); root.rebuildItemsFromSources(true) }
    onLoadFailed: { root.menuCatalog = ({}); root.rebuildItemsFromSources(true) }
    onFileChanged: reload()
  }

  // ---------------------------------------------------------------- guards
  //
  // `when:` (visibility) and `checked:` (✓ marker) are bash expressions the
  // shell wasn't allowed to evaluate before the perf rewrite. Now the shell
  // batches them into one bash subprocess per (re)load so the open path
  // never has to wait on them.

  property var whenResults: ({})       // id → true|false (allow visibility)
  property var checkedResults: ({})    // id → true|false (show ✓)
  property var disabledResults: ({})   // id → true|false (dim, skip cursor)
  property bool guardsPending: false

  function evaluateGuards() {
    // Process ignores a command change while it is running, and `collected`
    // belongs to the run in flight, so a second evaluation cannot overwrite
    // the first: it would throw away the lines already read and never start.
    // The surviving tail then lands as the whole answer, and every id lost
    // with it goes back to showing, since a `when:` only hides on an explicit
    // false. Wait for the run in flight and evaluate once it lands instead.
    if (guardProc.running) {
      root.guardsPending = true
      return
    }
    root.guardsPending = false

    var script = MenuModel.guardScript(root.items)
    if (!script) {
      root.whenResults = ({})
      root.checkedResults = ({})
      root.disabledResults = ({})
      return
    }
    guardProc.collected = ""
    guardProc.command = ["bash", "-lc", script]
    guardProc.running = true
  }

  Process {
    id: guardProc
    property string collected: ""
    stdout: SplitParser {
      onRead: function(data) { guardProc.collected += data + "\n" }
    }
    onExited: function(exitCode, exitStatus) {
      // A batch that was killed rather than finished has only told us about
      // the rows it reached, and a row whose `when:` went unanswered shows.
      // Keep the last complete set rather than let a half-read one through.
      // A signal leaves the exit code at 0, so the status is what tells us.
      if (exitCode !== 0 || exitStatus !== 0) {
        if (root.guardsPending) Qt.callLater(function() { root.evaluateGuards() })
        return
      }

      var nextWhen = ({})
      var nextChecked = ({})
      var nextDisabled = ({})
      var lines = guardProc.collected.split("\n")
      for (let i = 0; i < lines.length; i++) {
        let line = lines[i].trim()
        if (!line) continue
        let colon = line.lastIndexOf(":")
        if (colon < 0) continue
        let value = line.substring(colon + 1) === "1"
        let rest = line.substring(0, colon)
        let tagAt = rest.lastIndexOf(":")
        if (tagAt < 0) continue
        let id = rest.substring(0, tagAt)
        let tag = rest.substring(tagAt + 1)
        if (tag === "w") nextWhen[id] = value
        else if (tag === "c") nextChecked[id] = value
        else if (tag === "d") nextDisabled[id] = value
      }
      root.whenResults = nextWhen
      root.checkedResults = nextChecked
      root.disabledResults = nextDisabled
      if (root.opened) root.rebuildDisplay()
      // Run the evaluation that had to stand aside. Deferred by a turn so the
      // process is settled before its command is set again.
      if (root.guardsPending) Qt.callLater(function() { root.evaluateGuards() })
    }
  }
  // ==================================================================
  // nc77: the view. Everything above this line is upstream's Menu.qml at
  // compat/pin, unchanged but for the header, the two timer intervals' lint
  // notes and the "kit" import (ADR-002). Everything below replaces upstream's
  // card: the game's main menu, a glass column at the left of the screen
  // (docs/SURFACES.md S04, DESIGN.md section 5 "Left glass column"; the
  // calibrated mock is nc77.gallery PageMenu.qml). The ids the logic above
  // reaches for are kept: panel, card, keyCatcher, filterInput, resultList,
  // deleteConfirm.
  // ==================================================================

  Commons.Translations {
    id: strings

    directory: Qt.resolvedUrl("i18n")
  }

  // ---- effects: ~/.config/omarchy-2077/fx.json, level off, subtle or full ----

  readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"
  property string fxLevel: Tokens.fx.initial
  readonly property bool fx: root.fxLevel !== "off"

  FileView {
    path: root.configHome + "/omarchy-2077/fx.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      try {
        root.fxLevel = String(JSON.parse(text() || "{}").level || Tokens.fx.initial)
      } catch (e) {
        root.fxLevel = Tokens.fx.initial
      }
    }
    onLoadFailed: root.fxLevel = Tokens.fx.initial
  }

  // ---- the version line: Omarchy's, read once at load, and ours ----

  property string omarchyVersion: ""

  Process {
    id: versionProc

    command: ["omarchy-version"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: root.omarchyVersion = text.trim()
    }
  }

  // ---- what the highlighted row is, for the card on the right ----

  // The row under the cursor as a plain copy (a ListModel row object goes
  // stale when the model is rebuilt). layoutSerial changes on every rebuild.
  readonly property var currentRow: root.rowAt(root.selectedIndex, root.cursorActive, root.layoutSerial)

  function rowAt(index: int, active: bool, _serial: int): var {
    if (!active || index < 0 || index >= displayModel.count) return null
    var row = displayModel.get(index)
    return {
      itemId: row.itemId, kind: row.kind, label: row.label, detail: row.detail, path: row.path,
      action: row.action, target: row.target, icon: row.icon, disabled: row.disabled, childCount: row.childCount,
      appIcon: row.appIcon, appId: row.appId, provider: row.provider
    }
  }

  // A checked or installed row carries upstream's " ✓" in its label; the view
  // draws the mark as a tag instead.
  readonly property string checkMark: " ✓"

  function plainLabel(label: var): string {
    var text = String(label || "")
    return text.endsWith(root.checkMark) ? text.slice(0, text.length - root.checkMark.length) : text
  }

  function rowChecked(entry: var): bool {
    if (!entry) return false
    if (entry.kind === "dmenu") return entry.icon === "✓"
    return !entry.disabled && String(entry.label || "").endsWith(root.checkMark)
  }

  // Keybindings by what they run, from the records upstream already keeps
  // warm for SUPER+K: "<chord> → <description>\t<dispatcher>\t<arg>".
  readonly property var chords: root.chordMap(root.keybindingsEntries)

  function chordMap(entries: var): var {
    var map = ({})
    for (let i = 0; i < entries.length; i++) {
      let entry = entries[i]
      let chord = String(entry.label || "").split("→")[0].split(" / ")[0].trim()
      let arg = String(entry.arg || "").trim().replace(/^uwsm-app\s+--\s+/, "")
      if (!chord || !arg) continue
      let menu = arg.match(/^omarchy-menu(?:\s+(?:toggle|summon))?\s+([A-Za-z0-9._-]+)\s*$/)
      if (String(entry.dispatcher || "").indexOf("menu") >= 0 && /^[A-Za-z0-9._-]+$/.test(arg)) menu = [arg, arg]
      let key = menu ? "menu:" + menu[1] : arg
      if (!(key in map)) map[key] = chord
    }
    return map
  }

  function chordFor(entry: var): string {
    if (!entry) return ""
    if (entry.kind === "menu" || entry.kind === "link") return root.chords["menu:" + (entry.target || entry.itemId)] || ""
    return entry.action ? (root.chords[entry.action] || "") : ""
  }

  readonly property string currentChord: root.chordFor(root.currentRow)
  readonly property string currentDescription: {
    var row = root.currentRow
    if (!row) return ""
    if (row.kind === "dmenu") return row.detail
    var entry = root.item(row.itemId)
    var text = entry && entry.description ? String(entry.description) : ""
    // While searching, where a row lives is worth saying too.
    if (root.filterText.trim() && row.detail) text = text ? row.detail + "\n" + text : row.detail
    return text
  }
  readonly property bool cardShown: !!root.currentRow && (root.currentDescription !== "" || root.currentChord !== ""
    || (root.appsGrid && root.currentRow.kind === "app"))

  // ---- the launcher: the apps provider as an inventory grid (S05, ADR-002) ----

  // The Apps row opens the grid here. Upstream's row runs the dock's app grid
  // (its action wins over its provider); ADR-002 makes the launcher this page.
  readonly property bool appsGrid: !root.dmenuActive && root.activeMenu === "apps"

  function openRow(index: int, fromPointer: var) {
    if (!root.dmenuActive && root.rowSelectable(index)) {
      let row = displayModel.get(index)
      if (row.provider === "apps" && row.kind !== "app") {
        root.setActiveMenu(row.itemId, true, fromPointer)
        return
      }
    }
    root.activateIndex(index, fromPointer)
  }

  // Desktop categories folded into the tabs over the grid, in tab order.
  readonly property var groupOrder: ["development", "graphics", "internet", "media", "office", "games", "education", "science", "settings", "system", "utility", "other"]
  readonly property var groupOf: ({
    "Development": "development", "Graphics": "graphics", "Network": "internet", "AudioVideo": "media", "Audio": "media",
    "Video": "media", "Office": "office", "Game": "games", "Education": "education", "Science": "science",
    "Settings": "settings", "System": "system", "Utility": "utility"
  })
  property var appGroups: ({})
  property string appGroup: "all"

  function readAppGroups() {
    if (!root.appLibrary) return
    var rows = root.appLibrary.sortedEntries("")
    var out = ({})
    for (let i = 0; i < rows.length; i++) {
      let entry = rows[i].entry
      let id = String(entry.id || "")
      if (!id) continue
      let group = "other"
      let cats = entry.categories || []
      for (let c = 0; c < cats.length; c++) {
        if (root.groupOf[cats[c]]) { group = root.groupOf[cats[c]]; break }
      }
      out[id] = group
    }
    root.appGroups = out
  }

  readonly property var appGroupList: {
    var seen = ({})
    for (let id in root.appGroups) seen[root.appGroups[id]] = true
    return ["all"].concat(root.groupOrder.filter(function(group) { return seen[group] === true }))
  }

  // displayModel indexes of the app rows the current tab shows.
  readonly property var gridIndices: root.gridRows(root.layoutSerial, root.appGroup, root.appGroups, root.appsGrid)

  function gridRows(_serial: int, group: string, groups: var, on: bool): var {
    var out = []
    if (!on) return out
    for (let i = 0; i < displayModel.count; i++) {
      let row = displayModel.get(i)
      if (row.kind !== "app") continue
      if (group !== "all" && (groups[row.appId] || "other") !== group) continue
      out.push(i)
    }
    return out
  }

  onGridIndicesChanged: {
    if (!root.appsGrid || root.gridIndices.length === 0) return
    if (root.gridIndices.indexOf(root.selectedIndex) < 0) {
      root.selectedIndex = root.gridIndices[0]
      root.cursorActive = true
    }
  }

  onAppsGridChanged: {
    if (!root.appsGrid) return
    root.appGroup = "all"
    root.readAppGroups()
  }

  onAppGroupChanged: groupTabs.currentIndex = Math.max(0, root.appGroupList.indexOf(root.appGroup))

  function gridRow(index: int, _serial: int): var {
    if (index < 0 || index >= displayModel.count) return ({ label: "", appIcon: "" })
    var row = displayModel.get(index)
    return { label: row.label, appIcon: row.appIcon }
  }

  // Arrow keys in the grid: across by one, down by a row.
  function gridStep(by: int) {
    var list = root.gridIndices
    if (list.length === 0) return
    var at = list.indexOf(root.selectedIndex)
    at = at < 0 ? 0 : Math.max(0, Math.min(list.length - 1, at + by))
    root.disarmPointer()
    root.cursorActive = true
    root.selectedIndex = list[at]
    appGrid.positionViewAtIndex(at, GridView.Contain)
  }

  function stepGroup(by: int) {
    var list = root.appGroupList
    var at = list.indexOf(root.appGroup)
    root.appGroup = list[(((at + by) % list.length) + list.length) % list.length]
  }

  Connections {
    target: root.appLibrary

    function onAppsChanged() {
      if (root.appsGrid) root.readAppGroups()
    }
  }

  // The breadcrumb over the list: where the list is, in microtext.
  readonly property string crumb: {
    var parts = [strings.t("crumb.root")]
    if (root.dmenuActive) parts.push(root.dmenuPrompt)
    else if (root.activeMenu !== "root") parts = parts.concat(root.pathFor(root.activeMenu).split(" › "))
    if (root.filterText.trim() && root.mode !== "input") parts.push(strings.t("crumb.search"))
    return parts.join("  //  ")
  }

  // The row that has the cursor, as its delegates report it, for the brackets.
  property Item cursorRow: null

  // Rows are as wide as the reference's frame; pickers that ask for more
  // (keybindings, wide selects) widen the list and the column with it.
  readonly property real rowWidth: Math.max(Nc.px(Tokens.shape.controlWidth - Tokens.shape.rowPitch * 2 - Tokens.shape.stroke),
    root.dmenuActive ? Math.min(Nc.px(root.dmenuWidth), panel.width - Nc.px(Tokens.shape.menuColumn.itemX) * 2) : 0)

  // ---- the open: the column cuts in, the wordmark glitches in, the items
  // fade in after it (DESIGN.md section 6; Tokens.motion.menu) ----

  Connections {
    target: root

    function onOpenedChanged() {
      if (!root.opened) return
      itemsIn.restart()
      glitch.play()
    }
  }

  SequentialAnimation {
    id: itemsIn

    PropertyAction { target: listBox; property: "opacity"; value: 0 }
    PauseAnimation { duration: Commons.Style.duration(Tokens.motion.menu.itemDelayMs) }
    NumberAnimation { target: listBox; property: "opacity"; to: 1; duration: Commons.Style.duration(Tokens.motion.menu.itemFadeMs) }
  }

  // ---- IPC for scenes and debugging: what the menu shows, and where ----

  Commons.ShellIpc {
    target: "nc77.menu"

    function state(): string {
      var rows = []
      for (let i = 0; i < displayModel.count; i++) {
        let shown = displayModel.get(i)
        let view = resultList.itemAtIndex(i)
        let at = view ? view.mapToItem(null, 0, 0) : null
        rows.push({
          id: shown.itemId, label: root.plainLabel(shown.label), kind: shown.kind, on: root.rowChecked(shown), disabled: shown.disabled,
          rect: at ? [Math.round(at.x), Math.round(at.y), Math.round(view.width), Math.round(view.height)] : null
        })
      }
      // The footer hints in order, each with where it is on screen.
      var hints = []
      var hintRects = []
      // The first visible launcher slots, with where they are.
      var tiles = []
      for (let t = 0; root.appsGrid && t < Math.min(root.gridIndices.length, Tokens.shape.launcher.columns * 2); t++) {
        let place = appGrid.itemAtIndex(t)
        let sp = place ? place.mapToItem(null, 0, 0) : null
        tiles.push({ id: displayModel.get(root.gridIndices[t]).itemId, rect: sp ? [Math.round(sp.x), Math.round(sp.y), Math.round(place.width), Math.round(place.height)] : null })
      }
      var n = 0
      for (let h = 0; h < hintBar.children.length; h++) {
        let child = hintBar.children[h]
        if (child instanceof Repeater || child.width <= 0 || n >= hintBar.model.length) continue
        let p = child.mapToItem(null, 0, 0)
        hints.push(hintBar.model[n].label)
        hintRects.push({ label: hintBar.model[n].label, rect: [Math.round(p.x), Math.round(p.y), Math.round(child.width), Math.round(child.height)] })
        n++
      }
      return JSON.stringify({
        opened: root.opened, shown: panel.shown, mode: root.mode, menu: root.activeMenu, filter: root.filterText,
        selected: root.cursorActive ? root.selectedIndex : -1, crumb: root.crumb, fx: root.fxLevel,
        card: root.cardShown ? { title: descCard.title, text: root.currentDescription, chord: root.currentChord } : null,
        version: versionLine.text, code: codeLine.text, hints: hints, hintRects: hintRects,
        chords: Object.keys(root.chords).length, rows: rows,
        grid: root.appsGrid ? { group: root.appGroup, groups: root.appGroupList, count: root.gridIndices.length, tiles: tiles } : null
      })
    }
  }

  OverlayWindow {
    id: panel

    shown: root.opened && root.rowsLoaded
    WlrLayershell.namespace: "omarchy-menu"

    // Upstream's card freezes its top line on the first search keystroke; the
    // column never moves, but the logic above still keeps these.
    property int cardTop: -1
    property int maxRowsHeight: -1
    function freezeCardTop() {
      if (shown && cardTop < 0) {
        cardTop = 0
        maxRowsHeight = root.visibleRowsHeight
      }
    }
    onShownChanged: if (!shown) { cardTop = -1; maxRowsHeight = -1 }

    // The kit reads the effects switch from the nearest `fx` (Nc.fxOf).
    property bool fx: root.fx

    // The desktop behind, dimmed: the menu is all that is live.
    Rectangle {
      anchors.fill: parent
      color: Tokens.color.bgDeep
      opacity: Tokens.shape.menuColumn.scrimAlpha
    }

    MouseArea {
      anchors.fill: parent
      onClicked: root.cancel()
    }

    // ---- the glass column ----

    Item {
      id: card

      x: Nc.px(Tokens.shape.menuColumn.glassX)
      width: Math.max(Nc.px(Tokens.shape.menuColumn.glassWidth), root.rowWidth + (Nc.px(Tokens.shape.menuColumn.itemX) - x) * 2)
      height: parent.height

      NcGlass {
        x: 0
        y: -Nc.line(Tokens.shape.stroke)
        width: parent.width
        height: parent.height + Nc.line(Tokens.shape.stroke) * 2
        fx: root.fx
      }

      // Clicks on the glass stay in the menu.
      MouseArea {
        anchors.fill: parent
        onClicked: {}
      }
    }

    Item {
      id: keyCatcher

      anchors.fill: card
      z: root.deleteConfirmOpen ? 20 : 0

      // Focus is on filterInput, which forwards every key here first.
      // (upstream's key handling, unchanged)
      Keys.onReleased: function(event) {
        if (event.key === Qt.Key_Alt) root.altHeld = false
      }

      Keys.onPressed: function(event) {
        root.altHeld = event.key === Qt.Key_Alt || (event.modifiers & Qt.AltModifier) !== 0

        if (root.deleteConfirmOpen) {
          deleteConfirm.handleKey(event)
          event.accepted = true
          return
        }

        // The launcher grid moves in two directions and steps through its tabs.
        if (root.appsGrid && (event.modifiers & (Qt.ControlModifier | Qt.AltModifier)) === 0) {
          let across = Tokens.shape.launcher.columns
          let by = event.key === Qt.Key_Left ? -1 : event.key === Qt.Key_Right ? 1
            : event.key === Qt.Key_Up ? -across : event.key === Qt.Key_Down ? across : 0
          if (by !== 0) {
            root.gridStep(by)
            event.accepted = true
            return
          }
          if (event.key === Qt.Key_PageDown || event.key === Qt.Key_Tab) {
            root.stepGroup(1)
            event.accepted = true
            return
          }
          if (event.key === Qt.Key_PageUp || event.key === Qt.Key_Backtab) {
            root.stepGroup(-1)
            event.accepted = true
            return
          }
        }

        if (event.key === Qt.Key_Delete) {
          root.requestDeleteSelected()
          event.accepted = true
        } else if (event.key === Qt.Key_Escape) {
          if (root.filterText) root.setFilter("")
          else root.cancel()
          event.accepted = true
        } else if (Util.editsFilter(event, root.filterText)) {
          root.setFilter(Util.editedFilter(event, root.filterText))
          event.accepted = true
        } else if ((event.key === Qt.Key_Backspace || Util.readingKey(event) === Qt.Key_Left) && !root.filterText) {
          root.goBack()
          event.accepted = true
        } else if (event.key === Qt.Key_Up) {
          root.select(-1)
          event.accepted = true
        } else if (event.key === Qt.Key_Down) {
          root.select(1)
          event.accepted = true
        } else if (event.key === Qt.Key_PageUp) {
          root.select(-6)
          event.accepted = true
        } else if (event.key === Qt.Key_PageDown) {
          root.select(6)
          event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || Util.readingKey(event) === Qt.Key_Right) {
          if (root.dmenuActive) {
            if (root.mode === "input") root.applyDmenuSelection(root.filterText)
            else if (displayModel.count > 0) root.activateIndex(root.cursorActive ? root.selectedIndex : 0)
          } else if (root.cursorActive) root.openRow(root.selectedIndex)
          else root.settleCursor()
          event.accepted = true
        }
      }

      // Holds the keyboard and the text being typed; the chip below shows it.
      FilterInput {
        id: filterInput

        width: 1
        height: 1
        opacity: 0
        keyHandler: keyCatcher
        // Input-method commits bypass key handling, so the dialog has to refuse them here.
        readOnly: root.deleteConfirmOpen
        onTextChanged: if (text !== root.filterText) root.setFilter(text)
      }

      ConfirmDialog {
        id: deleteConfirm

        anchors.fill: parent
        opened: root.deleteConfirmOpen
        z: 10
        message: Commons.I18n.t("common.uninstallConfirm").arg((root.deleteTarget && root.deleteTarget.label) || "")
        confirmText: Commons.I18n.t("common.uninstall")
        background: Tokens.color.bg
        foreground: Tokens.color.red
        scrim: Tokens.color.bgDeep
        selectedBackground: Tokens.color.cyan
        selectedText: Tokens.color.bg
        fontFamily: Tokens.font.family.ui
        cornerRadius: 0
        onCanceled: root.cancelDelete()
        onConfirmed: root.confirmDelete()
      }
    }

    // Decorative microtext at the top of the column.
    NcTilt {
      x: Nc.px(Tokens.shape.menuColumn.versionX)
      y: Nc.px(Tokens.shape.menuColumn.microTopY)
      lens: Tokens.shape.lens.menu

      NcMicro {
        seed: "menu-top"
        lines: 2
        chars: 38
        bars: 12
        color: Tokens.color.redRow
      }
    }

    // ---- the brush wordmark, with its own light behind it ----

    NcGlow {
      anchors.fill: wordmark
      target: wordmark
      color: Tokens.color.yellow
      active: root.fx
    }

    Image {
      id: wordmark

      x: Nc.px(Tokens.shape.menuColumn.wordmarkX)
      y: Nc.px(Tokens.shape.menuColumn.wordmarkY)
      width: Nc.px(Tokens.shape.menuColumn.wordmarkWidth)
      height: Math.round(width * sourceSize.height / Math.max(1, sourceSize.width)) || Nc.px(Tokens.shape.menuColumn.wordmarkWidth / 5)
      source: Qt.resolvedUrl("wordmark-brush.svg")
      sourceSize.width: Math.round(width * Nc.dpr)
      fillMode: Image.PreserveAspectFit
      smooth: true
    }

    NcSliceGlitch {
      id: glitch

      anchors.fill: wordmark
      source: wordmark
      fx: root.fx
    }

    // ---- the filter chip under the wordmark, and the breadcrumb ----

    NcTextField {
      id: filterChip

      x: Nc.px(Tokens.shape.menuColumn.itemX)
      y: Nc.px(Tokens.shape.menuColumn.filterY)
      width: root.rowWidth
      visible: root.filterText !== "" || root.mode === "input"
      text: root.filterText
      placeholder: root.mode === "input" ? root.dmenuPrompt : ""
      readOnly: true
      hasCursor: true
      tappable: false
      fx: root.fx
    }

    NcLabel {
      id: crumbLine

      x: Nc.px(Tokens.shape.menuColumn.itemX) + Nc.px(Tokens.shape.chamfer.field - Tokens.shape.strokeStrong)
      y: Nc.px(Tokens.shape.menuColumn.crumbY)
      width: root.rowWidth
      elide: Text.ElideRight
      text: root.crumb
      style: "microLabel"
      color: Tokens.color.redMid
    }

    // ---- the list ----

    Item {
      id: listBox

      visible: !root.appsGrid
      x: Nc.px(Tokens.shape.menuColumn.itemX)
      y: Nc.px(Tokens.shape.menuColumn.itemY)
      width: root.rowWidth
      height: Math.max(0, Nc.px(Tokens.shape.menuColumn.listEnd) - y)

      ListView {
        id: resultList

        width: parent.width
        height: Math.min(parent.height, contentHeight)
        model: displayModel
        clip: true
        spacing: 0
        boundsBehavior: Flickable.StopAtBounds
        interactive: false

        WheelHandler {
          acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
          target: null
          onWheel: function(event) {
            var pitch = Nc.px(Tokens.shape.menuColumn.itemPitch)
            var delta = event.pixelDelta.y * Style.touchpadScrollFactor || event.angleDelta.y / 120 * pitch * 3
            var bottom = resultList.originY + Math.max(0, resultList.contentHeight - resultList.height)
            resultList.contentY = Math.max(resultList.originY, Math.min(bottom, resultList.contentY - delta))
            event.accepted = true
          }
        }

        delegate: Item {
          id: slot

          required property int index
          required property string itemId
          required property string kind
          required property string icon
          required property string label
          required property string detail
          required property bool disabled

          readonly property bool current: root.cursorActive && slot.index === root.selectedIndex
          readonly property var stand: root.altHeld && slot.kind === "action" ? root.altVariantFor(slot.itemId) : null

          width: ListView.view.width
          // The reference's pitch is 55.5: rows alternate whole pixels.
          height: Nc.px(Tokens.shape.menuColumn.itemPitch * (slot.index + 1)) - Nc.px(Tokens.shape.menuColumn.itemPitch * slot.index)

          onCurrentChanged: if (slot.current) root.cursorRow = menuItem
          Component.onCompleted: if (slot.current) root.cursorRow = menuItem
          Component.onDestruction: if (root.cursorRow === menuItem) root.cursorRow = null

          NcMenuItem {
            id: menuItem

            width: parent.width
            text: root.plainLabel(slot.stand ? root.labelFor(slot.stand) : slot.label)
            tag: root.rowChecked({ kind: slot.kind, icon: slot.icon, label: slot.label, disabled: slot.disabled }) ? strings.t("tag.on") : ""
            enabled: !slot.disabled
            // The selected look swaps in once the brackets have arrived.
            selected: mover.settled !== null ? mover.settled === menuItem : slot.current
            tappable: false
            fx: root.fx
          }

          MouseArea {
            id: mouseArea

            anchors.fill: menuItem
            hoverEnabled: true
            cursorShape: slot.disabled ? Qt.ArrowCursor : Qt.PointingHandCursor
            onEntered: root.selectFromPointer(slot.index, slot, { x: mouseArea.mouseX, y: mouseArea.mouseY })
            onPositionChanged: function(mouse) {
              root.selectFromPointer(slot.index, slot, mouse)
            }
            onClicked: function(mouse) {
              if (slot.disabled) return
              root.altHeld = (mouse.modifiers & Qt.AltModifier) !== 0
              root.cursorActive = true
              root.selectedIndex = slot.index
              root.openRow(slot.index, mouseArea.mapToItem(null, mouse.x, mouse.y))
            }
          }
        }
      }

      // The selection travels between the rows; drawn only while it moves.
      NcBracketMove {
        id: mover

        anchors.fill: resultList
        target: root.cursorActive ? root.cursorRow : null
      }

      NcLabel {
        visible: displayModel.count === 0 && root.mode !== "input" && !(root.mode === "keybindings" && !root.keybindingsLoaded)
        x: Nc.px(Tokens.shape.chamfer.field - Tokens.shape.strokeStrong)
        width: parent.width - x
        wrapMode: Text.Wrap
        text: root.filterText ? Commons.I18n.t("common.noMatchesFor").arg(root.filterText) : Commons.I18n.t("menu.nothingHere")
        style: "body"
        color: Tokens.color.redMid
      }
    }

    // Down the column's right edge, as the settings column has its own.
    NcScrollbar {
      x: card.x + card.width - width - Nc.px(Tokens.shape.chamfer.lg)
      y: listBox.y
      height: resultList.height
      flickable: resultList
      visible: !root.appsGrid && resultList.contentHeight > resultList.height + 1
    }

    // ---- the launcher grid (S05): tabs, heading, slots ----

    Item {
      id: launcher

      anchors.fill: parent
      visible: root.appsGrid

      NcTabStrip {
        id: groupTabs

        x: Nc.px(Tokens.shape.launcher.gridX)
        y: Nc.px(Tokens.shape.launcher.tabsY)
        model: root.appGroupList.map(function(group) { return strings.t("group." + group) })
        currentIndex: Math.max(0, root.appGroupList.indexOf(root.appGroup))
        prevKey: "PGUP"
        nextKey: "PGDN"
        labelStyle: "hubTab"
        activeFocusOnTab: false
        fx: root.fx
        onMoved: function(index) {
          root.appGroup = root.appGroupList[index]
          filterInput.forceActiveFocus()
        }
      }

      NcLabel {
        x: Nc.px(Tokens.shape.launcher.gridX) + Nc.px(Tokens.shape.chamfer.sm)
        y: Nc.px(Tokens.shape.launcher.headingY)
        text: strings.t("group." + root.appGroup) + "  " + root.gridIndices.length
        style: "heading"
        color: Tokens.color.red
      }

      GridView {
        id: appGrid

        x: Nc.px(Tokens.shape.launcher.gridX)
        y: Nc.px(Tokens.shape.launcher.gridY)
        width: Nc.px(Tokens.shape.launcher.pitchX * Tokens.shape.launcher.columns)
        height: Nc.px(Tokens.shape.launcher.gridEnd) - y
        cellWidth: Nc.px(Tokens.shape.launcher.pitchX)
        cellHeight: Nc.px(Tokens.shape.launcher.pitchY)
        clip: true
        interactive: false
        boundsBehavior: Flickable.StopAtBounds
        model: root.gridIndices

        WheelHandler {
          acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
          target: null
          onWheel: function(event) {
            var delta = event.pixelDelta.y * Style.touchpadScrollFactor || event.angleDelta.y / 120 * appGrid.cellHeight
            var bottom = appGrid.originY + Math.max(0, appGrid.contentHeight - appGrid.height)
            appGrid.contentY = Math.max(appGrid.originY, Math.min(bottom, appGrid.contentY - delta))
            event.accepted = true
          }
        }

        delegate: Item {
          id: cell

          required property int modelData
          required property int index
          readonly property var app: root.gridRow(cell.modelData, root.layoutSerial)

          width: appGrid.cellWidth
          height: appGrid.cellHeight

          NcTile {
            id: tile

            image: root.appLibrary ? root.appLibrary.iconSource(cell.app.appIcon) : ""
            text: cell.app.label
            selected: root.cursorActive && cell.modelData === root.selectedIndex
            tappable: false
            fx: root.fx
          }

          MouseArea {
            id: tileMouse

            anchors.fill: tile
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: root.selectFromPointer(cell.modelData, cell, { x: tileMouse.mouseX, y: tileMouse.mouseY })
            onPositionChanged: function(mouse) {
              root.selectFromPointer(cell.modelData, cell, mouse)
            }
            onClicked: function(mouse) {
              root.cursorActive = true
              root.selectedIndex = cell.modelData
              root.activateIndex(cell.modelData, tileMouse.mapToItem(null, mouse.x, mouse.y))
            }
          }
        }
      }

      NcScrollbar {
        x: appGrid.x + appGrid.width
        y: appGrid.y
        height: appGrid.height
        flickable: appGrid
        visible: appGrid.contentHeight > appGrid.height + 1
      }
    }

    // ---- the version block at the foot of the column ----

    NcTilt {
      x: Nc.px(Tokens.shape.menuColumn.versionX)
      y: Nc.px(Tokens.shape.menuColumn.ruleY)
      width: Nc.px(Tokens.shape.menuColumn.versionWidth)
      lens: Tokens.shape.lens.menu

      NcRule {
        width: parent.width
        thickness: Nc.line(Tokens.shape.strokeStrong)
        color: Tokens.color.redRow
      }
    }

    NcTilt {
      x: Nc.px(Tokens.shape.menuColumn.versionX)
      y: Nc.px(Tokens.shape.menuColumn.versionY) - versionLine.baselineOffset
      lens: Tokens.shape.lens.menu

      NcLabel {
        id: versionLine

        text: root.omarchyVersion ? strings.t("version").arg(root.omarchyVersion) : ""
        style: "body"
        color: Tokens.color.redMid
      }
    }

    NcTilt {
      x: Nc.px(Tokens.shape.menuColumn.versionX)
      y: Nc.px(Tokens.shape.menuColumn.codeY) - codeLine.baselineOffset
      lens: Tokens.shape.lens.menu

      NcLabel {
        id: codeLine

        text: strings.t("code").arg((root.manifest && root.manifest.version) || "")
        style: "microLabel"
        color: Tokens.color.redRow
      }
    }

    NcTilt {
      x: Nc.px(Tokens.shape.menuColumn.versionX)
      y: Nc.px(Tokens.shape.menuColumn.microAY)
      lens: Tokens.shape.lens.menu

      NcMicro {
        seed: "menu-a"
        lines: 2
        chars: 38
        color: Tokens.color.redRow
      }
    }

    NcTilt {
      x: Nc.px(Tokens.shape.menuColumn.versionX)
      y: Nc.px(Tokens.shape.menuColumn.microBY)
      lens: Tokens.shape.lens.menu

      Row {
        spacing: Nc.px(Tokens.shape.microPitch)

        Repeater {
          model: [20, 12, 11, 3]

          NcMicro {
            required property int modelData
            required property int index

            seed: "menu-b" + index
            lines: 1
            chars: modelData
          }
        }
      }
    }

    // ---- the right side: what the highlighted entry does ----

    NcCard {
      id: descCard

      x: Nc.px(Tokens.shape.menuColumn.cardRight) - width
      y: Nc.px(root.appsGrid ? Tokens.shape.launcher.cardY : Tokens.shape.menuColumn.cardY)
      width: root.appsGrid ? Nc.px(Tokens.shape.menuColumn.cardRight - Tokens.shape.launcher.cardX) : Nc.px(Tokens.shape.menuColumn.cardWidth)
      height: implicitHeight
      visible: root.cardShown
      title: root.currentRow ? root.plainLabel(root.currentRow.label) : ""
      fx: root.fx

      Column {
        width: parent.width
        spacing: Nc.px(Tokens.shape.chamfer.md)

        // The app's own icon, as the inventory shows the item it describes.
        Image {
          visible: root.appsGrid && !!root.currentRow && root.currentRow.kind === "app"
          width: Nc.px(Tokens.shape.launcher.iconSize)
          height: width
          source: visible && root.appLibrary ? root.appLibrary.iconSource(root.currentRow.appIcon) : ""
          sourceSize.width: Math.round(width * Nc.dpr)
          sourceSize.height: Math.round(height * Nc.dpr)
          fillMode: Image.PreserveAspectFit
          asynchronous: true
          smooth: true
        }

        NcLabel {
          width: parent.width
          visible: text !== ""
          text: root.currentDescription
          style: "body"
          wrapMode: Text.Wrap
          color: Tokens.color.red
        }

        Row {
          visible: root.currentChord !== ""
          spacing: Nc.px(Tokens.shape.chamfer.sm)

          Repeater {
            model: root.currentChord ? root.currentChord.split(/\s*\+\s*/) : []

            NcKeyChip {
              required property string modelData

              anchors.verticalCenter: parent.verticalCenter
              label: modelData
            }
          }
        }
      }
    }

    // ---- footer hints, level (main-menu: not on the curved layer) ----

    NcHintBar {
      id: hintBar

      x: Nc.px(Tokens.shape.menuColumn.hintRight) - width
      y: Nc.px(Tokens.shape.menuColumn.hintY) - height / 2
      fx: root.fx
      model: {
        var hints = [{ key: "ENTER", label: strings.t(root.mode === "input" ? "hint.apply" : root.appsGrid ? "hint.launch" : "hint.select") }]
        if (root.appsGrid) hints.push({ key: "PGDN", label: strings.t("hint.group") })
        if (root.appsGrid) hints.push({ key: "DEL", label: strings.t("hint.uninstall") })
        if (!root.dmenuActive && root.activeMenu !== "root") hints.push({ key: "BKSP", label: strings.t("hint.back") })
        hints.push({ key: "ESC", label: strings.t("hint.close") })
        return hints
      }
      onTriggered: function(index) {
        var label = hintBar.model[index].key
        if (label === "ENTER") {
          if (root.mode === "input") root.applyDmenuSelection(root.filterText)
          else if (root.cursorActive) root.openRow(root.selectedIndex)
        } else if (label === "BKSP") {
          root.goBack()
        } else if (label === "PGDN") {
          root.stepGroup(1)
        } else if (label === "DEL") {
          root.requestDeleteSelected()
        } else {
          root.cancel()
        }
      }
    }
  }
}
