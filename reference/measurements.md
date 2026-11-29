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
| Control height | 40 for fields (outline y 163 to 202), 38 for toggle halves; see the T02 tables for `key-bindings` and `sound` (the first reading, 35 to 37, was the fill inside the outline) |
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

## Element tables (T02)

Exact readings with `tools/px.py` (`row`/`col` run lengths and component boxes built on the same pixel data) from the 1920x1080 screenshots. `x, y` is the top-left corner; `w, h` the size in px; text boxes are the ink box of the glyphs, so for all-caps text `h` is the cap height. Colours are the most common ink colour of the element (palette-quantised, ±4). These supersede the ≈ values above where they differ.

### `main-menu`

| Element | x | y | w | h | Colour | Notes |
|---|---|---|---|---|---|---|
| Glass column | 138 | 0 | 461 | 1080 | `#341b22` … `#30191e` | lighter strip x 138..598; 1px brighter edges at x 137 and 599; scanlined |
| Wordmark (yellow ink) | 102 | 234 | 506 | 120 | `#fef202` | cyan offset shadow extends the box to x 120..606, y 252..341 |
| Wordmark sub-numerals | 408 | 327 | 131 | 15 | `#52bed6` | four glyphs, 9 wide, pitch 41 |
| Selected item frame | 178 | 438 | 355 | 54 | `#22fafe` | 2px lines, rotated about 0.3° clockwise: top line y 438 at x=200, 438..439 at x=300, 439..440 at x=520; bottom line 490 at x=200..300, 490..491 at x=400..520 (`tools/px.py col`); bottom-right corner cut 10x11 |
| Selected item text `NEW GAME` | 193 | 455 | 105 | 18 | `#52f2d2` | cap height 17..18 |
| Hatched chip in frame | 331 | 440 | 54 | 50 | `#5ef6fe` | full inner height; 16x5 dash centred at 350,463 |
| Glyph block at frame's right end | 489 | 452 | 28 | 22 | `#36b2ca` | microtext + bars |
| Item 2 text `LOAD GAME` | 193 | 510 | 113 | 19 | `#f25646` | cap height 19 |
| Item 3 text `SETTINGS` | 193 | 566 | 92 | 19 | `#f25646` | |
| Item 4 text `CREDITS` | 193 | 621 | 81 | 20 | `#f25646` | |
| Item 5 text `QUIT GAME` | 193 | 677 | 104 | 19 | `#f25646` | Q tail reaches y 699 |
| Item pitch | | | | 55.5 | | text tops 455, 510, 566, 621, 677 |
| Version rule | 151 | 888 | 439 | 2 | `#6c2c2c` | version text `1.03` at 151,902, 34x14 |
| Rewards box outline | 1324 | 919 | 515 | 41 | `#722222` | 1px; skewed about 1.3° (rises to the left) |
| Rewards count chip | 1332 | 925 | 29 | 30 | `#52f2d2` | 2px cyan outline, numeral 9x14 |
| Rewards label `My Rewards` | 1373 | 932 | 106 | 20 | `#c23e3a` | cap height 15 (mixed case) |
| Hint icon (mouse) | 1743 | 985 | 20 | 33 | `#5ef6fe` | |
| Hint label `Select` | 1773 | 992 | 55 | 19 | `#f25646` | cap height 17; gap icon→label 10 |

### `inventory`

