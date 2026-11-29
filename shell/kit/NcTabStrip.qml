// Caps tabs with a key chip at each end for previous and next. A model entry
// is a string, or { label, icon } for hub tabs. Left/Right move the tab.
pragma ComponentBehavior: Bound
import QtQuick

NcControl {
  id: root

  property var model: []
  property int currentIndex: 0
  // Keys shown in the end chips; empty hides a chip.
  property string prevKey: "1"
  property string nextKey: "3"
  // Type style of the labels: "tab" for settings, "hubTab" for the hub bar.
  property string labelStyle: "tab"
  // Type style of the current tab's label: settings tabs set it a little
  // wider ("tabOn"), the hub bar draws it larger ("hubTabOn"). Empty uses
  // labelStyle.
  property string currentStyle: labelStyle === "tab" ? "tabOn" : ""
  // Distance from one tab's left edge to the next; 0 packs the tabs with a
  // fixed gap instead.
  property real pitch: 0
  // Left edge of each tab from the first one's, for a design that spaces its
  // tabs unevenly; empty uses pitch.
  property var stops: []
  // Width from the outside of one end chip to the outside of the other; 0
  // lets the tabs decide it.
  property real span: 0
  // How far the labels' centre line is under the chips'. A flat strip keeps
  // the one drop; on a lens it depends on the label style, since the lens
  // itself lifts the end chips of a wide strip.
  property real drop: Nc.px(lens ? (Tokens.shape.tabDropLens[labelStyle] ?? 0) : Tokens.shape.tabDrop)
  // One of Tokens.shape.lens: tabs and end chips are sloped and moved the
  // way the curved screen has them there. None keeps the strip flat.
  property var lens: null
  // Slide the focus underline from tab to tab (NcUnderlineSlide), as the hub
  // bar does; settings tabs swap on one frame and do not slide.
  property bool slide: labelStyle === "hubTab"

  readonly property int count: model ? model.length : 0
  readonly property bool spaced: pitch > 0 || stops.length > 0

  signal moved(int index)

  function select(index) {
    if (index < 0 || index >= count || index === currentIndex) return
    currentIndex = index
    moved(index)
  }

  // Hands the current tab's underline to the slide, after the tabs have
  // taken their new styles.
  function placeUnderline() {
    const current = cells.itemAt(currentIndex) as Tab
    if (!current || !current.mark) return
    const p = current.mark.mapToItem(glide, 0, 0)
    glide.moveTo(Qt.rect(p.x, p.y, current.mark.width, current.mark.height))
  }

  onCurrentIndexChanged: if (root.slide) Qt.callLater(root.placeUnderline)

  function usable(index) {
    var entry = model[index]
    // A model that shrank while a step was under way has no entry there.
    return typeof entry === "string" || (!!entry && entry.enabled !== false)
  }

  // The next tab in that direction that is not disabled, wrapping round.
  function step(by) {
    for (let n = 1; n < count; n++) {
      const next = (((currentIndex + by * n) % count) + count) % count
      if (usable(next)) {
        select(next)
        return
      }
    }
  }

  implicitWidth: strip.implicitWidth
  implicitHeight: strip.implicitHeight
  tappable: false

  Keys.onLeftPressed: step(-1)
  Keys.onRightPressed: step(1)

  // A tab cell: `line` is how far its label's baseline is below its top.
  component Tab: NcTilt {
    property real line: 0
    // The tab's focus underline, where the slide comes to rest.
    property Item mark: null

    lens: root.lens
    group: root
    fx: root.fx
  }

  component End: NcTilt {
    id: end

    property int by: 1
    property string key: ""

    anchors.verticalCenter: parent.verticalCenter
    visible: key !== ""
    lens: root.lens
    group: root
    fx: root.fx

    NcControl {
      id: press

      implicitWidth: chip.implicitWidth
      implicitHeight: chip.implicitHeight
      enabled: root.enabled
      activeFocusOnTab: false
      fx: root.fx
      onActivated: root.step(end.by)

      NcKeyChip {
        id: chip

        label: end.key
        color: !press.enabled ? Tokens.color.cyanFaint : press.hovered ? Tokens.color.cyanHot : Tokens.color.cyan
        pressed: press.pressed
      }
    }
  }

  Row {
    id: strip

    spacing: Nc.px(Tokens.shape.controlHeight + (root.spaced ? Tokens.shape.chamfer.md : Tokens.shape.stroke))

    End { id: prev; by: -1; key: root.prevKey }

    Row {
      anchors.verticalCenter: parent.verticalCenter
      anchors.verticalCenterOffset: root.drop
      width: root.span > 0 ? root.span - (prev.width + next.width) - strip.spacing * 2 : implicitWidth
      id: tabs

      // Tabs made so far. A Repeater can count its new items before it has
      // made them (a model set while the window is hidden), so `line` reads
      // this too and is worked out again as each one arrives.
      property int made: 0

      // The baseline the tabs share: a current tab set larger stands on the
      // same line as the others (journal: capitals end at y 51 and 52).
      readonly property real line: {
        let most = 0
        for (let i = 0; i < Math.max(cells.count, tabs.made); i++) {
          const item = cells.itemAt(i) as Tab
          if (item) most = Math.max(most, item.line)
        }
        return most
      }

      spacing: root.spaced ? 0 : Nc.px(Tokens.shape.tabGap)

      Repeater {
        id: cells

        model: root.model

        onItemAdded: {
          tabs.made++
          if (root.slide) Qt.callLater(root.placeUnderline)
        }
        onItemRemoved: tabs.made--

        Tab {
          id: bent

          required property var modelData
          required property int index

          line: caption.y + caption.baselineOffset
          mark: focusLine
          y: tabs.line - line
          implicitWidth: index >= root.count - 1 ? cell.implicitWidth
            : index + 1 < root.stops.length ? root.stops[index + 1] - root.stops[index]
            : root.pitch > 0 ? root.pitch : cell.implicitWidth
          implicitHeight: cell.implicitHeight

          NcControl {
            id: tab

            readonly property bool current: bent.index === root.currentIndex
            readonly property string label: typeof bent.modelData === "string" ? bent.modelData : (bent.modelData.label || "")
            readonly property string icon: typeof bent.modelData === "string" ? "" : (bent.modelData.icon || "")
            readonly property bool lit: current || hovered
            readonly property color ink: !enabled ? Tokens.color.redDark : current ? Tokens.color.cyanHot : hovered ? Tokens.color.cyan : Tokens.color.red

            // The current tab's larger icon stands out to the left of its place.
            readonly property real out: current && icon !== "" && root.currentStyle !== "" ? Nc.px(Tokens.shape.tabIconOut) : 0

            // A click on the part of the icon that stands out belongs to this tab.
            containmentMask: QtObject {
              function contains(point: point): bool {
                return point.x >= -tab.out && point.x < tab.width && point.y >= 0 && point.y < tab.height
              }
            }
            width: bent.width
            height: bent.height
            enabled: root.enabled && root.usable(bent.index)
            activeFocusOnTab: false
            fx: root.fx
            onActivated: {
              root.forceActiveFocus(Qt.MouseFocusReason)
              root.select(bent.index)
            }

            Row {
              id: cell

              x: -tab.out
              // 5 to 7px of ground between icon and label (journal 618..625).
              spacing: Nc.px(Tokens.shape.strokeStrong * 2) + tab.out

              NcIcon {
                // The icon's top stands above the capitals of its label.
                y: Nc.snap(caption.y + caption.baselineOffset - caption.capHeight) - Nc.px(Tokens.shape.tabIconRise)
                visible: tab.icon !== ""
                source: tab.icon
                size: Nc.px(Tokens.shape.tabIconSize)
                color: tab.ink
              }

              NcLabel {
                id: caption

                anchors.verticalCenter: parent.verticalCenter
                text: tab.label
                style: tab.current && root.currentStyle !== "" ? root.currentStyle : root.labelStyle
                color: tab.ink
                glow: root.fx && tab.enabled && tab.lit
                glowColor: Tokens.color.cyan
              }
            }

            // Keyboard focus: a cyan line under the current tab. While the
            // slide carries it to this tab, the slide draws it.
            Rectangle {
              id: focusLine

              anchors.top: cell.bottom
              width: cell.width
              height: Nc.line(Tokens.shape.strokeStrong)
              visible: root.focused && tab.current && !glide.moving
              color: Tokens.color.cyan
            }
          }
        }
      }
    }

    End { id: next; by: 1; key: root.nextKey }
  }

  // Drawn flat over the strip while it moves: on a lens the tabs' own lines
  // are sloped, the moving one is not.
  NcUnderlineSlide {
    id: glide

    anchors.fill: parent
    visible: root.slide && root.focused
  }
}
