# Measurements

Taken with `tools/px.py` from the 1920x1080 screenshots. Coordinates are x,y from the top-left. The PNGs are palette-quantised, so sampled colours are within about ±4 per channel of what the game drew; `design/tokens.json` holds the game's own style values and wins on colour. T02 extends this file; T04 calibrates against it.

## Colours (sampled → token)

| Where | Sampled | Token |
|---|---|---|
| Rule under hub bar (`inventory` x=960, y=76..77) | `#ff6058` | `red` |
| Panel headings (`inventory` WEAPONS) | `#fe5a52` | `red` |
| Menu labels (`main-menu`) | `#f25646` … `#ea3e32` (antialiased, scanlined) | `red` |
| Selected menu item text and frame (`main-menu`) | `#5ef6fe` | `cyan` |
| Key-hint icon (`main-menu` footer) | `#5ef6fe` | `cyan` |
| Active tab text (`graphics`, `inventory`) | `#2cfcfc`, `#2afafe` | `cyanHot` |
| Inactive tab text (`graphics`) | `#cc342c` (thin strokes over red wash) | `red` |
| OFF toggle fill (`graphics`) | `#942c2c` / `#932d2a` | `redDim` |
| ON toggle fill (`graphics`) | `#5cf4fc` | `cyan` |
| Selected list row fill (`journal`) | `#7e2626` | `redRow` |
| Dialog fill as composited (`confirm-save`) | `#461e22` | `redFaint` (`#481D23`) |
| Dialog text | `#fe5a52` | `red` |
| Button label (`inventory` BACKPACK) | `#5aeef6` … `#5ef6fe` | `cyan` |
| Level numeral (`inventory`) | `#2afafe` | `cyanHot` |
| Street-cred label (`inventory`) | `#1eee82` … `#2ef2a6` | `green` |
| Currency (`inventory`) | `#fed63e` | `gold` |
| Objective marker (`journal`) | `#fec63e` | `gold` |
| Cyan banner fill (`level-up`) | `#6acece` | `cyanSoft` |
| Card title (`militech-datashard`) | `#22fefe` | `cyanHot` |
| Computer-screen body text (`messages`) | `#d6eeea` | `paper` |
| Breach protocol accents | `#defe5e`, `#02feea` | `lime`, `teal` |
| Screen top-left corner (`graphics` 10,10) | `#37131c` | `bgRedTop` |
| Screen bottom (`graphics` 960,900) | `#040b0f` | `bgDeep` |
| Hub background (`inventory`) | `#060e12`, `#0a0a12` | `bg` |
| Selector field (`graphics`) | `#1c141c` → `#141424` | `field` → `fieldAlt` |
| Section band (`graphics`) | `#1c0c1c` | `band` |
| Left glass column (`main-menu`) | `#2e1a22` … `#1a1a22` (scanlined) | `glassRed` |

## Geometry: settings screen (`graphics.png`)

| Element | Value |
|---|---|
| Tab strip text centre line | y ≈ 47 |
| Tab key chips `[1]`, `[3]` | x ≈ 450 and x ≈ 1468, about 26 square |
| Label column left edge | x = 505 |
| Control column | x = 935 to 1385 (width 450) |
| Control height | 35 to 37 (use 36) |
| Row pitch | 47 (rows at y = 166, 212/213, 316, 363, 410, 457, 504, 551 …) |
| Toggle halves | x = 935 to 1157 and 1163 to 1385 (222 each, gap 6); 1px brighter outline (`#ed4a43`) on the solid half |
| Section band | x = 490 to 1410, about 40 high, cyan hairline on top; preceded by ~14 extra px of spacing |
| Scrollbar | x ≈ 1444, 3px, red, thumb brighter |
| Side buttons (GAMMA CORRECTION, CONTROL SCHEME) | x ≈ 1490 to 1742, height ≈ 44, pitch ≈ 74, first at y ≈ 468; key chip at the right end |
| DEFAULTS button | centred, x ≈ 860 to 1060, y ≈ 920 to 968 |
| Hint bar | right-aligned ending x ≈ 1828, text centre y ≈ 1000; chip + label pairs, ~28 gap |
| Microtext blocks | top-left around (40..250, 70..140); bottom-left around (50..540, 1000..1030) |

## Geometry: hub bar (`inventory.png`)

| Element | Value |
|---|---|
| Big numeral + caps label | baseline y ≈ 50; "2 LEVEL" starts x ≈ 82, "2 STREET CRED" x ≈ 226 |
| Thin progress under each stat | y ≈ 64, 2px high |
| Tabs | centre line y ≈ 44; key chips at x ≈ 537 and 1386 |
| Rule | y = 76 to 77 (2px), full width with ~50px side margins, glow about 12px |
| Right resources | weight icon + `37/200` from x ≈ 1600; currency from x ≈ 1760 |

## Geometry: menu column (`main-menu.png`)

| Element | Value |
|---|---|
| Glass column | x ≈ 135 to 600, full height (wider than the list; the list is inset) |
| Wordmark | x ≈ 100 to 610, y ≈ 235 to 355 (overhangs the column on the left) |
| Menu items | left edge x ≈ 190; pitch ≈ 56; first item centre y ≈ 464 |
| Selected item frame | x ≈ 178 to 533, height ≈ 50, 1px cyan; hatched chip about 54 wide at x ≈ 330; small glyph block at the right end |
| Version microtext | x ≈ 150, y ≈ 908 |

Values marked ≈ were read from a 1280px view and scaled; T02 replaces them with exact `px.py` readings.
