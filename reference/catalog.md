# Screenshot catalogue

Text index of every image in `reference/screenshots/` (101 files, 1920x1080, 256-colour palette PNGs). Entry name = file name without `.png`. Written from a 1280px downscale by a vision model and spot-checked; treat it as an index for choosing references, and always open the actual PNG before implementing from it.

# Catalogue part aa (34 images)

Shared notes: the character-creation and hub screens share one frame: near-black background with deep red tint, a thin red 1px rule across the top that bows slightly (screen curvature), a short cyan underline segment centred under the title, red dotted vertical edge rails, tiny protocol microtext top-left, and a cyan square cursor.

### appearance
- **Kind:** menu-fullscreen
- **Shows:** Character creator "SET V'S APPEARANCE": left column of preset portrait tiles, 3D head in the centre, right column of option rows with left/right arrows.
- **Components:** breadcrumb/title-strip, arrow-selector, list-row, scrollbar, grid-tile, footer-hints, key-hint, primary-button, secondary-button, cursor, decorative-microtext, tag/badge, background-art
- **Palette:** labels and values coral-red, title and key hints cyan, colour-swatch chips inline, row fill dark maroon, panel bg near-black red tint, warning icon red
- **Shape language:** Rows are dark maroon bars with thin red 1px outline. Each has a lower strip with a left arrow, an optional centre grid icon and a right arrow, in three separate cells. Cut bottom-right corners on buttons. Thin red scrollbar with a brighter thumb. Cyan square cursor with a dash glyph.
- **Typography:** Uppercase squarish condensed sans. Title large cyan, subtitle tiny coral, row labels medium, values right-aligned.
- **Desktop relevance:** settings-panel, theme/wallpaper picker, launcher-menu. Priority: **medium**
- **Details worth copying:** Option row = label and value on top, then a separate three-cell arrow strip beneath. Footer buttons are dark maroon bars with a boxed key glyph (ESC, F) followed by coral label. The title icon sits in a cyan square left of the title.

### archived-conversation
- **Kind:** dialog
- **Shows:** In-world HUD with a modal text card "ARCHIVED CONVERSATION" listing chat lines, with a Close hint beneath. Full HUD is visible behind it.
- **Components:** modal, card, text-block, scrollbar, key-hint, primary-button, toast, minimap, quest-tracker, progress-bar, icon-button, decorative-microtext
- **Palette:** card bg very dark navy-purple, border and title cyan, body text light cyan, HUD elements coral-red, street-cred bar green, quest marker yellow
- **Shape language:** Card has a thick cyan left edge bar with small notches, thin cyan outline, cut top-right corner, and a thin cyan scrollbar on the right. Title has a divider line below. Close button has a cyan outlined key square plus cyan label.
- **Typography:** Mixed-case body at small-medium size, uppercase bold-ish title with a yellow icon at left.
- **Desktop relevance:** dialog/auth-prompt, notification-toast, window-frame. Priority: **medium**
- **Details worth copying:** The thick left accent bar with step notches marks the modal. The job-updated toast at left uses a yellow icon plus uppercase label and a larger coral subtitle.

### attention
- **Kind:** notification
- **Shows:** Red translucent "ATTENTION" panel over a 3D scene showing a Trauma Team membership card, with a subtitle line at the bottom.
- **Components:** card, tag/badge, logo, decorative-microtext, toast, text-block, key-hint
- **Palette:** panel fill translucent coral-red, text and rules dark red-black, subtitle name coral and speech cyan
- **Shape language:** Solid red left tab, 1px bright outline, cut bottom-right corner, a nested wide banner bar for "TRAUMA TEAM" with logo, and tiny microtext columns.
- **Typography:** Uppercase wide squarish sans for the headline, tiny technical microtext, mixed-case subtitles.
- **Desktop relevance:** notification-toast, dialog/auth-prompt. Priority: **medium**
- **Details worth copying:** Alert style is an inverted fill: red solid panel with dark text, a header strip with the "!" icon and label, and a brand mark top-right. A small status line under the banner reads in red on dark.

### attributes
- **Kind:** menu-fullscreen
- **Shows:** "CUSTOMIZE ATTRIBUTES" with a left info card describing Reflexes and a right list of five attributes with minus/plus steppers.
- **Components:** breadcrumb/title-strip, selected-row, list-row, arrow-selector, tag/badge, card, text-block, secondary-button, footer-hints, key-hint, cursor, logo, decorative-microtext
- **Palette:** coral-red rows, selected row filled solid coral with lighter text, values and info body cyan or white-pink, MIN/MAX LEVEL badges outlined red, bg near-black red
- **Shape language:** Rows with a cut bottom-right corner and 1px red outline. The stepper strip is below each row with "-" and "+" end cells and a boxed number. Left card has a thick red left edge and a cut corner. Badges are small outlined rectangles.
- **Typography:** Uppercase title, mixed-case attribute names centred in rows, tiny uppercase badges. Large "POINTS AVAILABLE 0" in a framed box.
- **Desktop relevance:** settings-panel, hub-overlay, system-monitor. Priority: **medium**
- **Details worth copying:** Selected row = flat coral-red fill rather than an outline. The stepper is its own bar: minus cell, value cell with 1px border, plus cell.

### backpack
- **Kind:** hub-tab
- **Shows:** Inventory tab "BACKPACK" with component grid at left, a filter icon row, and a grid of weapon cards.
- **Components:** tab-bar, breadcrumb/title-strip, grid-tile, card, selected-row, tag/badge, icon-button, section-header, key-hint, cursor, decorative-microtext, progress-bar
- **Palette:** tabs coral with the active tab cyan, level cyan, street cred green, currency yellow, cards dark navy, equipped cards teal-green tint, red-filled card for selected or locked
- **Shape language:** Top bar has a thin 1px red rule with the active tab label breaking through it, plus a sub-label centred below. Item cards have a cut bottom-right corner, a coloured 4px left edge (green for equipped, white or grey otherwise), and a faint plus-grid background texture.
- **Typography:** Uppercase small tabs, tiny uppercase item class labels, coral section headers.
- **Desktop relevance:** hub-overlay (fullscreen tabs), app-grid/dock, file-manager. Priority: **high**
- **Details worth copying:** Active tab gets a diamond icon, brighter label and cyan colour, and numbered cyan square bumper hints "1" and "3" sit at each end of the tab row. A faint crosshair-plus pattern tiles the empty area.

### bank-account
- **Kind:** other
- **Shows:** Dialogue scene with floating translucent red data cards (bank accounts, bodyguard report) hovering around a seated NPC. Subtitles at the bottom.
- **Components:** card, minimap, quest-tracker, tag/badge, logo, decorative-microtext, toast, text-block
- **Palette:** cards translucent coral-red with dark red text, HUD cyan top-left, quest yellow marker, subtitles cyan on dark
- **Shape language:** Stacked offset cards with cut corners (top-left and bottom-right), 1px bright outlines, a solid red header strip, overlapped layering, and slight perspective skew. A cyan-outlined minimap with a cut corner.
- **Typography:** Uppercase tiny data headings, mixed-case small body, a big mono-ish number on the final card.
- **Desktop relevance:** notification-toast, window-frame, wallpaper. Priority: **low**
- **Details worth copying:** Layered card stack shows depth through 8-12px offsets with semi-transparent fills. A tiny ticker line of microtext runs along the top.

### body-type
- **Kind:** menu-fullscreen
- **Shows:** Character creator "BODY TYPE" with two 3D models side by side and the selected one framed in a tall red panel.
- **Components:** breadcrumb/title-strip, selected-row, card, footer-hints, key-hint, cursor, decorative-microtext, background-art
- **Palette:** selected panel translucent coral-red with a bright coral left and right edge, text red, title cyan, bg near-black with maroon hex-code wallpaper
- **Shape language:** Tall vertical panel with thick bright edge bars on the left and right, a cut bottom-right corner, tiny microtext columns inside, and a faint grid. Unselected option has no frame.
- **Typography:** Uppercase title large cyan, subtitle two lines tiny coral, microtext everywhere.
- **Desktop relevance:** login/title-screen, theme/wallpaper picker, lock-screen (user picker). Priority: **medium**
- **Details worth copying:** Selection state is shown by fill and edge bars only, with no checkmark. Footer hints sit bottom-right in the order SELECT, BACK.

### braindance-editor
- **Kind:** hud
- **Shows:** Braindance editing view: scene rendered as red/cyan scanline columns, HUD with a layer label, a timeline scrubber, a teal tutorial card, and subtitles.
- **Components:** tutorial card (card), toast, progress-bar, decorative-microtext, quest-tracker, key-hint, text-block
- **Palette:** header coral-red, "VISUAL" yellow, tutorial card teal-green with a bright left edge, subtitles cyan, scene red/teal vertical striping
- **Shape language:** Tutorial card has a thick green left bar, a cut bottom-right corner, and a bright 1px outline. A vertical timeline on the left, tick marks and a thin crosshair ring reticle. Scene shows a vertical scanline dot-matrix effect.
- **Typography:** Uppercase headings, mixed-case body, tiny numeric readouts.
- **Desktop relevance:** loading/progress, notification-toast, wallpaper. Priority: **low**
- **Details worth copying:** Tutorial card = teal gradient fill, bold uppercase title in a lighter header strip, body in white. A vertical-lines dither overlay could serve as a lock-screen effect.

### breach-protocol
- **Kind:** terminal-ui
- **Shows:** Netrunning "BREACH PROTOCOL" in yellow-lime on black: time bar, buffer, code matrix, sequence panel, and a help card.
- **Components:** section-header, card, progress-bar, corner-brackets, grid-tile, tooltip, key-hint, footer-hints, decorative-microtext, tag/badge, selected-row
- **Palette:** lime/yellow-green primary for lines and text, dark green-black panel fill, cyan help card, highlighted keywords amber, selected row blue-grey, bg black
- **Shape language:** Large outer frame of multiple concentric thin lines, cyan corner brackets on the buffer and the matrix panel, lime header bar with a solid fill and dark text, a thick lime underline for the progress bar. Help card has a thick teal left edge and a cut bottom-right corner.
- **Typography:** Uppercase squarish sans, large hex pairs (55, 1C, BD, E9) in mono-like spacing, tiny microtext captions.
- **Desktop relevance:** terminal, dialog/auth-prompt, loading/progress. Priority: **high**
- **Details worth copying:** Netrunner palette flips red to lime for hacking contexts: a good alternate "terminal" accent. Panel headers are solid lime bars with dark text, with a small logo at left. Row highlight in the matrix is a flat grey-blue band.

### breaching
- **Kind:** loading-or-title
- **Shows:** Cyberpunk 2077 logo in black brush lettering over a glitchy teal and red scanline wallpaper, "BREACHING..." in a small box at the bottom.
- **Components:** logo, background-art, progress-bar, decorative-microtext, cursor
- **Palette:** teal-cyan and hot red neon streaks, black logo, status box cyan text with a red outline
- **Shape language:** Perspective-tilted plane of scanlines, red glowing bars, scratches, a small rectangular status box with a thin red 1px outline and an attached lower microtext strip.
- **Typography:** Hand-brushed logo, tiny year digits spaced out below. Status uppercase cyan.
- **Desktop relevance:** boot-splash, login/title-screen, loading/progress, wallpaper. Priority: **high**
- **Details worth copying:** Boot status is a small outlined box with a cyan "BREACHING..." label plus a thin red line below. Backdrop uses scratches and dust overlays over horizontal scanlines.

### call
- **Kind:** hud
- **Shows:** Dialogue scene with an incoming call avatar for Jackie top-left, dialogue option chip, an NPC name label, and subtitles.
- **Components:** avatar-frame, tag/badge, logo, text-block, key-hint, quest-tracker, decorative-microtext
- **Palette:** red frame on the avatar, name label coral, dialogue option yellow fill with dark text, subtitle name coral and text cyan, HUD cyan accents
- **Shape language:** Avatar frame with cut top-right and bottom-left corners and a red outline with glow. Dialogue option is a yellow chip with a pointed right end. Role tag outlined coral with a key box.
- **Typography:** Large coral NPC name in mixed case, tiny upper tags, subtitles medium.
- **Desktop relevance:** notification-toast, dialog/auth-prompt, top-bar/HUD. Priority: **medium**
- **Details worth copying:** Call avatar = photo in a red-outlined frame with an icon plus uppercase name above. Interaction prompts are a role tag, a boxed key, then a yellow chip.