| Element | x | y | w | h | Colour | Notes |
|---|---|---|---|---|---|---|
| Stat `2 LEVEL` | 83 | 29 | 81 | 24 | `#4abec6` numeral `#2afafe` | numeral 24 high, caps label 16 high |
| Stat `2 STREET CRED` | 227 | 30 | 153 | 24 | `#2ef2a6` / `#26be6a` | numeral 14x24 at x 227; label x 252, cap height 16 |
| Tab key chip, left | 522 | 26 | 30 | 30 | `#368e92` outline | right chip at x 1371, same size, `#56e6ee` |
| Tab `JOURNAL` (inactive, icon + label) | 605 | 34 | 85 | 18 | `#e64a46` | label cap height 12..13 |
| Tab `CRAFTING` | 768 | 34 | 90 | 19 | `#ee4e46` | |
| Tab `INVENTORY` (active) | 915 | 25 | 127 | 28 | `#2afafe` | icon 28 high, label cap height 15; glow |
| Tab `MAP` | 1087 | 34 | 55 | 20 | `#fe524e` | |
| Tab `CHARACTER` | 1239 | 34 | 103 | 19 | `#d2423e` | |
| Weight icon + `37/200` | 1604 | 37 | 115 | 21 | `#fe524e` | icon 22x20, text x 1638, digit height 21 |
| Currency glyph + `786` | 1760 | 37 | 80 | 20 | `#fed63e` / `#fe524e` | glyph 30x18 gold, digits red from x 1801 |
| Hub rule | 51 | 74 | 1821 | 2 | `#fe625a` | core y 74..75; glow box y 72..77 |
| Section heading `WEAPONS` | 343 | 162 | 99 | 17 | `#fe5a52` | cap height 17 for all headings |
| Section heading `HEAD` | 1272 | 163 | 51 | 17 | `#fe5a52` | `UPPER BODY` at 1458,162 w 123 |
| Section heading `LOWER BODY` | 1272 | 444 | 116 | 15 | `#fe625a` | `SPECIAL` at 1458,440 w 80 h 17 |
| Section heading `STATS` | 175 | 561 | 60 | 17 | `#fe5a52` | rule under it x 167..666, y 592..593, `#b33832` |
| Section heading `QUICK ACCESS` | 1272 | 769 | 143 | 17 | `#fe5a52` | `CYBERDECK` at 1546,770 w 116 |
| Weapon slot 1 (filled) | 334 | 199 | 333 | 98 | left bar `#d6d2ce` | left bar 10..12 wide, full height; cyan corner triangle 21x21 at 645,275; slot pitch 101 |
| Weapon slot 2 (filled, selected) | 334 | 300 | 333 | 98 | left bar `#1eee82` | |
| Weapon slot 3 (empty) | 334 | 401 | 333 | 98 | brackets `#ff6058`, outline `#51191a` | L brackets 4px thick at the corners; 1px dark outline |
| DPS badge | 287 | 210 | 40 | 35 | `#fe5a52` | second at 288,312; value below |
| Head slot (empty) | 1262 | 199 | 109 | 99 | brackets `#ff6058`, outline `#591a1c` | brackets 4..5px; second slot at y 300; column 2 at x 1449 (w 108) |
| Equipment slot (filled) | 1448 | 300 | 109 | 98 | left bar `#d6d2ce` 11 wide | also 1262,477 and 1262,578; slot pitch 101 |
| Stat row `ARMOR` | 173 | 622 | 83 | 25 | icon `#fe5a52`, label `#de4642` | icon 20x25; label x 205, cap height 13; value at x 349, 17..18 high, `#4eced6`; row pitch 32.5 (y 622, 654, 687) |
| `STATS` button | 421 | 654 | 249 | 56 | outline `#441417`/`#591a1c`, edge bar `#691f1f` | edge bar x 421..428; icon 29x26 at 446,660; label 60x17 at 490,671 `#5ef6fe` |
| `BACKPACK` button | 167 | 806 | 249 | 55 | outline `#601c1d`, edge bar x 167..175 | icon 30x31 at 193,809; label 102x16 at 238,823 `#5aeef6` |
| `CYBERWARE` button | 421 | 806 | 249 | 55 | as BACKPACK, edge bar x 421..428 | icon 28x25 at 446,812; label 117x17 at 490,822 `#5ef6fe`; rule below both at y 894..895 |
| Quick-access slot | 1270 | 807 | 108 | 98 | left bar `#d6d2ce` 12 wide | second at x 1382; slot pitch 112 |
| Quick-access hint + rule | 1270 | 919 | 215 | 15 | `#ff5a52` text 11 high, rule y 932..933 `#8b2b28` | |
| Cyberdeck slot | 1545 | 808 | 109 | 98 | left bar `#d6d2ce` 15 wide, outline `#ff5a52` | rule below at 1546,933 w 108 h 2 |
| Cursor box | 1046 | 705 | 49 | 48 | `#5ef6fe` | 2px outline, 16x5 dash centred |
| Footer hint `ESC Close` | 1786 | 1027 | 81 | 30 | chip `#4abec6`, label red | chip 28x30 |