### camera
- **Kind:** other
- **Shows:** Photo mode with a red grid overlay, a category tab strip, and a settings list (camera type, preset, field of view, rotate). Controller button hints at the bottom.
- **Components:** tab-bar, arrow-selector, slider, list-row, selected-row, footer-hints, key-hint, icon-button, decorative-microtext
- **Palette:** coral-red text and outlines, selected row filled red-maroon, slider thumb coral, bumper hints cyan, scene bg real-world colours
- **Shape language:** Tabs are dark bars with icons and a cut corner. The active tab is filled red. Rows are thin 1px outlined bars with arrows in a triangle shape. Slider has a flat coral thumb with a number. Dotted red crosshair guide lines.
- **Typography:** Uppercase small labels, values centred, hint labels mixed case.
- **Desktop relevance:** settings-panel, OSD, theme/wallpaper picker. Priority: **medium**
- **Details worth copying:** Slider = thin line with a rectangular coral thumb that holds the number. Triangular arrows are solid on the selected row and outline-only on others.

### character-data
- **Kind:** menu-fullscreen
- **Shows:** Character creator "SUMMARY": a tall data card with alias, backstory, attribute list with icons, a fingerprint graphic and a biometric barcode.
- **Components:** breadcrumb/title-strip, card, section-header, text-block, icon-button, tag/badge, footer-hints, key-hint, scrollbar, decorative-microtext, cursor
- **Palette:** card bg dark maroon, headers coral, body text cyan, "ACCESS GRANTED" tags dim red, fingerprint cyan, barcode red
- **Shape language:** Card has a thick red left edge with a notch, cut bottom-right corner and top-left bracket. Section rows are separated by thin 1px lines and each header has a right-aligned tiny tag.
- **Typography:** Uppercase section headings, mixed-case body in cyan, small numerals before attribute names.
- **Desktop relevance:** settings-panel, lock-screen (user info), hub-overlay. Priority: **medium**
- **Details worth copying:** Every section header carries a faint right-aligned status tag ("ACCESS GRANTED"). A Confirm button is paired with Back in a pair of bars at the bottom right.

### character-database
- **Kind:** hub-tab
- **Shows:** Journal tab "DATABASE": a collapsible category list at left with NEW badges, and a 3D character with a biography text block at right.
- **Components:** tab-bar, breadcrumb/title-strip, list-row, selected-row, section-header, tag/badge, icon-button, text-block, scrollbar, cursor, key-hint, decorative-microtext, background-art
- **Palette:** category labels cyan, rows dark maroon with a coral border, selected row filled solid coral, bio text coral-red, NEW tags yellow, tab bar red with the active tab cyan
- **Shape language:** Section headers are wide outlined bars with a chevron-down at the right and cut corner. Child rows are indented with a small red document icon at left. The thin red vertical scrollbar has a bright thumb.
- **Typography:** Uppercase for list labels in cyan, name heading uppercase coral, bio in mixed case coral.
- **Desktop relevance:** hub-overlay, file-manager, settings-panel. Priority: **high**
- **Details worth copying:** Tree view is expressed as section-header bar then indented rows with a small icon in a skewed tile. Yellow "NEW" pills follow labels. Selected row is solid coral fill with white text.

### character-summary
- **Kind:** dialog
- **Shows:** Character creator summary view with a small "BIOMONITOR PANEL, COMPLETE 100%" card floating at the right of the 3D model.
- **Components:** card, progress-bar, tag/badge, decorative-microtext, cursor, footer-hints, key-hint
- **Palette:** card maroon-red fill with a solid bright coral left edge, text red/coral, bg near-black red
- **Shape language:** A wide card with a thick coral left stripe, a cut bottom-right corner, and a thin 1px outline. Percentage tiny at right bottom. Microtext at top-left of the card.
- **Typography:** Uppercase title at medium size, small status word, tiny percent figure.
- **Desktop relevance:** notification-toast, loading/progress, dialog/auth-prompt. Priority: **medium**
- **Details worth copying:** A minimal status card: bold uppercase title, one-word status, right-aligned percentage at the bottom. The thick left bar doubles as the progress/state accent.

### circle-menu
- **Kind:** hud
- **Shows:** Radial weapon wheel with weapon cards arranged around a circle, a left "STATUS EFFECTS" header and a right "SELECTED ITEM" detail card.
- **Components:** card, grid-tile, tooltip, section-header, tag/badge, key-hint, progress-bar, minimap, decorative-microtext
- **Palette:** cards dark navy with a red or green left edge, section titles cyan, detail card dark purple with coral labels and a green-cyan stat block, red wheel ring lines
- **Shape language:** Cards have a cut bottom-right corner and a coloured left bar. Thin concentric ring with a connecting curve leading to the centre. Detail card is tilted slightly in perspective, with a thin 1px outline.
- **Typography:** Uppercase small labels, a large stat number "50.4 DPS", body mixed case.
- **Desktop relevance:** app-grid/dock, launcher-menu, power-menu. Priority: **medium**
- **Details worth copying:** The radial layout places cards at 8 positions and a faint ring connects them. The selected card gets a red outline and a thin line to the centre. Background is blurred and darkened with a red tint.

### combat-basics
- **Kind:** tutorial-card
- **Shows:** A training terminal in the scene with a big "Combat Basics" frame, a teal tutorial toast at bottom-left, and a "Begin training" prompt.
- **Components:** card, toast, key-hint, tag/badge, minimap, quest-tracker, corner-brackets, text-block, decorative-microtext
- **Palette:** in-world sign cream-white with a cut corner, tutorial toast teal-green with a bright left bar, prompt chip yellow-amber with dark text, HUD coral and cyan
- **Shape language:** The sign has a thin double outline and a cut bottom-right corner. Prompt chip is yellow with a pointed right end and a power icon. A "MODULE" tag is a red outline with a cut left corner.
- **Typography:** Large rounded mixed-case title for the in-world sign, uppercase header on the toast, mixed-case body.
- **Desktop relevance:** notification-toast, dialog/auth-prompt, window-frame. Priority: **medium**
- **Details worth copying:** The toast has a darker header strip with a bold uppercase title above a lighter body. Interaction prompt sequence: red tag, cyan key, yellow chip.

### computed-tomography
- **Kind:** terminal-ui
- **Shows:** In-world ripperdoc medical screens in monochrome white on black: skeleton scan, item list, tab strip along the bottom, secondary panel with X-ray.
- **Components:** tab-bar, grid-tile, list-row, selected-row, decorative-microtext, card, text-block
- **Palette:** white and grey on black, active tab filled white, thumbnails grey
- **Shape language:** Heavily rounded bezel with a cut top-left and a notch at top. Tabs are chamfered rectangles with a thin horizontal line texture. List icons are grey hexagon-ish tiles with a cut corner.
- **Typography:** Uppercase tiny condensed mono labels, small codes next to icons.
- **Desktop relevance:** terminal, system-monitor, window-frame. Priority: **low**
- **Details worth copying:** A monochrome white-on-black variant for "other machines": active tab is inverted to a white fill with black text. Tab strip at the bottom uses striped grey tiles.

### configuring-system
- **Kind:** loading-or-title
- **Shows:** First-person scan overlay with a red bordered frame, "SCANN_OPT" tag at top-left, and a "CONFIGURING SYSTEM... 100%" status block at right.
- **Components:** corner-brackets, tag/badge, progress-bar, decorative-microtext, toast
- **Palette:** coral-red lines and text on a red-tinted darkened scene, label tag solid red
- **Shape language:** Thin 1px frame inset with curvature at the corners, tick marks at the edges, scanline overlay over the entire view, a small solid red label with a cut corner.
- **Typography:** Uppercase tiny mono-like text, a progress label medium.
- **Desktop relevance:** loading/progress, boot-splash, lock-screen. Priority: **medium**
- **Details worth copying:** A full-screen frame with curved edge lines and edge tick marks plus a stacked log of status lines at the lower right. Scanline overlay plus a red tint.

### confirm-save
- **Kind:** dialog
- **Shows:** "SAVE GAME" screen with a confirmation modal "Are you sure you want to overwrite this save?" and Confirm/Cancel buttons.
- **Components:** modal, primary-button, secondary-button, key-hint, list-row, card, cursor, footer-hints, breadcrumb/title-strip, decorative-microtext
- **Palette:** modal fill solid coral-red with a lighter red left edge, text pink-white, buttons dark with cyan key box and cyan text, bg almost black
- **Shape language:** The modal has a cut bottom-right corner and a vertical left lip. Buttons have a thin outline with a cut bottom-right corner and a boxed key glyph. Slight bow in the top rule.
- **Typography:** Mixed-case body in the modal, uppercase buttons, title uppercase centred.
- **Desktop relevance:** dialog/auth-prompt, power-menu, notification-toast. Priority: **high**
- **Details worth copying:** Confirm dialog = solid coral card with an icon at left, two stacked lines of text, and buttons sit below the card in dark with cyan outline. The whole backdrop dims to near-black.

### contacts
- **Kind:** menu-fullscreen
- **Shows:** Phone "CONTACTS" list over a heavily darkened and blurred scene: a list of four names with the second one highlighted cyan, and a hologram contact icon at left.
- **Components:** breadcrumb/title-strip, list-row, selected-row, icon-button, key-hint, footer-hints, decorative-microtext, background-art
- **Palette:** list text coral, selected row filled cyan with dark text, header bar maroon, bg blurred dark red
- **Shape language:** Header is a flat maroon bar with a cut right end. Selected row has a cut bottom-right corner. Small list-bullet icons at the left of each row. A thin red divider line above the footer.
- **Typography:** Uppercase medium labels, title small uppercase, key hints small.
- **Desktop relevance:** launcher-menu, power-menu, dialog/auth-prompt. Priority: **high**
- **Details worth copying:** Selected row flips to solid cyan with dark text (contrast with the red unselected rows). Footer hints are a cyan-bordered key glyph, then coral label, right-aligned.

### control-scheme
- **Kind:** menu-fullscreen
- **Shows:** Controller diagram outline in red with leader lines to labels, cyan button glyphs, and a Close hint.
- **Components:** breadcrumb/title-strip, icon-button, key-hint, text-block, footer-hints, cursor
- **Palette:** controller outline and labels coral-red, leader lines cyan, button glyph icons cyan, bg near-black
- **Shape language:** Thin 1px red outline drawing, angled cyan leader lines with 45-degree kinks, circular and rounded glyphs.
- **Typography:** Mixed-case small labels, right-aligned on the left and left-aligned on the right, uppercase small title.
- **Desktop relevance:** settings-panel, icons. Priority: **low**
- **Details worth copying:** Leader lines use a diagonal then horizontal run in cyan. Icons sit inline after each label as small cyan glyph badges.

### controls
- **Kind:** menu-fullscreen
- **Shows:** Settings "CONTROLS" page: top tab strip, sliders, ON/OFF toggles, section headers, side shortcut buttons, and a DEFAULTS button.
- **Components:** tab-bar, slider, toggle-on-off, section-header, list-row, scrollbar, secondary-button, key-hint, footer-hints, cursor, decorative-microtext
- **Palette:** labels coral-red, values cyan, active tab cyan, slider thumbs coral, ON/OFF buttons coral (active) and dark green-teal (inactive), bg dark red-black
- **Shape language:** Slider track is a dark bar with a 1px outline and a cut corner thumb in coral. Toggle is two joined cells, the active filled coral. Section header is a text label with a thin cyan rule beneath. Thin vertical scrollbar at the right of the list.
- **Typography:** Mixed-case row labels, uppercase tabs, centred numbers in cyan.
- **Desktop relevance:** settings-panel. Priority: **high**
- **Details worth copying:** The ON/OFF toggle shows both options side by side, with the active one solid coral and the inactive muted teal. The tab strip has numbered cyan bumper boxes "1" and "3" at the ends. Shortcut buttons at right are outlined with cut left corners and a key box.

### crafting-blocked
- **Kind:** hub-tab
- **Shows:** Crafting tab with an item grid, a selected weapon "DR5 NOVA" large preview, a stats panel, requirements tiles, and a disabled "BLOCKED" button.
- **Components:** tab-bar, grid-tile, selected-row, card, primary-button, tag/badge, section-header, text-block, key-hint, cursor, scrollbar, progress-bar
- **Palette:** tabs coral with active cyan, item name green (uncommon rarity), stats cyan, tiles dark red, requirement tiles dark green outline, disabled button dark maroon with grey-red label
- **Shape language:** Sub-tabs with cut top corners on the active tab, grid tiles with a coloured 4px left edge, cut bottom-right corner on cards, thin red vertical scrollbar, plus-grid background texture.
- **Typography:** Uppercase headings, mixed-case small stats with large DPS number, tiny micro model-line labels.
- **Desktop relevance:** hub-overlay, file-manager, app-grid/dock. Priority: **high**
- **Details worth copying:** Disabled button looks like the primary button but dark red with a slashed icon and a dim label. Rarity colours the item name. Left edge bar colour of each tile encodes state.

### crafting
- **Kind:** hub-tab
- **Shows:** Same Crafting tab with "M-10AF LEXINGTON" selected and an active teal "CRAFT" button.
- **Components:** tab-bar, grid-tile, selected-row, card, primary-button, tag/badge, section-header, text-block, key-hint, cursor, scrollbar
- **Palette:** active button teal with cyan text and a cyan outline, item name white (common), stat text cyan, tiles dark red, tab bar coral with cyan active tab
- **Shape language:** The CRAFT button has chamfered left and right ends, a thin lighter inner line and small corner ticks. Grid tiles with a cut corner, thick bright left bars. Selected tile has a thin red outline.
- **Typography:** Uppercase headings, mixed-case stats, large "71.6 DPS" figure with a smaller decimal.
- **Desktop relevance:** hub-overlay, file-manager, app-grid/dock, primary-button reference. Priority: **high**
- **Details worth copying:** Compare against crafting-blocked: the primary action is teal with chamfered ends, and its disabled state turns maroon. Item name colour is the rarity cue.

### credits
- **Kind:** loading-or-title
- **Shows:** Scrolling credits over the neon red and teal wallpaper: role labels right-aligned in teal, names in bold white.
- **Components:** text-block, key-hint, footer-hints, background-art, section-header
- **Palette:** role labels teal-cyan, names white, header text light cyan-white, hints coral with outlined boxes, bg red and teal glitch art
- **Shape language:** Perspective-tilted plane of red scanline bars and dot matrices. Hint keys in rounded outlined squares. No panels.
- **Typography:** Uppercase, two-column credits (small light label, bold name), larger section headings.
- **Desktop relevance:** wallpaper, login/title-screen, boot-splash. Priority: **low**
- **Details worth copying:** Two-column credits layout with a right-aligned light label column and a bold white name column. The wallpaper's red bars and cyan grid make a good lock-screen backdrop.

### cyberware-tutorial
- **Kind:** tutorial-card
- **Shows:** Split layout: left dark panel with a green "CYBERWARE" tag, explanatory paragraphs, a screenshot thumbnail, and Continue hint; right shows the in-world scan screen.
- **Components:** tag/badge, text-block, card, key-hint, background-art, decorative-microtext
- **Palette:** left panel dark purple-black with a soft fade, title tag teal-green fill, body white-cyan, thumbnail red, continue hint cyan
- **Shape language:** Title tag is a solid teal chamfered rectangle. Left panel fades horizontally into the scene. The thumbnail has a thin red outline.
- **Typography:** Uppercase title tag, mixed-case body in a medium weight, CONTINUE uppercase cyan.
- **Desktop relevance:** dialog/auth-prompt, notification-toast. Priority: **medium**
- **Details worth copying:** The tutorial layout uses a gradient fade from solid dark to transparent rather than a bordered panel. The key box before CONTINUE is cyan outlined.

### cyberware
- **Kind:** hub-tab
- **Shows:** Cyberware shop screen with a glowing body hologram in the centre, slot groups on each side (Frontal Cortex, Ocular, Circulatory, etc.), and vendor info at top-right.
- **Components:** tab-bar, grid-tile, tag/badge, section-header, corner-brackets, cursor, key-hint, card, progress-bar
- **Palette:** labels coral-red, available-count tags teal fill with dark text, body hologram orange-red, highlight panel translucent green, vendor price yellow
- **Shape language:** Slot tiles have red corner brackets (open L-shaped corners), cut bottom-right corner, and a translucent teal-green selection panel. Radiating thin lines connect slots to the body. Rings around the body.
- **Typography:** Uppercase labels at medium size, small teal counters, bold currency figures.
- **Desktop relevance:** hub-overlay, system-monitor, app-grid/dock. Priority: **medium**
- **Details worth copying:** Slot tiles use corner-bracket-only outlines instead of full borders. "AVAILABLE ITEMS n" is a label plus a teal pill with the count. The tab bar has only three entries with the active one in cyan.

### depth-of-field
- **Kind:** other
- **Shows:** Photo mode, Depth of Field tab: Enabled and Auto Focus arrow rows and an Aperture slider.
- **Components:** tab-bar, arrow-selector, slider, list-row, selected-row, footer-hints, key-hint, icon-button, cursor, decorative-microtext
- **Palette:** coral-red rows and text, selected row filled maroon-red, cyan cursor and key glyphs, scene is real
- **Shape language:** Same as camera: tab bar of chamfered bars, rows with 1px outlines, triangular arrows (solid on selected). Dotted crosshair guides across the whole view.
- **Typography:** Uppercase small labels, centred values.
- **Desktop relevance:** settings-panel, OSD. Priority: **low**
- **Details worth copying:** Bumper hints "Q" and "E" frame the tab bar in cyan boxes. The slider has a lighter filled range up to the thumb.

### dialogue
- **Kind:** hud
- **Shows:** Gameplay cutscene with HUD: top-left caller name, a minimap, quest tracker, bottom-left device slots, and cyan floating subtitle text.
- **Components:** minimap, quest-tracker, key-hint, icon-button, tag/badge, text-block, progress-bar
- **Palette:** HUD coral-red with cyan keys and time labels, minimap dark navy with cyan outline, quest marker yellow, subtitles cyan
- **Shape language:** Minimap is a rectangle with a cut top-right corner and a thin cyan 1px border. Device slots are small chamfered tiles with boxed key letters below. Tiny microtext over each module.
- **Typography:** Uppercase for small labels, mixed-case quest text, small cyan subtitle.
- **Desktop relevance:** top-bar/HUD, system-monitor, notification-toast. Priority: **medium**
- **Details worth copying:** Quest tracker: red uppercase quest name, then a yellow marker and a mixed-case objective line, right-aligned. Minimap has a time stamp in cyan underneath. Lower-left slots have key letter squares (T, V, X).

### driving
- **Kind:** hud
- **Shows:** First-person car view with a HUD: health bar, minimap, quest tracker, contextual prompts at right, and a weapon/ammo counter.
- **Components:** progress-bar, minimap, quest-tracker, key-hint, tag/badge, icon-button, text-block
- **Palette:** health bar coral-red, numbers cyan and coral, quest yellow marker, prompts coral with cyan key boxes
- **Shape language:** Health bar is a thin segmented bar with a level box at left and a cut notch. Minimap with a cut corner. Prompts are right-aligned labels followed by a boxed key.
- **Typography:** Mixed-case prompts, uppercase level numerals, large ammo digits in cyan.
- **Desktop relevance:** top-bar/HUD, system-monitor, icons. Priority: **medium**
- **Details worth copying:** Top-left status block: level box, bar with a slanted end, and tiny number to the right. The contextual action list at the lower right right-aligns labels with a boxed key.

### effect
- **Kind:** other
- **Shows:** Photo mode, Effect tab: Exposure, Contrast, Highlights, Vignette, Chromatic Aberration, Grain sliders and an Effect arrow selector.
- **Components:** tab-bar, slider, arrow-selector, list-row, selected-row, footer-hints, key-hint, cursor
- **Palette:** coral-red rows, selected row slider thumb cyan, other thumbs coral, scene real
- **Shape language:** Slider track with a centre-zero thumb: the thumb sits mid-bar for bidirectional values, left-aligned for unidirectional ones. Rows with thin outlines, selected row filled maroon.
- **Typography:** Uppercase labels, numeric values in the thumb.
- **Desktop relevance:** settings-panel, OSD. Priority: **medium**
- **Details worth copying:** The active slider's thumb turns cyan and the others remain coral. Values are printed inside the thumb, and bidirectional sliders centre the thumb at 0.

### elevator
- **Kind:** other
- **Shows:** In-world elevator panel showing floors in red tilted panels, with the HUD (minimap, quest, input prompts) overlaid.
- **Components:** list-row, selected-row, minimap, quest-tracker, key-hint, card, cursor
- **Palette:** floor list red-orange translucent with coral text, current floor yellow-amber on black, cyan stripe bars at top and bottom of the panel, HUD coral and cyan
- **Shape language:** The in-world panel has chevron-notched edges on each floor tile, with a bowed curvature. The reticle is a thin cyan cross. HUD prompts at the right.
- **Typography:** Uppercase bold floor labels, current floor large amber, HUD mixed case.
- **Desktop relevance:** launcher-menu, icons. Priority: **low**
- **Details worth copying:** The currently active entry is large amber on black, with other entries in red-filled tiles. The cyan hatched bars frame the list at top and bottom.

### employer-stats
- **Kind:** other
- **Shows:** Dialogue scene with a floating red employee card (photo and fields: name, employer, position) at the left of a seated NPC, plus HUD and corporate-rating readouts.
- **Components:** card, avatar-frame, tag/badge, logo, minimap, quest-tracker, decorative-microtext, text-block
- **Palette:** card coral-red with a dark red field area, text dark on red, photo area translucent red, HUD cyan and coral, quest yellow
- **Shape language:** Photo box and info card attached side by side. The card has a thick light-red left bar, a cut bottom-right corner, form lines (name, employer, position, notes) with thin dividers. Slight perspective skew.
- **Typography:** Uppercase tiny labels with larger uppercase values, tiny barcode lines.
- **Desktop relevance:** notification-toast, lock-screen (user card), dialog/auth-prompt. Priority: **low**
- **Details worth copying:** ID card layout: photo left, form fields right with a label above each value and a thin divider line. A tiny corp logo sits bottom-right.

# Part AB catalogue (34 images)

Common notes: the cursor in nearly every menu is a cyan square with thin double outline and a small dash glyph. Menus use a near-black navy field with red tint, red label text, cyan active/selected text.

### entering-a-new-area
- **Kind:** notification
- **Shows:** First-person Arasaka elevator with full HUD; a left-side banner reads "ENTERING A NEW AREA / ARASAKA TOWER: COUNTERINTEL", quest tracker and minimap top-right, ticker strip across the top.
- **Components:** toast, minimap, quest-tracker, tag/badge, icon-button, decorative-microtext, logo, text-block, avatar-frame
- **Palette:** banner title cyan, small caption yellow-amber, quest name coral-red, objective text yellow, minimap panel dark navy with cyan outline, corporate logo cyan.
- **Shape language:** thin 1px outlines, tiny connection-ID microtext above each widget, faint red dash accent, translucent dark panels, slightly skewed ticker bar at top.
- **Typography:** uppercase small caption over larger uppercase title; mixed-case objective; tiny monospace decorative text.
- **Desktop relevance:** notification-toast, top-bar/HUD. Priority: medium
- **Details worth copying:** two-tier toast (tiny yellow label with icon above big cyan uppercase name), left-aligned, no box border, just a dark gradient behind. Top ticker is a scrolling single-line cyan strip.

### exit-interface
- **Kind:** terminal-ui
- **Shows:** Breach protocol completed screen in neon green/yellow: log of //ACCESS_REQUEST lines, "ALL DAEMONS UPLOADED", an "EXIT INTERFACE" button and installed ICEPICK upgrade card.
- **Components:** card, primary-button, section-header, progress-bar, key-hint, footer-hints, corner-brackets, decorative-microtext, text-block, cursor
- **Palette:** solid mint-green fills with dark text, acid yellow-lime frame lines and title bars, near-black purple-navy background, cyan cursor.
- **Shape language:** triple nested thin yellow frame with vertical notches at edges, cut bottom-right on green panels, stripe/glitch texture top-right, bar header with barcode-like noise.
- **Typography:** uppercase condensed sans titles, monospace-style log lines with dot leaders, very small decorative strings.
- **Desktop relevance:** terminal, dialog/auth-prompt, loading/progress. Priority: medium
- **Details worth copying:** terminal log uses `//KEY ....... COMPLETE` with dot leaders in green on dark green. Button is flat green with a cut corner. Footer hints are mouse/key icons then label in lime.

### filter
- **Kind:** hub-tab
- **Shows:** Map tab with the filter legend open on the left: a list of map-marker categories (Pinned Location, Fast Travel, Side Job, Main Job...), 3D red building extrusions with cyan roads.
- **Components:** tab-bar, list-row, selected-row, scrollbar, section-header, footer-hints, key-hint, quest-tracker, icon-button, background-art, minimap
- **Palette:** red tabs/line and city fill, active tab cyan, filter rows with yellow text (marker names), selected "Fast Travel" in blue, NONE row bright cyan Z key box.
- **Shape language:** thin red 1px rule under tab bar with numbered cyan bracket boxes [1] [3] as tab hints, rows have dark fill with thin red outline, thin red scrollbar line on right.
- **Typography:** uppercase tab labels in small size, mixed-case list rows, LEVEL / STREET CRED header uppercase.
- **Desktop relevance:** hub-overlay, launcher-menu, file-manager. Priority: medium
- **Details worth copying:** list rows are outlined dark boxes with an icon at left; row text colour encodes category. Tab bar has numbered key boxes at both ends and a 1px red line below.