### `journal`

| Element | x | y | w | h | Colour | Notes |
|---|---|---|---|---|---|---|
| List header frame `MAIN JOBS` | 136 | 225 | 616 | 52 | outline `#5c1c1d` / `#541b1d` | double left edge at x 136 and 145..147; dropdown triangle at x 706..719; bottom-right corner cut |
| List header text | 169 | 240 | 108 | 18 | `#fe5a52` | cap height 18 |
| Selected row (filled) | 266 | 296 | 485 | 77 | fill `#7e2626`, outline `#ff6058`-range | thick left edge x 266..276 `#f94f49`; 1px brighter outline |
| Job-type icon tile (overhangs left) | 190 | 292 | 32 | 80 | `#b23632` | tilted tile outside the row |
| Row icon | 281 | 304 | 45 | 50 | `#efec7f` / `#f0f0f0` | hazard glyph; box ≈ ±3 |
| Row title | 354 | 306 | 130 | 14 | `#6eb6be` | cap height 14 |
| Row subtitle `DANGER: …` | 353 | 351 | 150 | 13 | `#fec63e` | gold; x and cap height ≈ (ink merges with the icon caption at x 330..352) |
| Detail title | 858 | 235 | 197 | 20 | `#fe7266` | cap height 20; hairline under it at y 275 `#4c1413` |
| Objective line 1 (two lines) | 929 | 292 | 495 | 52 | `#56dee6` | cap height 17; line pitch 32; checkbox 22x22 at x 879 |
| Objective line 2 | 929 | 369 | 196 | 17 | `#46b6be` | gold marker 22x22 at 879,367 `#f2b636` |
| Body text block | 867 | 437 | 552 | 480 | `#fe625a` | x-height lines; line pitch 37.5 (tops 437, 474 …); ascender-to-descender 20..22 |
| Scrollbar | 1461 | 437 | 5 | 390 | `#ff6058` | thumb; track continues dimmer to y ≈ 905 |
| Map thumbnail | 1531 | 217 | 282 | 153 | outline `#ff564e` | 1px outline, cut bottom-right corner |
| Thumbnail caption (icon + `AV`) | 1538 | 378 | 43 | 19 | `#fe564e` | cap height 13 |

### `confirm-save`

| Element | x | y | w | h | Colour | Notes |
|---|---|---|---|---|---|---|
| Screen title `SAVE GAME` (icon + text) | 871 | 49 | 181 | 20 | `#a2302c` | text x 919..1051, cap height 20; dimmed by the modal backdrop; bowed rule below at y ≈ 85 |
| Backdrop | 0 | 0 | 1920 | 1080 | `#030406` | whole screen dims to near-black |
| Dialog card | 620 | 299 | 679 | 122 | fill `#471c23`, outline `#ff5f51` | 2px outline (y 299..301, 419..420); cut bottom-right corner about 10px; glow |
| Dialog left lip | 620 | 299 | 46 | 122 | `#6e2522` | lighter strip x 620..665, bright edge `#ff5230` |
| Dialog icon | 707 | 324 | 108 | 65 | `#fe625a` | |
| Dialog text (two lines) | 872 | 305 | 428 | 60 | `#fe5a52` | mixed case; cap height 17; line pitch 28 |
| `CONFIRM` button | 983 | 445 | 163 | 40 | fill `#45161b`, outline `#328e8f` | 1px cyan-dim outline, cut bottom-right; key chip 29x20 at 992,455 `#5ef6fe`; label 73x15 at 1030,458 `#fe5e52` |
| `CANCEL` button | 1151 | 445 | 163 | 40 | as CONFIRM | gap between buttons 5; key chip 29x31 at 1160,449; label 63x14 at 1198,458 |
| List row behind (New Save) | ≈441 | ≈190 | ≈1037 | ≈105 | outline dim red, thumbnail ink `#9c2e2a` | ≈ values: the backdrop dims the outline below what `px.py` separates from noise; next row top edge y 298..299 |
| Cursor box | 935 | 617 | 49 | 48 | `#5ef6fe` | |
| Footer hints | 1477 | 984 | ≈360 | 34 | chips `#338a82` / `#1b7681` (dimmed), labels `#7d221f` | `Select`, `Delete Save`, `Close`; label starts x 1510 and 1620; row is skewed, right end sits ≈ 12 lower |