### flatlined
- **Kind:** menu-fullscreen
- **Shows:** Death screen: glowing red skull and "FLATLINED" title with four options in a left column over a dark glitch-data background of falling numbers.
- **Components:** list-row, logo, decorative-microtext, cursor, background-art, icon-button
- **Palette:** all red/coral text with glow, near-black with deep red tint and navy bottom, cyan cursor only accent.
- **Shape language:** vertical lighter strip behind left column with scanline/glitch texture, red header bars at top corners with glitched microtext, text glow.
- **Typography:** large uppercase glowing title, uppercase medium menu items in coral, tiny katakana/numeric decoration.
- **Desktop relevance:** power-menu, lock-screen, login/title-screen, dialog/auth-prompt. Priority: medium
- **Details worth copying:** the left-aligned menu with no boxes (plain coral text, glow) is a clean model for a power menu; corner tags top-left/right with tiny error text.

### gameplay
- **Kind:** menu-fullscreen
- **Shows:** Settings > Gameplay tab with Accessibility, Performance, Vehicle Camera, Miscellaneous groups, arrow selectors and ON/OFF toggles.
- **Components:** tab-bar, section-header, list-row, arrow-selector, toggle-on-off, scrollbar, secondary-button, primary-button, footer-hints, key-hint, decorative-microtext, cursor
- **Palette:** labels coral-red, values and active tab cyan, ON toggle solid cyan fill with dark text, OFF toggle solid red fill, inactive half greyed dark, section headers white on near-black bar.
- **Shape language:** 1px cyan hairline above each section, controls are dark trapezoids with a cut bottom-right corner, small red underline tick under arrow-selector value, thin red vertical scrollbar at right, side buttons GAMMA CORRECTION [Z] with a red left bar.
- **Typography:** mixed-case rows, uppercase tab names, section headers white mixed-case, DEFAULTS uppercase centered.
- **Desktop relevance:** settings-panel. Priority: high
- **Details worth copying:** toggle is a two-segment pair: active half filled bright (cyan for ON, red for OFF), inactive half dark/faded. Arrow selectors use outlined triangles at both ends with a tiny red tick beneath the value showing position.

### gamma-correction
- **Kind:** dialog
- **Shows:** Gamma calibration page with a large black preview frame showing a dim Cyberpunk logo, instruction line in red and a slider.
- **Components:** breadcrumb/title-strip, slider, text-block, footer-hints, key-hint, corner-brackets, cursor, logo
- **Palette:** frame and text coral-red with glow, title cyan, slider thumb red on dark navy, background near-black red tint.
- **Shape language:** red outlined frame with thicker bright bar on right edge, small notches on left edge, cut bottom-right corner on slider track and top-right frame corner, thin red horizontal rule under title.
- **Typography:** uppercase cyan title with icon, mixed-case body, small mixed-case label.
- **Desktop relevance:** settings-panel, OSD (volume/brightness), dialog/auth-prompt. Priority: medium
- **Details worth copying:** slider = dark rounded-cut bar with a red parallelogram thumb (cut bottom-right) and the numeric value centered in cyan. Preview frame has a thick glowing right edge.

### gangs
- **Kind:** hub-tab
- **Shows:** Whole-city map with a district (Heywood) highlighted in green outline and a tooltip card listing "Primary Gangs: Valentinos".
- **Components:** tab-bar, tooltip, card, quest-tracker, icon-button, key-hint, footer-hints, background-art, cursor, tag/badge
- **Palette:** red buildings, cyan roads, active tab cyan, green district outline, tooltip dark navy with red/cyan text, yellow quest title.
- **Shape language:** thin outlined tooltip with a cut corner and cyan header, hex-shaped markers, red-orange district borders, scanline/low-contrast overlay.
- **Typography:** uppercase tab and district labels, mixed-case quest and legend.
- **Desktop relevance:** hub-overlay, tooltip, wallpaper. Priority: medium
- **Details worth copying:** tooltip = dark panel with cyan uppercase title, small red caption "PRIMARY GANGS:", content icon plus name; anchored next to the cursor square. Bottom-right shows time and district name stacked with icon.

### graphics
- **Kind:** menu-fullscreen
- **Shows:** Settings > Graphics tab with Quick Preset, Texture Quality, Basic and Advanced groups of toggles, slider (Field of View 80) and arrow selectors.
- **Components:** tab-bar, section-header, list-row, arrow-selector, toggle-on-off, slider, scrollbar, secondary-button, footer-hints, key-hint, decorative-microtext, cursor
- **Palette:** coral-red labels, cyan values and active tab, cyan fill ON / red fill OFF toggles, white section headers, dark navy panel fills.
- **Shape language:** hairline cyan separators under sections, cut bottom-right on controls, red thumb on slider with the number over a dark bar, fading text at bottom of scroll area.
- **Typography:** mixed-case labels, uppercase tab strip, bold uppercase ON/OFF.
- **Desktop relevance:** settings-panel. Priority: high
- **Details worth copying:** the list fades out at the bottom edge to imply scroll; the slider shares the same row frame as other controls with a red thumb at the left and centered value.

### grapping-strong-enemies
- **Kind:** tutorial-card
- **Shows:** Tutorial popup in-game: left half of screen darkened and glitched with a mint title "GRAPPLING STRONG ENEMIES", body text and a C CONTINUE hint, over a combat scene with red-tinted minimap.
- **Components:** card, section-header, text-block, key-hint, minimap, quest-tracker, footer-hints, decorative-microtext
- **Palette:** title bar mint-green with dark text, body white, continue label cyan, combat HUD red, scrim near-black navy.
- **Shape language:** title bar with a cut right end (diagonal) and a thick left accent bar, full-height scanline/glitch wash fading to the right, minimap with thick red bottom label strip "COMBAT".
- **Typography:** uppercase bold title in a green tab, mixed-case white body, tiny microtext in bottom-left.
- **Desktop relevance:** dialog/auth-prompt, notification-toast. Priority: medium
- **Details worth copying:** the dark horizontal-gradient scrim from left that reveals the scene on the right; the green label bar with diagonal right cut. Continue hint is a cyan key-box then uppercase cyan label.

### hotspot
- **Kind:** hud
- **Shows:** Arasaka corridor with minimap, quest tracker "THE CORPO-RAT / Head to Jenkins's office", objective marker at 10M, left ID card widget and bottom-right currency readout.
- **Components:** minimap, quest-tracker, tag/badge, icon-button, card, decorative-microtext, logo, text-block
- **Palette:** quest title coral-red, objective yellow with yellow marker ring, minimap cyan outline on navy, widgets cyan on dark.
- **Shape language:** thin outlined skewed widgets, circular yellow marker with exclamation, tiny connection-ID microtext above every widget.
- **Typography:** small mixed-case HUD text, uppercase tiny labels, corp logo wordmark top-left.
- **Desktop relevance:** top-bar/HUD, icons. Priority: low
- **Details worth copying:** objective marker is a ring with centered exclamation and distance label beneath ("10M"). Minimap is a simple outlined rectangle with a cut top-right corner and corner glyph.

### incoming-call
- **Kind:** notification
- **Shows:** Incoming call toast "JACKIE WELLES" with ANSWER [T] hint and a red skull portrait top-left in a 3D scene.
- **Components:** toast, avatar-frame, key-hint, primary-button, tag/badge, decorative-microtext, logo
- **Palette:** call banner dark red fill with coral text, ANSWER label cyan, portrait frame red with cyan name tag, top ticker cyan.
- **Shape language:** parallelogram/skewed red label with phone icon, small cut at left end, portrait with thin red outline and cut bottom-right.
- **Typography:** uppercase small "INCOMING CALL" label, uppercase name, mixed uppercase ANSWER.
- **Desktop relevance:** notification-toast, dialog/auth-prompt. Priority: high
- **Details worth copying:** contact toast pairing tiny red label, dark-red pill with icon and name, and a cyan key-box hint underneath; portrait is a separate framed card fixed to the corner with name above in cyan.

### interface
- **Kind:** menu-fullscreen
- **Shows:** Settings > Interface tab: Colorblind modes, damage numbers, indicator toggles, HUD Visibility section with many ON switches.
- **Components:** tab-bar, section-header, list-row, arrow-selector, toggle-on-off, scrollbar, footer-hints, key-hint, secondary-button, cursor
- **Palette:** coral labels, cyan ON fills and active tab, red OFF fills, dark navy rows.
- **Shape language:** same as other settings: cut-corner dark controls, hairline section rule, faded bottom row.
- **Typography:** mixed-case labels, uppercase tabs.
- **Desktop relevance:** settings-panel. Priority: high
- **Details worth copying:** dense ON toggles stacked vertically show consistent 31px row pitch; the last row fades via a gradient mask. The ON half has a small cut bottom-right and soft glow.

### inventory
- **Kind:** hub-tab
- **Shows:** Inventory tab: weapon slots left, V paper-doll centre, clothing slots right, quick access and cyberdeck bottom right, stats and BACKPACK/CYBERWARE buttons.
- **Components:** tab-bar, grid-tile, card, section-header, primary-button, tag/badge, progress-bar, list-row, footer-hints, key-hint, corner-brackets, decorative-microtext, cursor
- **Palette:** red section titles and slot frames, cyan buttons/active tab and equipment silhouettes, yellow "NEW" tags, green left bar on selected weapon, dark navy backgrounds.
- **Shape language:** slots have red L-shaped corner brackets (top-left/bottom-right) and a cyan bottom-right triangle notch, button frames have cut corners and red edge bar, thin 1px underline under sections.
- **Typography:** uppercase section headings in coral, uppercase cyan button labels, small numerals for stats.
- **Desktop relevance:** hub-overlay, app-grid/dock, icons. Priority: high
- **Details worth copying:** item tiles use bracket corners instead of full borders, with a small corner triangle in cyan for rarity/selection; large buttons carry an icon in a hex frame with tiny microtext under the label.

### job-objectives
- **Kind:** tutorial-card
- **Shows:** In-game tutorial callout "JOB OBJECTIVES" at top centre, JOB UPDATED toast left, quest tracker panel top-right highlighted with green wash.
- **Components:** card, section-header, toast, quest-tracker, minimap, corner-brackets, tag/badge
- **Palette:** teal-green title bar and outline, navy panel body, yellow icons, highlight region translucent green with cyan corner brackets.
- **Shape language:** card with thick left green bar and cut bottom-right; highlight box bounded by cyan corner brackets; green fill on lower half of tracker.
- **Typography:** uppercase title bar, mixed-case body white.
- **Desktop relevance:** notification-toast, dialog/auth-prompt, top-bar/HUD. Priority: medium
- **Details worth copying:** "tutorial highlight" is a translucent green overlay with corner brackets on the real UI element; the callout card has a bright title strip and darker body.

### journal
- **Kind:** hub-tab
- **Shows:** Journal tab: Main Jobs list with one selected job card, quest description with objectives and long red body text, small map thumbnail.
- **Components:** tab-bar, section-header, selected-row, list-row, scrollbar, card, tag/badge, text-block, footer-hints, key-hint, avatar-frame, cursor
- **Palette:** red for body text and selected row fill, cyan objectives and active tab, yellow marker and DANGER label, navy background.
- **Shape language:** selected row is a solid red-filled bar with bright border and a thick left edge, tilted job-type icon tile on left, dropdown triangle in header, thin red scrollbar.
- **Typography:** uppercase headings, mixed-case body in red, uppercase cyan objectives.
- **Desktop relevance:** hub-overlay, file-manager. Priority: high
- **Details worth copying:** selected list row fills solid translucent red with brighter 1px outline and an offset icon tile that overhangs left; the body text column has a glowing vertical red scrollbar.

### key-bindings
- **Kind:** menu-fullscreen
- **Shows:** Settings > Key Bindings tab with Braindance, General and Exploration and Combat groups, each action paired to a key cap field.
- **Components:** tab-bar, section-header, list-row, input-field, icon-button, scrollbar, footer-hints, secondary-button, key-hint
- **Palette:** coral action names, cyan key glyphs inside dark fields, white section headers.
- **Shape language:** right fields are dark with cut bottom-right corner, key glyph drawn as small rounded-square outline centered.
- **Typography:** mixed-case labels, key caps in tiny uppercase.
- **Desktop relevance:** settings-panel, clipboard/emoji picker. Priority: medium
- **Details worth copying:** key is shown as a mini keycap icon centered in a wide field; mouse icons for mouse bindings. Same section hairline layout.

### language
- **Kind:** menu-fullscreen
- **Shows:** Settings > Language tab with three arrow selectors (Audio, Subtitles, Interface all English), otherwise empty.
- **Components:** tab-bar, list-row, arrow-selector, secondary-button, footer-hints, key-hint, decorative-microtext, cursor
- **Palette:** coral labels, cyan values and arrows, background dark navy with red gradient at top.
- **Shape language:** outlined triangle arrows, cut-corner field, tiny red tick under value, microtext box top-left and bottom-left.
- **Typography:** mixed-case labels, uppercase tab strip.
- **Desktop relevance:** settings-panel. Priority: medium
- **Details worth copying:** empty area is left blank, side buttons (GAMMA CORRECTION, CONTROL SCHEME) float on the right as small red-edged buttons with key box at right.

### layer-indication
- **Kind:** tutorial-card
- **Shows:** Braindance editor with timeline across top and two teal tutorial cards explaining layers, over a near-black scene with circular reticle.
- **Components:** card, section-header, text-block, progress-bar, icon-button, key-hint, quest-tracker, tag/badge, decorative-microtext
- **Palette:** card outline mint-green with thick bright left bar, navy fill, yellow/orange visual layer, cyan thermal, green sound layer, coral title and quest.
- **Shape language:** cards with cut bottom-right corner and thick left edge, timeline is a thin line with hatch segment, round red reticle.
- **Typography:** uppercase heading in card, mixed-case body white, small caps microtext.
- **Desktop relevance:** dialog/auth-prompt, loading/progress. Priority: low
- **Details worth copying:** legend list with coloured small icons per layer; timeline with hatched segment and a time-chip below the marker.

### level-up
- **Kind:** notification
- **Shows:** Level Up banner at top centre ("2 LEVEL UP!"), attribute/perk point chips and OPEN PERKS [Z] hint, over a warehouse gate scene with full HUD.
- **Components:** toast, progress-bar, tag/badge, key-hint, minimap, quest-tracker, icon-button
- **Palette:** banner solid cyan with dark text, chips cyan, OPEN PERKS coral, minimap cyan label strip.
- **Shape language:** banner bar with notched/bevelled bottom corners, hex cluster icon, skewed small chips, minimap with cyan filled bottom strip "AREA: PUBLIC".
- **Typography:** uppercase bold banner text, small uppercase chip labels.
- **Desktop relevance:** notification-toast, OSD (volume/brightness), top-bar/HUD. Priority: high
- **Details worth copying:** full-width cyan toast bar with cut corners and sub-chips below with small icons and counts; action hint right-aligned beneath.

### lifepath
- **Kind:** menu-fullscreen
- **Shows:** Character creation lifepath selection: three portrait cards (Nomad, Streetkid, Corpo) with the selected card glowing red and description below.
- **Components:** card, selected-row, breadcrumb/title-strip, text-block, footer-hints, key-hint, decorative-microtext, cursor, logo
- **Palette:** coral-red frames, text and header, cyan title icon and key boxes, artwork full colour, background deep red-black.
- **Shape language:** cards with cut bottom-right corner and bottom tick marks, selected card has thick glowing right and top edge, header with centered title between thin lines.
- **Typography:** uppercase title, mixed-case card labels and descriptions, tiny legal microtext bottom-left.
- **Desktop relevance:** login/title-screen, theme/wallpaper picker, app-grid/dock. Priority: high
- **Details worth copying:** selected card gets a heavier neon edge plus grows slightly, unselected cards have thin outlines. Header is centered with icon and cyan-underlined line.

### logo
- **Kind:** loading-or-title
- **Shows:** Black screen with eight red-tinted middleware/partner logos in a 4x2 grid (NVIDIA, GeForce RTX, GOG, Bink Video, Oodle, Jali, Wwise, SpeedTree).
- **Components:** logo, background-art
- **Palette:** all logos monochrome coral-red on pure black.
- **Shape language:** flat monochrome, no frames.
- **Typography:** mixed third-party logotypes.
- **Desktop relevance:** boot-splash. Priority: low
- **Details worth copying:** the credits splash tints every third-party logo to a single coral-red so mixed brands feel unified.

### main-menu-2
- **Kind:** hub-tab
- **Shows:** Pause hub with five big nav buttons (Crafting, Inventory, Map, Character, Journal), V portrait card with 0%, SKIP TIME and DATABASE buttons, time shows --:-- AM.
- **Components:** primary-button, icon-button, card, avatar-frame, tab-bar, footer-hints, key-hint, decorative-microtext, progress-bar, cursor
- **Palette:** cyan labels and icons, coral/red outlines and number stats, near-black backdrop with red glow at top, V logo red.
- **Shape language:** wide buttons with cut corners (top-left and bottom-right), a red left edge bar, hex icon frames, red outlined time chip with hatch, white outlined SKIP TIME bar.
- **Typography:** uppercase cyan button labels, medium weight, tiny microtext rows at bottom.
- **Desktop relevance:** hub-overlay, launcher-menu, app-grid/dock, power-menu. Priority: high
- **Details worth copying:** button row aligned on a single baseline with equal widths and red left-edge accent; bottom corners hold dense microtext panels (MODEL LINE, TASK_MANAGER) with 1px rules.

### main-menu-3
- **Kind:** hub-tab
- **Shows:** Same hub screen later in the game: level 2, time 11:32 AM populated, portrait card showing 1%.
- **Components:** primary-button, icon-button, card, avatar-frame, footer-hints, key-hint, decorative-microtext, cursor
- **Palette:** as main-menu-2: cyan on dark, red accents.
- **Shape language:** identical: cut-corner buttons with red left edge, outlined time chip with red fill.
- **Typography:** uppercase cyan labels, clock in mixed digits cyan inside red chip.
- **Desktop relevance:** hub-overlay, launcher-menu, lock-screen (clock). Priority: high
- **Details worth copying:** the clock chip with red filled background and a tiny cap strip at the left and right; use for a lock-screen clock. Note top bar with LEVEL / STREET CRED left and weight/money right over a red hairline.

### main-menu
- **Kind:** loading-or-title
- **Shows:** Title screen: yellow Cyberpunk 2077 logo, left menu (New Game highlighted with cyan outline), version 1.03, My Rewards box bottom-right, glitchy magenta data background.
- **Components:** logo, list-row, selected-row, footer-hints, key-hint, decorative-microtext, background-art, cursor, card
- **Palette:** logo acid yellow, menu text coral-red, selected row cyan outline and text, magenta/purple background art.
- **Shape language:** left column with vertical lighter strip and scanline/chromatic fringing, selected row is a 1px cyan rectangle with small chip glyph at right, rewards box with red outline and number chip.
- **Typography:** uppercase menu items, medium size, tiny version string.
- **Desktop relevance:** login/title-screen, launcher-menu, lock-screen, wallpaper. Priority: high
- **Details worth copying:** selected row = cyan 1px outline with cyan text, cursor box sits inside the row; the left column is a translucent red strip with horizontal scanlines separating it from art.

### map-tutorial
- **Kind:** tutorial-card
- **Shows:** Map tutorial with three teal callout cards (NCPD Scanner Hustles, Gigs, Fixers) pointing to hexagonal map icons on a red 3D city.
- **Components:** card, tooltip, icon-button, key-hint, background-art, corner-brackets, decorative-microtext
- **Palette:** cards navy with mint-green border and thick left bar, red city, cyan roads, yellow icon for gigs.
- **Shape language:** callouts with thick left bar and cut bottom-right; hexagon icon frames; vignette with scanlines, corner microtext widgets.
- **Typography:** mixed-case white body in cards, uppercase CLOSE with C key box.
- **Desktop relevance:** tooltip, dialog/auth-prompt. Priority: medium
- **Details worth copying:** callouts with leader line to hex icon; dark vignette with scan lines frames the scene.

### map
- **Kind:** hub-tab
- **Shows:** Map tab (gamepad version) with filter/legend in top-left, many markers, quest tracker and controller footer hints.
- **Components:** tab-bar, quest-tracker, icon-button, footer-hints, key-hint, background-art, tag/badge, cursor
- **Palette:** red buildings, cyan roads, active tab cyan, yellow markers, white icons in dark hexes.
- **Shape language:** hex icon tiles, thin red line under tab bar, controller glyphs instead of key boxes.
- **Typography:** uppercase tabs, mixed-case footer labels.
- **Desktop relevance:** hub-overlay, wallpaper. Priority: medium
- **Details worth copying:** footer hints run left-to-right with glyph then label; tab bar shows LB/RB glyph pills at both ends.

### messages-2
- **Kind:** hub-tab
- **Shows:** Journal > Messages: contact list with expandable groups and selected thread on left, message bubbles on right (yellow-outlined received, cyan-outlined reply).
- **Components:** tab-bar, list-row, selected-row, section-header, card, tag/badge, text-block, breadcrumb/title-strip, cursor, scrollbar
- **Palette:** red rows, selected row solid red, received message yellow border and text, reply bubble cyan, count tags yellow.
- **Shape language:** rows with tilted icon tile on left, dropdown triangles cyan, bubbles with cut corner (top-left on received, top-right on sent), centered "MESSAGES" breadcrumb in the red line.
- **Typography:** uppercase contact names, mixed-case message text.
- **Desktop relevance:** hub-overlay, notification-toast, clipboard/emoji picker. Priority: high
- **Details worth copying:** the centered sub-title notch in the tab-bar rule; chat bubbles use colour outlines (yellow incoming, cyan outgoing) rather than fills.

### messages
- **Kind:** terminal-ui
- **Shows:** In-world computer terminal showing a Messages/Net tab strip, list of emails and a scam-alert message body in cyan on black.
- **Components:** tab-bar, list-row, selected-row, text-block, scrollbar, key-hint, footer-hints, tag/badge, corner-brackets
- **Palette:** cyan on near-black, white body text, red input hints at bottom-right.
- **Shape language:** tabs with cut notch corner and a raised first tab, thin cyan outlines, rounded-bezel screen from the CRT frame, green scroll bar at right.
- **Typography:** mixed-case, sans, From/To fields in dim cyan.
- **Desktop relevance:** terminal, file-manager, browser. Priority: high
- **Details worth copying:** active tab sits higher, bracketed with a tab outline joined to the panel border; list rows truncated text with an alert badge.

### militech-datashard
- **Kind:** dialog
- **Shows:** Datashard popup "MILITECH DATASHARD" with a one-line text, close button, over dimmed HUD that still shows Breach Protocol toast and quest tracker.
- **Components:** modal, section-header, text-block, secondary-button, key-hint, toast, minimap, quest-tracker, avatar-frame, corner-brackets
- **Palette:** modal body deep navy, thick cyan left bar, cyan title with glow, close button cyan, background dimmed red.
- **Shape language:** modal with cut bottom-right corner and bright left rail with notch, thin separator under header, close button as small outlined box with B key circle.
- **Typography:** uppercase cyan title, mixed-case white body.
- **Desktop relevance:** dialog/auth-prompt, notification-toast. Priority: high
- **Details worth copying:** background HUD is dimmed and tinted red when a modal opens; modal has bright left rail strip.

### militech-paraline
- **Kind:** hub-tab
- **Shows:** Ripperdoc cyberware screen with anatomy hologram centre, two item cards (a hover comparison left, equipped card right) and installed deck info.
- **Components:** tab-bar, card, tooltip, grid-tile, tag/badge, section-header, icon-button, footer-hints, key-hint, background-art
- **Palette:** cards near-black navy, rarity tags (purple EPIC, grey COMMON), cyan stat values, coral description text, yellow prices, green EQUIPPED header.
- **Shape language:** card with cut corners, coloured header line by rarity, hairline separators, hologram with glow.
- **Typography:** uppercase header, mixed-case stats with big numerals left.
- **Desktop relevance:** tooltip, hub-overlay, system-monitor. Priority: medium
- **Details worth copying:** item card structure: name + rarity tag, subtitle, image, stat rows with big number then label, bullets, footer with weight and price.

### neural-transmission
- **Kind:** hud
- **Shows:** Braindance view with a red-framed CCTV feed window at left, a DATA/HACKING scan panel right with toggle, and timeline at top.
- **Components:** tab-bar, toggle-on-off, card, progress-bar, key-hint, tag/badge, minimap, decorative-microtext
- **Palette:** red CCTV window and panel, cyan data tabs, yellow timeline, noisy voxel colours.
- **Shape language:** chromatic fringing, pixelated voxel scene, tilted panels, thin outlines, tabs with cut corners.
- **Typography:** uppercase tiny headings, mixed-case content.
- **Desktop relevance:** window-frame, system-monitor. Priority: low
- **Details worth copying:** window with red header band carrying "CONNECTION" microtext and REC tag; perspective-tilted info panel with DATA / HACKING tabs.

### new-messages
- **Kind:** terminal-ui
- **Shows:** In-world datapad with "NEW MESSAGES 2/4" card and arrows, left side panel recently viewed, right import button, plus a hand.
- **Components:** card, arrow-selector, tag/badge, text-block, key-hint, footer-hints, avatar-frame, list-row, section-header
- **Palette:** cyan on dark teal, red bezel with glow, yellow timeline.
- **Shape language:** curved bezel with glowing red-magenta edge, perspective tilt, cut-corner cards, triangle arrows outlined.
- **Typography:** uppercase headings, mixed-case body, monospace-like.
- **Desktop relevance:** terminal, browser, window-frame. Priority: medium
- **Details worth copying:** perspective-tilted panel with outlined triangle arrows to flip pages; counter "2/4" at top-right.