### `level-up`

Overlay on a bright 3D scene; box edges are ±2 because the fill blends with the scene behind it.

| Element | x | y | w | h | Colour | Notes |
|---|---|---|---|---|---|---|
| Banner plate | 775 | 58 | 528 | 54 | fill `#6acece` … `#7cd9db` | solid cyan-soft fill; cut bottom-right corner; brighter 2px edge `#5cf8ff` on the right end (x 1257..1302 at y 85) |
| Banner icon (up triangle) | 790 | 74 | 26 | 23 | `#050a03` | dark ink on the plate |
| Banner numeral + `LEVEL UP!` | 832 | 76 | 141 | 19 | `#050a03` | numeral 11x19 at x 832; text x 873..972, cap height 17 |
| Banner right emblem | ≈1228 | ≈66 | ≈28 | ≈38 | `#62c9cd` | tone-on-tone, ≈ values |
| Hex cluster left of banner | 648 | 57 | 95 | 86 | `#7ababa` | outline hexagons with chevrons |
| Sub-row chip 1 | 786 | 123 | 22 | 22 | `#32fefe` | square chip, diagonal split |
| Sub-row text `ATTRIBUTE POINTS: 1` | 817 | 125 | 166 | 18 | `#5efafe` | cap height 13, numeral 18 |
| Sub-row chip 2 + `PERK POINTS: 1` | 1033 | 123 | 153 | 23 | `#32fefe` | text x 1066; item gap 50 |
| Prompt `OPEN PERKS` | 1129 | 168 | 126 | 18 | `#fe5a52` | cap height 18 |
| Prompt key chip | 1265 | 160 | 37 | 36 | `#5aeaf2` | 2px outline, letter 11x18 |
| Minimap frame | 1627 | 44 | 231 | 219 | outline `#5efafe`, fill `#0c0c14` | 1..2px outline |
| Minimap label bar `AREA: PUBLIC` | 1627 | 263 | 226 | 28 | fill `#5cf8ff`, dark ink | cap height 13; bright rule y 263..268 above text band |
| Clock text under minimap | 1643 | 297 | 55 | 13 | `#32fefe` | cap height 13 |
| Quest title | 1527 | 394 | 111 | 17 | `#fa4e42` | cap height 17 |
| Quest objective (marker + text) | 1548 | 425 | 114 | 23 | `#fabe36` | gold; mixed case, cap height 17 |

### `incoming-call`

Overlay on a bright scene; edges ±2.

| Element | x | y | w | h | Colour | Notes |
|---|---|---|---|---|---|---|
| Caption `INCOMING CALL` | 812 | 407 | 142 | 15 | `#fe5e56` | cap height 15 |
| Caller plate | 811 | 432 | 287 | 52 | outline `#ff5c54`, fill dark red | thick left edge x 811..819; 1px outline; cut bottom-right; glow |
| Caller plate content (icon + name) | 838 | 447 | 237 | 22 | `#fe6e66` | phone icon 22 wide, name from x 876, cap height 22 |
| Holo tile left of plate | 756 | 385 | 38 | 92 | `#ba5e62` | perspective-skewed portrait tile; small glyph 25x41 at 718,383 `#fe6e66` |
| Answer prompt (key chip + `ANSWER`) | 826 | 504 | 150 | 29 | chip `#fe5e56`, label `#5aeef6` | chip 30x29; label starts x ≈ 866, cap height ≈ 16 (soft against the bright scene) |
| Caller card name (top-left) | 16 | 41 | 150 | 29 | `#5aeef6` | icon 20 + name, cap height 14 |
| Caller portrait frame | 43 | 72 | 222 | 222 | outline `#ff5c54`, fill `#e74b44`-range | 1px outline; right edge x 263..264; cut corners |
| Ticker text (top) | 708 | 60 | 501 | 16 | `#3ea2aa` | cap height 13; microtext line above it |