### ocular-system
- **Kind:** hub-tab
- **Shows:** Ripperdoc cyberware screen on ocular system with hologram head, item tooltip (Kiroshi Optics) and installed/possible replacements.
- **Components:** tab-bar, tooltip, card, grid-tile, icon-button, section-header, tag/badge, footer-hints, key-hint, background-art
- **Palette:** red headings, cyan active tab, glowing cyan hologram, tooltip navy, yellow price.
- **Shape language:** icon tiles with corner brackets and green selected highlight, tooltip card with cut bottom-right corner.
- **Typography:** uppercase section labels, mixed-case descriptions.
- **Desktop relevance:** hub-overlay, tooltip, icons. Priority: medium
- **Details worth copying:** selected tile has a green bottom bar with cursor square overlapping; tab strip uses mini TRADE / CYBERWARE labels with small icons.

### pause
- **Kind:** menu-fullscreen
- **Shows:** In-game pause menu: yellow logo, vertical list (Resume, Save Game, Load Game, Settings, Credits, Exit to Main Menu, Quit Game) on left red translucent strip, blurred game scene, Quicksave hint.
- **Components:** logo, list-row, footer-hints, key-hint, background-art, decorative-microtext, cursor
- **Palette:** coral-red menu text on translucent red strip, yellow logo, dark blurred blue-grey backdrop.
- **Shape language:** vertical glass strip with scanlines and chromatic fringe, no row boxes, tiny vertical microtext at the left edge.
- **Typography:** uppercase menu in condensed sans, medium size.
- **Desktop relevance:** power-menu, launcher-menu, lock-screen, login/title-screen. Priority: high
- **Details worth copying:** blur the live desktop behind and slide in a translucent red scanline strip at the left; footer hints bottom-right: F5 Quicksave, mouse Select, ESC Close.

# Catalogue part ac (33 images)

Common traits across the set: near-black backgrounds with a deep red/maroon tint, coral-red (not pure red) labels and 1px outlines, cyan for active/selected/key-hints/body text, yellow/amber for quest and currency, green for street-cred/hack/positive. Squarish condensed sans (Rajdhani-like), mostly uppercase for chrome, mixed case for body. Tiny decorative microtext in corners everywhere.

### perks
- **Kind:** hub-tab
- **Shows:** Character tab, attributes view: five hexagonal attribute nodes (Reflexes selected, Body, Technical Ability, Intelligence, Cool) around a central LEVEL diamond, with skill chips top and a description panel right.
- **Components:** tab-bar, grid-tile, selected-row, card, tooltip, key-hint, footer-hints, icon-button, tag/badge, cursor, decorative-microtext, corner-brackets
- **Palette:** attribute nodes coral-red outlines with cyan icons/values, selected node bright cyan outline, central level diamond dark navy with cyan outline, points-available amber (perks) and cyan (attributes), panel bg near-black with red tint, currency yellow.
- **Shape language:** hex/chamfered nodes with notched tabs on top and bottom edges, 1px outlines, description card has a cut tab on the left spine and chamfered corners, connector circuit lines between nodes, thin red underline under the top bar.
- **Typography:** uppercase condensed titles, small mixed-case body in cyan, tiny "VALUE"/"LEVEL" captions, big numerals inside nodes.
- **Desktop relevance:** hub-overlay, settings-panel, icons, system-monitor, window-frame. **Priority:** medium
- **Details worth copying:** The top bar has centred tab names with the active one in cyan plus a hex icon, flanked by numbered key squares "1" and "3". Description card is cyan-text on dark navy with a left spine tab. Footer: "[F] (Hold) Purchase" and "[ESC] Close" with 1px cyan key boxes.

### press-to-continue
- **Kind:** loading-or-title
- **Shows:** Title screen: scratched, glitchy Cyberpunk 2077 logo over an angled, perspective-tilted data-wall of cyan light bars and red code columns, with a small "PRESS [key] TO CONTINUE." box.
- **Components:** logo, background-art, key-hint, primary-button, decorative-microtext, corner-brackets
- **Palette:** logo black with scratches, background teal/cyan light bars and coral-red bars on near-black, prompt coral-red outline with cyan key glyph.
- **Shape language:** strong perspective tilt, scanline and chromatic fringe, scratch/dust overlay, thin horizontal rule under the prompt, a small cyan square icon top right.
- **Typography:** logo is a brush-stroke display face; prompt is uppercase condensed, tiny microtext below.
- **Desktop relevance:** login/title-screen, lock-screen, boot-splash, wallpaper. **Priority:** high
- **Details worth copying:** The prompt is a 1px coral rectangle with a tiny cyan key glyph inline and a second faint legal-microtext box beneath it. Backgrounds are tilted in 3D rather than flat, with red digit-rain columns beneath cyan light strips.

### protein-processing-plant
- **Kind:** other
- **Shows:** Holographic red voxel/point-cloud model of a factory with a gold-outlined sign, an info card ("PROTEIN PROCESSING PLANT, property of All Foods") and thumbnail strip; cyan subtitle line at bottom.
- **Components:** card, avatar-frame, text-block, decorative-microtext, corner-brackets, background-art, toast
- **Palette:** all UI coral-red on near-black with red tint, gold/yellow highlight tracing, subtitle text cyan with coral speaker name.
- **Shape language:** thin 1px outlined rectangles, tall narrow brackets framing the scene, cut notch corners on the thumbnail strip, panels slightly perspective-skewed, voxel hologram glow.
- **Typography:** uppercase for labels and name, small mixed-case descriptions, tiny monospace-like ids in footers; subtitles mixed-case cyan with coloured speaker label.
- **Desktop relevance:** wallpaper, dialog/auth-prompt, window-frame. **Priority:** low
- **Details worth copying:** Info card is a two-row table: logo plus NAME row, then DESCRIPTION row, ending in a thin footer strip with a "CC+" badge. Subtitle format is "Speaker:" in coral followed by cyan text with no background.

### purchase-perk
- **Kind:** hub-tab
- **Shows:** Character tab perk tree for Assault: sub-tab strip (Assault, Handguns, Blades), a grid of perk tiles with hover cursor on "Too Close For Comfort" and a tooltip card, plus Skill Progression bar bottom left.
- **Components:** tab-bar, grid-tile, selected-row, tooltip, progress-bar, section-header, key-hint, footer-hints, cursor, icon-button, tag/badge, decorative-microtext
- **Palette:** owned/available tiles solid coral-red fill, locked tiles dim desaturated blue-grey, selection cyan square, tooltip dark navy with cyan body, "NOT PURCHASED" grey badge, progress fill coral.
- **Shape language:** sub-tabs are chamfered trapezoids with notched tops, active tab has brighter outline; tiles are small chamfered squares joined by circuit-style connector lines; tooltip has left tab and cut corners.
- **Typography:** uppercase tab labels, big numeral level, small mixed-case descriptions, tiny "0/3" counters above tiles.
- **Desktop relevance:** hub-overlay, app-grid/dock, theme/wallpaper picker, icons. **Priority:** medium
- **Details worth copying:** Locked states are shown by fading to blue-grey instead of hiding. The selected tile is framed by a cyan square bracket box that is separate from its coral outline. Skill rewards strip uses numbered slots with a bright left-edge bar.

### quickhacking
- **Kind:** tutorial-card
- **Shows:** Split screen: left darkened panel with a green title strip "QUICKHACKING: MORE COMPLEX SCENARIOS", body text and a tilted screenshot; right the live 3D scene with scanner HUD labels.
- **Components:** card, text-block, key-hint, primary-button, breadcrumb/title-strip, decorative-microtext, background-art, quest-tracker
- **Palette:** title strip bright green-teal with dark text outline, body white, continue hint cyan key + coral label, scene teal-tinted, HUD coral/yellow.
- **Shape language:** title strip is a parallelogram with chamfered right edge and underline accent; screenshot is perspective-tilted inside thin coral frame; left panel fades to transparent via a gradient into the scene.
- **Typography:** title uppercase bold condensed, body mixed-case white medium, tiny microtext in corners.
- **Desktop relevance:** dialog/auth-prompt, notification-toast, loading/progress. **Priority:** medium
- **Details worth copying:** Left panel uses a dark gradient wipe that dissolves into the scene rather than a hard card edge. Dismiss button is "[C] CONTINUE" with cyan 1px key square and coral label, aligned bottom right of the panel.

### regina-jones
- **Kind:** hub-tab
- **Shows:** Journal phone-message thread: coral name bar "REGINA JONES", an amber-bordered message bubble on a dark message pane, and "TAB OPEN MESSAGES / ESC CLOSE" footer over a blurred red-tinted city background.
- **Components:** breadcrumb/title-strip, avatar-frame, card, text-block, key-hint, footer-hints, icon-button, decorative-microtext, background-art
- **Palette:** name bar text cyan on dark with coral outline, message bubble amber text on dark with amber 1px border, pane near-black, key hints coral/cyan.
- **Shape language:** title bar has a chamfered right end, the pane has a coral left edge bar, avatar is a tilted red shard icon; bubble has a thin 1px border and slight rounding.
- **Typography:** name uppercase cyan; message mixed-case amber, larger than UI chrome; tiny coral microtext label above.
- **Desktop relevance:** notification-toast, dialog/auth-prompt, window-frame. **Priority:** medium
- **Details worth copying:** Incoming message bubble is amber-on-dark with a thin amber outline, which makes sender dialogue stand apart from cyan UI. Typing indicator is just three amber dots below the bubble.

### save-game
- **Kind:** menu-fullscreen
- **Shows:** Save Game list: arc-shaped red header line with title, a "New Save" row with cassette icon and a save slot with thumbnail, name, location, faction and timestamp over a heavily blurred background.
- **Components:** breadcrumb/title-strip, list-row, selected-row, card, cursor, key-hint, footer-hints, decorative-microtext, background-art
- **Palette:** rows coral text on dark translucent panels, selected row brighter coral outline with red tinted fill, secondary info cyan, background desaturated teal blur with red light streaks.
- **Shape language:** header line curves slightly at the edges (screen curvature), rows have a cut bottom-right corner and 1px outline, selected row is taller.
- **Typography:** uppercase title with icon, mixed-case row text, timestamp right-aligned, tiny microtext corner coordinates.
- **Desktop relevance:** login/title-screen, hub-overlay, file-manager, lock-screen. **Priority:** high
- **Details worth copying:** Background is a gaussian-blurred scene rather than solid dark. Rows are thin 1px outlined bars with cut corner; the selected row gets an extended height and the icon tile on left. Footer keys: mouse, X, ESC in cyan boxes with coral labels.

### scan-people
- **Kind:** hud
- **Shows:** Scanner mode on a seated person: green night-vision tint, reticle, side range ticks, quest tracker top right, and a "DATA / SCAN RESULTS" card with name and affiliation.
- **Components:** card, tab-bar, quest-tracker, tooltip, tag/badge, corner-brackets, decorative-microtext, toast
- **Palette:** scene green tint, data card dark navy with coral outline, headline name yellow, affiliation cyan, tab label cyan, reticle coral.
- **Shape language:** card has a notched top-left tab with cut corner, thin 1px coral border, angled corners; reticle with square marker grid and chevron ticks.
- **Typography:** uppercase labels, tiny microtext captions ("SCAN RESULTS", "AFFILIATION"), bigger bold name.
- **Desktop relevance:** top-bar/HUD, system-monitor, notification-toast. **Priority:** low
- **Details worth copying:** Info card uses tiny coral caption above each value in a label/value stack; first tab "DATA" sits in a notch cut into the card top. A small coral-bordered tag in the quest tracker marks the job.

### scan-results
- **Kind:** hud
- **Shows:** Scanner on a car: green-tinted street, DATA card with vehicle make, model, production year, drivetrain, horsepower, weight, status and long info paragraph.
- **Components:** card, tab-bar, section-header, text-block, quest-tracker, tag/badge, decorative-microtext, minimap
- **Palette:** card bg dark navy-black with coral border, section captions coral, values cyan/yellow, make name italic coral, brand tag "KIROSHI" coral, scene green.
- **Shape language:** notched top-left tab, thin separators between stat groups, card slightly skewed/perspective-tilted, 1px lines.
- **Typography:** uppercase tiny captions, bold uppercase yellow model name, mixed-case cyan body paragraph, mixed weights.
- **Desktop relevance:** hub-overlay, system-monitor, notification-toast, dialog/auth-prompt. **Priority:** medium
- **Details worth copying:** Two-column stat grid with caption above value and thin 1px rules between rows. A waypoint pin in blue is shown with distance label "20M" below.