### `key-bindings`

| Element | x | y | w | h | Colour | Notes |
|---|---|---|---|---|---|---|
| Tab key chip, left | 436 | 30 | 29 | 30 | `#52f6ee` | right chip x 1455 |
| Tabs (inactive) | 509 | 38 | 903 | 18 | `#fe5a4e` | cap height 16..17; starts x 509, 596, 717, 840, 956, 1033, 1155; gap between labels 23 |
| Tab `KEY BINDINGS` (active) | 1277 | 36 | 135 | 20 | `#2efefe` | cap height 17, glow adds 3 |
| Section rule | 484 | 165 | 926 | 2 | `#2e8b91` | brightest x 616..1303, fades at both ends |
| Section header band | 484 | 167 | 926 | 38 | `#21111b` | text `Braindance` 100x18 at 497,176, `#eef2e2`, cap height 14 |
| Row label | 506 | 223 | 224 | 20 | `#fe5a4e` | mixed case; cap height 14, x-height 10; row pitch 47 |
| Row field | 935 | 220 | 450 | 40 | fill `#15121f`, outline `#4f141a` / `#691317` | 1..2px outline; cut bottom-right corner |
| Key glyph in field | 1145 | 225 | 30 | 29 | `#56eaee` | centred at x 1160 |
| Scrollbar thumb | 1442 | 169 | 5 | 156 | `#f24d46` | track runs to y ≈ 830 |
| Side button `GAMMA CORRECTION` | 1491 | 471 | 255 | 43 | outline `#551115` / `#4d1216` | label + chip 211x30 at 1520,475 `#52f6ce`; second button y 544..587 (pitch 73) |
| `DEFAULTS` button | 860 | 918 | 200 | 52 | outline `#691317` | label 98x17 at 911,935 `#5af6fe`; cut bottom-right |
| Footer hints | 1426 | 978 | 401 | 40 | chips `#3ab6d6`…`#5af6fe`, labels `#de3e32` | `Close` 81 wide, `Restore Defaults` 181 wide at 1532, `Select` icon 20x33 at 1743 + label 53x17 |
| Cursor box | 323 | 544 | 54 | 53 | `#5af6fe` | same position on `sound` |

### `sound`

Tabs, section rules, side buttons, `DEFAULTS` and footer match `key-bindings` (active tab is `SOUND`, 509,36, 70x20 `#2efefe`).

| Element | x | y | w | h | Colour | Notes |
|---|---|---|---|---|---|---|
| Selector field | 935 | 218 | 450 | 40 | outline `#671619` | arrows 19x21 at x 965 and 1335 `#42b2be`; value text 143x17 at 1089,228 `#56e6ee` (mixed case, cap height 14); small red underline tick below the value |
| Slider field | 935 | 324 | 450 | 40 | outline `#4b131a` | row pitch 47 |
| Slider handle | 1344 | 322 | 41 | 41 | `#dd4643` | solid red, cut bottom-right; at 100% it sits flush right |
| Slider value text | 1145 | 336 | 29 | 15 | `#56e6ee` | digit height 15, centred at x 1160 |
| Toggle, `OFF` selected | 935 | 616 | 222 | 38 | fill `#932d2a`, outline `#ff6f64` | label 29x15 at 1032,627 `#fe6e66`; cut bottom-left |
| Toggle, `ON` unselected | 1162 | 616 | 223 | 38 | fill `#091c1e` | dim label; gap between halves 5 |
| Toggle, `ON` selected | 1162 | 768 | 223 | 39 | fill `#5ef6ff` | dark label ink; cut bottom-right; glow below |
| Toggle, `OFF` unselected | 935 | 768 | 222 | 39 | fill `#190c10` | |
| Scrollbar thumb | 1442 | 169 | 5 | 563 | `#f24d47` | |