### scanner-details
- **Kind:** tutorial-card
- **Shows:** Scanner highlighting a robot in gold; bottom-left teal tutorial card "SCANNER: DETAILS", right a DATA card with affiliation and a translucent hologram panel.
- **Components:** card, breadcrumb/title-strip, text-block, tab-bar, quest-tracker, tag/badge, corner-brackets
- **Palette:** tutorial card dark teal-navy with bright green-cyan border and header strip, highlights in text yellow, data card dark navy w/ coral, scene green.
- **Shape language:** tutorial card has a thick left edge bar in bright green, header strip chamfered right corner, subtle scanline/glitch fringe at left edge; hologram panel tilted.
- **Typography:** uppercase title, mixed-case body, inline yellow emphasis word.
- **Desktop relevance:** notification-toast, dialog/auth-prompt, window-frame. **Priority:** medium
- **Details worth copying:** Tutorial card = dark teal fill, 2px bright green-cyan left accent bar plus thin outline, header text uppercase on a slightly lighter band. Emphasis words are coloured inline (gold) rather than bold.

### scanning
- **Kind:** hud
- **Shows:** Glitchy blue-tinted view with "SCANNING..." progress bar and warning triangle at top, minimap and quest tracker top right, ticker and graph widgets in corners.
- **Components:** progress-bar, minimap, quest-tracker, toast, logo, decorative-microtext, tag/badge, corner-brackets
- **Palette:** scene deep blue/cyan with horizontal glitch streaks, progress bar coral border with dark fill and red leading edge, minimap cyan, ticker cyan.
- **Shape language:** progress bar with solid red left block and notched right tip, scan line, heavy horizontal glitch/chromatic fringing, corner widgets with cut corners.
- **Typography:** uppercase centred label in progress bar, tiny ticker text across the top, tiny corner graph labels.
- **Desktop relevance:** loading/progress, top-bar/HUD, notification-toast. **Priority:** medium
- **Details worth copying:** Progress bar is a dark rectangle with a solid red end-cap block on the left, a warning triangle outside, and a thin white scan streak below. Top ticker is a single line of small cyan caps text with location and status.

### security-systems
- **Kind:** terminal-ui
- **Shows:** In-world computer: mostly black with red wireframe panels (code listings left/right), a curved glowing top bar, central dotted node cluster, and three boxed menu options (Cyberware Diagnostics, Security Systems, Network Framework).
- **Components:** list-row, card, text-block, decorative-microtext, corner-brackets, section-header
- **Palette:** monochrome bright coral-red lines and glowing top band on near-black with slight red haze; no secondary colour.
- **Shape language:** curved/perspective top bar, 1px outlined rectangles, angled leader lines, hatch/slash-pattern block, slight panel skew, soft glow.
- **Typography:** uppercase squarish condensed, tiny code text; menu items two-line uppercase.
- **Desktop relevance:** terminal, wallpaper, login/title-screen, window-frame. **Priority:** high
- **Details worth copying:** Single-colour red wireframe look: 1px outlines plus a thick glowing top band that curves. Menu buttons are small outlined rectangles that tile in a stepped layout (one left, two right).

### select-difficulty-level
- **Kind:** menu-fullscreen
- **Shows:** Difficulty picker: large framed key-art image on top, description line, then four segmented buttons (Easy, Normal, Hard selected, Very Hard) with a cursor box.
- **Components:** breadcrumb/title-strip, card, list-row, selected-row, text-block, cursor, key-hint, footer-hints, decorative-microtext
- **Palette:** frame and selected button solid coral-red, other buttons dark with coral outline, description text cyan with glow, header cyan title with coral line.
- **Shape language:** header line breaks into segments around the title with a cyan icon; image frame has thick coral side bars with glow; buttons have notched left edge ticks and cut corners; selected has a barcode-like strip beneath.
- **Typography:** uppercase title and buttons, mixed-case cyan body description with glow.
- **Desktop relevance:** login/title-screen, settings-panel, theme/wallpaper picker, dialog/auth-prompt. **Priority:** high
- **Details worth copying:** Selected button fills solid coral with white-ish text and a small barcode strip hanging below. Image preview frames use thick glowing coral side bars, not a full 4-side border.

### skin-tone
- **Kind:** menu-fullscreen
- **Shows:** Character creator "Set V's Appearance": 3D head/bust at centre, preset thumbnails in left column, skin-tone swatch grid with checkboxes right, with Close button.
- **Components:** breadcrumb/title-strip, grid-tile, card, section-header, secondary-button, key-hint, footer-hints, cursor, scrollbar, decorative-microtext, avatar-frame
- **Palette:** coral for headers and frames, selected swatch marked with a filled coral square, cyan key hints, bg near-black red haze with faint cyan streak.
- **Shape language:** header line with tab underline in cyan beneath the active title, swatch panel with cut corners and a notch, preset cards with "CC+" badge strip beneath, small bracket-corner cursor.
- **Typography:** uppercase titles, small sub-caption in coral ("In Night City, looks are everything."), tiny microtext.
- **Desktop relevance:** theme/wallpaper picker, settings-panel, app-grid/dock. **Priority:** medium
- **Details worth copying:** Swatch grid uses tiny outlined checkbox squares in each tile corner; selected one is filled coral. Close button is a ghosted outlined secondary with its ESC key box inside.

### sound
- **Kind:** menu-fullscreen
- **Shows:** Settings, Sound tab: tab strip of categories, grouped rows (Dynamic Range, Volume, Misc, Subtitles) with arrow selector, value bars, OFF/ON toggles, and DEFAULTS button.
- **Components:** tab-bar, section-header, list-row, arrow-selector, slider, toggle-on-off, scrollbar, secondary-button, key-hint, footer-hints, cursor, decorative-microtext
- **Palette:** row labels coral, section headers white-ish on thin cyan underline, values cyan, active toggle half bright (OFF red-filled, ON cyan-filled), slider end-cap coral, panel dark navy rows on red-tinted black.
- **Shape language:** rows are dark rectangles with 1px outline and cut corners; slider has a coral chamfered end block; toggles are split two-button segments with cut corners; thin cyan hairline separators under section headers.
- **Typography:** section headers mixed-case white; labels mixed-case coral; tab names uppercase; small centred values.
- **Desktop relevance:** settings-panel, OSD (volume/brightness), launcher-menu. **Priority:** high
- **Details worth copying:** Active tab is cyan, inactive coral, separated by numbered key squares "1" and "3" at each end. Toggle: selected half filled solid (red for OFF, bright cyan for ON), unselected half dark/ghost text. Slider shows numeric value centred, filled by red tab on the right end.

### stats
- **Kind:** hub-tab
- **Shows:** Character tab "Stats" sub-view: level and street-cred progress bars, character model centre, stat summary rows left, DPS stats list right.
- **Components:** tab-bar, list-row, section-header, progress-bar, card, scrollbar, icon-button, key-hint, decorative-microtext, tag/badge
- **Palette:** labels coral-red, values cyan/white, level numeral cyan, street cred green, panel dark with red haze, selection cyan square.
- **Shape language:** rows are slanted-cut bars (cut corner at right), thin progress tracks with brighter fill, thin underline under title; section heading with centred title notch in the top bar.
- **Typography:** big numerals for levels, uppercase labels in condensed face, right-aligned numeric columns left of label.
- **Desktop relevance:** hub-overlay, system-monitor, window-frame. **Priority:** medium
- **Details worth copying:** Number column is placed left of the label with fixed width and cyan colour, label coral uppercase. Top bar shows a centred sub-view title ("STATS") interrupting the red underline.

### stickers
- **Kind:** other
- **Shows:** Photo mode over a live 3D scene: top-left key legend, mid-screen category tab strip (Camera, Depth of Field, Pose, Effect, Stickers, Load/Save) and a list of Sticker 1-5, Frame, Background rows with arrow selectors.
- **Components:** tab-bar, list-row, selected-row, arrow-selector, key-hint, footer-hints, cursor, decorative-microtext, corner-brackets
- **Palette:** tab and row text coral-red on dark navy translucent, active tab brighter coral fill, key boxes cyan outline, grid guide lines thin red dotted.
- **Shape language:** tabs and rows with chamfered corners (cut bottom-right/left), 1px outlines, selected row filled red with solid triangle arrows, others outline triangle arrows; thin dotted rule-of-thirds lines.
- **Typography:** uppercase labels, small mixed-case hints; values centred in cyan.
- **Desktop relevance:** settings-panel, dialog/auth-prompt, window-frame, launcher-menu. **Priority:** medium
- **Details worth copying:** Arrow selector: left/right triangle icons, solid on the selected row, outlined on others. Hint legend on bottom-left lists arrow key icons with coral label text, each key a small cyan 1px rounded square.

### storage
- **Kind:** hub-tab
- **Shows:** Inventory/Storage transfer: two panels (V's Inventory, Storage) with filter icon row, sorting dropdown and item rows with weapon images, ammo counts and delta arrows.
- **Components:** tab-bar, section-header, grid-tile, list-row, selected-row, icon-button, key-hint, footer-hints, tag/badge, cursor, decorative-microtext
- **Palette:** panel dark navy with coral labels, selected row teal with circuit pattern and green left bar, compare badges green up / red down, filter icons coral with active cyan, bg near-black with faint "+" grid pattern.
- **Shape language:** row tiles have cut bottom-right corner with cyan triangle mark, white left edge bar on unselected, hatch/circuit patterned fill on selected, filter tabs chamfered; faint plus-sign marks on empty background.
- **Typography:** uppercase headings and filters, tiny uppercase item type labels, small numerals for ammo.
- **Desktop relevance:** file-manager, app-grid/dock, clipboard/emoji picker, hub-overlay. **Priority:** high
- **Details worth copying:** Selected item tile uses teal circuit-pattern fill plus a bright green left bar; others use white left edge. Empty background is dotted with faint "+" crosshair marks for texture. Sort control is an outlined dropdown with a triangle.

### street-cred
- **Kind:** notification
- **Shows:** HUD with a green "2 STREET CRED" banner at top, a "JOB UPDATED / THE RESCUE" toast left, minimap with "AREA: PUBLIC", quest tracker, quickslots bottom-left and key hints bottom-right.
- **Components:** toast, quest-tracker, minimap, icon-button, key-hint, tag/badge, corner-brackets, decorative-microtext
- **Palette:** street-cred banner bright mint-green with dark green text, job toast amber icon with white title and amber label, minimap navy with cyan border and cyan area strip, tracker coral title and yellow objective.
- **Shape language:** banner is a parallelogram with chamfered ends and star badge in a round bracket; minimap has a solid cyan area-label strip at the bottom; quickslots are small chamfered cards with key squares below.
- **Typography:** uppercase for headers, mixed-case for objective text, tiny microtext on corners.
- **Desktop relevance:** notification-toast, top-bar/HUD, OSD (volume/brightness). **Priority:** high
- **Details worth copying:** Left-side toast has no card: an amber glyph, small amber "JOB UPDATED" label and large white title. Banner uses solid bright fill with dark text, distinct from the thin-outline style of everything else.

### surveillance-camera
- **Kind:** hud
- **Shows:** Scanner on a surveillance camera: green-tinted hexagon wall, tutorial card bottom-left about colour coding, DATA/HACKING tabbed card right with vulnerabilities list and toggle.
- **Components:** card, tab-bar, list-row, toggle-on-off, icon-button, key-hint, quest-tracker, breadcrumb/title-strip, tag/badge
- **Palette:** tutorial card dark teal-navy with green-cyan border, keywords coloured red/green/blue, data card dark navy with coral frame and cyan list items, ON toggle cyan.
- **Shape language:** tabs notched into card top (DATA active, HACKING with key Z), icons in hex shapes, thin separators, tutorial card with thick green left bar and header band.
- **Typography:** uppercase captions, cyan list labels, mixed-case body in tutorial; bigger yellow-ish title text.
- **Desktop relevance:** notification-toast, system-monitor, dialog/auth-prompt, settings-panel. **Priority:** medium
- **Details worth copying:** Inline toggle is a small pill with "ON" text under a cyan switch. List entries are icon + uppercase cyan label rows without row backgrounds, grouped under tiny coral headings.

### take-item
- **Kind:** hud
- **Shows:** In-world interaction prompt: "DATASHARD" tag, key box, yellow "(Take shard)" button with description line "A datashard?" under it; dialogue subtitle at bottom, minimap and quest tracker top right.
- **Components:** primary-button, tag/badge, key-hint, text-block, minimap, quest-tracker, toast, decorative-microtext
- **Palette:** prompt button solid amber/yellow with dark text, tag coral outline, key box cyan, subtitle speaker coral with cyan text, minimap navy cyan border.
- **Shape language:** tag and prompt are chamfered parallelograms with cut corners, thin outlines, small key square between; bottom-left widgets with cut-corner frame.
- **Typography:** mixed-case on prompts, uppercase small tag, subtitle mixed-case.
- **Desktop relevance:** notification-toast, dialog/auth-prompt, top-bar/HUD. **Priority:** medium
- **Details worth copying:** Interaction prompt is a three-part inline strip: coral outlined tag, cyan key box, then an amber-filled action label. Description sits directly below in cyan on a thin dark strip.

### take-pistol
- **Kind:** hud
- **Shows:** Looking at a pistol on a table: weapon tooltip card at right (name, rarity, DPS, damage, attributes, slots, weight and price), contents label under item with F Take / R Equip hints.
- **Components:** tooltip, card, key-hint, tag/badge, list-row, minimap, decorative-microtext
- **Palette:** card dark navy/near-black with coral-red labels, DPS value cyan, rarity "COMMON" grey, price yellow, weight coral, item panel border coral; hints cyan keys with white label.
- **Shape language:** card with slightly skewed perspective, cut corner top-right, hairline separators, bottom row split in two with weight/price; contents bar has left bright block.
- **Typography:** uppercase item name, mixed-case descriptions, large numeral DPS with small decimal, tiny captions.
- **Desktop relevance:** dialog/auth-prompt, notification-toast, file-manager, icons. **Priority:** medium
- **Details worth copying:** Item tooltip stacks: name + rarity right-aligned, type in coral, image, big DPS number, stat lines, bullet slots, footer two-cell (weight, price) split by a vertical hairline. Hints "F Take / R Equip" centred under the item.

### take-the-inhaler
- **Kind:** hud
- **Shows:** First-person combat HUD with health bar top-left, ammo and weapon icon bottom-right, tutorial card "DAMAGE" bottom-left, item tooltip right (MaxDoc Mk.1) and "F Take" prompt.
- **Components:** progress-bar, tooltip, card, breadcrumb/title-strip, key-hint, quest-tracker, minimap, icon-button, tag/badge
- **Palette:** health bar coral-red with bright fill, ammo number cyan, tutorial card teal-navy with green border, item tooltip dark navy with coral, uncommon label green, hints coral labels with cyan key boxes.
- **Shape language:** health bar is a long slanted bar with a notch and numeric at end, item contents bar with bright left block, tutorial card has thick green left bar.
- **Typography:** uppercase headers, mixed-case body, large cyan ammo numerals.
- **Desktop relevance:** top-bar/HUD, system-monitor, notification-toast. **Priority:** low
- **Details worth copying:** Health bar: slim red bar with slanted ends, current value coral and max value smaller dim to the right ("72 100"). Bottom-right action list uses coral label then cyan key square, right-aligned.

### track-job
- **Kind:** hub-tab
- **Shows:** Map tab: isometric red 3D city blocks with cyan road ribbons, pins/icons, a hover tooltip card on a job with Track Job/Journal/Zoom actions, filter list top-left and quest summary top-right.
- **Components:** tab-bar, tooltip, card, list-row, key-hint, footer-hints, icon-button, cursor, quest-tracker, tag/badge, decorative-microtext
- **Palette:** buildings solid coral-red, roads cyan translucent, water near-black navy, tooltip dark navy with coral, title/quest yellow & cyan, markers white/yellow.
- **Shape language:** top bar with hexagon tab icon and numbered key squares, tooltip with cut corner and thin lines, pins in white octagons, perspective isometric render.
- **Typography:** uppercase tab names, small caption in tooltip, mixed-case action labels.
- **Desktop relevance:** hub-overlay, wallpaper, theme/wallpaper picker, top-bar/HUD. **Priority:** high
- **Details worth copying:** Tab order differs here (Crafting, Inventory, Map, Character, Journal): the active tab centres under the bar. Top-right shows weight (37/200) with a red weight icon and "€$" yellow money. Tooltip actions are mouse/F key glyphs followed by uppercase labels.

### trademarks
- **Kind:** loading-or-title
- **Shows:** Black screen with centred legal paragraph in small coral-red text.
- **Components:** text-block
- **Palette:** coral-red text on pure black.
- **Shape language:** none; centred block, wide line-spacing.
- **Typography:** mixed-case condensed sans, small, centre-aligned, uniform weight.
- **Desktop relevance:** boot-splash, lock-screen, loading/progress. **Priority:** low
- **Details worth copying:** Simple off-red text on pure #000-style black with no decoration, which is a good minimal boot-message style.

### upgrades
- **Kind:** hub-tab
- **Shows:** Crafting tab "Upgrades" sub-view: sub-tabs, filter icon row, long item list (weapons/clothes) with selected row, comparison panel DR5 NOVA before vs after with arrows, ingredient chips, and a BLOCKED button with "Insufficient Components".
- **Components:** tab-bar, grid-tile, list-row, selected-row, scrollbar, card, progress-bar, primary-button, key-hint, icon-button, tag/badge, section-header
- **Palette:** coral-red for chrome and blocked state, cyan highlights/active, green for improved values and ingredient fill, tile bg dark navy with teal circuit pattern when selected, red-filled for unmet requirement.
- **Shape language:** chamfered sub-tabs, tiles with cut bottom-right corner, "REQ" yellow tag, ingredient cards with green outline, tall coral scrollbar, button with slashed fill.
- **Typography:** uppercase tabs and headings, mixed-case stat lines, big numeric DPS values.
- **Desktop relevance:** hub-overlay, settings-panel, file-manager, dialog/auth-prompt. **Priority:** high
- **Details worth copying:** Disabled primary button: coral outline, dark fill, diagonal slash inside plus the label "BLOCKED" with an "Insufficient Components" message above. Compare columns use green up arrow and red down arrow next to value.

### uploading-combat-basics
- **Kind:** notification
- **Shows:** Large "Combat Basics" title-card overlay over a door, with "ATTENTION" triangle, a red label chip and an "UPLOADING 80%" progress bar; minimap and quest tracker at right.
- **Components:** modal, progress-bar, tag/badge, quest-tracker, minimap, decorative-microtext, corner-brackets
- **Palette:** title text off-white on an outlined cream-yellow frame, chip solid coral with white text, progress fill cyan within a coral-outlined bar, scene dark teal.
- **Shape language:** big title frame is a slanted parallelogram with chamfered corners and a ghosted duplicate behind (echo/glitch), progress bar with left-right end caps.
- **Typography:** large mixed-case title in white-cream, uppercase tiny chip and progress label.
- **Desktop relevance:** loading/progress, notification-toast, OSD (volume/brightness). **Priority:** medium
- **Details worth copying:** Progress strip is a coral-outlined rectangle with thin cyan fill line along the top and centred "UPLOADING 80 %" in cyan. Title ghosting: a faint duplicate offset above implies a glitch.

### using-consumables
- **Kind:** tutorial-card
- **Shows:** First-person combat HUD with tutorial card "USING CONSUMABLES" bottom-left with body text and yellow instruction "Press [X]", quickslots, health bar, ammo count.
- **Components:** card, breadcrumb/title-strip, text-block, key-hint, progress-bar, icon-button, minimap, quest-tracker
- **Palette:** card dark navy with bright green-cyan border/header strip, body white, instruction amber with cyan key box, health bar coral, ammo cyan.
- **Shape language:** card with thick left green bar, header band in green on dark and chamfered corners, quickslot cards with cut corners and key squares beneath.
- **Typography:** uppercase header, mixed-case body.
- **Desktop relevance:** notification-toast, dialog/auth-prompt, top-bar/HUD. **Priority:** medium
- **Details worth copying:** Instruction line in the card uses amber text with an inline cyan key box ("Press [X] now…"). Quickslots: two chamfered tiles with the key letter in a cyan square directly beneath each.

### vehicles-database
- **Kind:** hub-tab
- **Shows:** Journal > Database: icon filter row, expandable "VEHICLES" category header with NEW badge, long list of vehicle entries with the selected one filled red, and a right pane with title, photo and long red description.
- **Components:** tab-bar, section-header, list-row, selected-row, tag/badge, scrollbar, icon-button, card, text-block, breadcrumb/title-strip, cursor, decorative-microtext
- **Palette:** list item text cyan, selected row solid coral fill with red tint, NEW badge yellow with dark text, description text coral-red, panel dark red-black.
- **Shape language:** rows have a cut top-left corner and thin outline, small coral side tile icon at the left of each row, category header with dropdown triangle, tall coral scrollbar, photo with cut bottom-right corner.
- **Typography:** uppercase list labels and title, long mixed-case red body in a medium weight, tiny microtext.
- **Desktop relevance:** file-manager, hub-overlay, launcher-menu, app-grid/dock. **Priority:** high
- **Details worth copying:** List rows are cyan text by default and flip to a solid coral fill when selected, with a tiny yellow "NEW" tag trailing the label. A small shard icon in a red square sits left of each row as a tree-style connector.

### video
- **Kind:** menu-fullscreen
- **Shows:** Settings, Video tab: display rows (Monitor, VSync, Maximum FPS, Windowed Mode, Resolution, HDR Mode) with arrow selectors, one toggle, and DEFAULTS button plus side buttons Gamma Correction / Control Scheme.
- **Components:** tab-bar, section-header, list-row, arrow-selector, toggle-on-off, secondary-button, key-hint, footer-hints, cursor, decorative-microtext
- **Palette:** tabs coral with active cyan, row labels coral, values cyan on dark rows, OFF toggle solid red, ON ghosted, red-tinted dark bg.
- **Shape language:** rows with 1px outlines and cut corners, small underline tick under each value (progress-style), side buttons have notched left edge and key square at right.
- **Typography:** mixed-case rows, uppercase tabs and buttons.
- **Desktop relevance:** settings-panel, OSD (volume/brightness), launcher-menu. **Priority:** high
- **Details worth copying:** Each arrow-selector row has a short coral tick under the value showing position among options. "None" HDR row uses no arrows and a bevelled outline when disabled. Side action buttons have the key box on their right inside the button.

### viewing-job-objectives
- **Kind:** tutorial-card
- **Shows:** HUD in an office with tutorial card "VIEWING JOB OBJECTIVES" bottom-left, top-left character portrait tile with name, ticker across top, minimap and three-line quest tracker.
- **Components:** card, breadcrumb/title-strip, avatar-frame, quest-tracker, minimap, key-hint, toast, decorative-microtext
- **Palette:** card dark navy with green border/header, portrait tile red with cyan skull, ticker cyan, quest title coral and objectives yellow/coral.
- **Shape language:** portrait frame has coral outline and slight tilt, card with thick left bar, minimap with cut corner outline in cyan.
- **Typography:** uppercase headers; mixed-case body; thin top ticker.
- **Desktop relevance:** top-bar/HUD, notification-toast, dialog/auth-prompt. **Priority:** medium
- **Details worth copying:** Quest tracker lists multiple objectives with a hollow bullet for pending and yellow filled "!" for active; optional tag in brackets. Top ticker is a thin cyan line scrolling news text.

### weapon-details
- **Kind:** hub-tab
- **Shows:** Storage screen with two stacked weapon comparison tooltips overlaying the item list: DB-4 Igla vs equipped Unity pistol, with DPS, damage, attributes and description.
- **Components:** tooltip, card, tag/badge, list-row, selected-row, key-hint, footer-hints, icon-button, section-header
- **Palette:** tooltips dark navy with coral labels, DPS values green/red with arrows for better/worse, titles white-cyan, "EQUIPPED" cyan banner, price yellow.
- **Shape language:** comparison cards adjoin edge-to-edge, cut corners, banner tab "EQUIPPED" on top, thin horizontal separators.
- **Typography:** uppercase item names, mixed-case body, large numerals with smaller decimals.
- **Desktop relevance:** dialog/auth-prompt, file-manager, hub-overlay. **Priority:** medium
- **Details worth copying:** Compare tooltips butt against each other, one carrying a cyan "EQUIPPED" strip across its top. Stat deltas use tiny filled green up / red down arrow glyphs next to values.

### welcome-to-cyberpunk-2077
- **Kind:** tutorial-card
- **Shows:** Split-screen tutorial: left darkened panel with green title strip, body text, a framed screenshot, and "[C] CONTINUE"; right a corridor with minimap, "[F] Open" prompt and quest tracker.
- **Components:** card, breadcrumb/title-strip, text-block, primary-button, key-hint, minimap, quest-tracker, background-art, decorative-microtext
- **Palette:** title strip bright green with dark text, body white, continue label coral with cyan key box, screenshot warm orange/teal, panel dark teal-black gradient.
- **Shape language:** title strip with chamfered right end and bright underline, screenshot has slight perspective tilt and soft frame, panel fades with scanline/glitch fringe at the left edge.
- **Typography:** uppercase bold title with an exclamation, mixed-case white body in generous line spacing.
- **Desktop relevance:** dialog/auth-prompt, login/title-screen, notification-toast. **Priority:** medium
- **Details worth copying:** The left panel is a gradient from near-opaque dark to transparent, with glitch lines along the edge, rather than a boxed modal. Continue button repeats pattern "[C]" cyan box + coral uppercase label, bottom-aligned.

