# T15 App themes

**Priority** P0 (terminal) / P1 (rest) · **Wave** 3 · **Depends on** T03 · **Owns** `apps/`, `theme/{ghostty.conf,alacritty.toml,kitty.conf,foot.ini,neovim.lua,vscode.json,obsidian.css,helix.toml}`

Three slices; each may be its own session (b and c suit a cheaper mode).

## Read first
SURFACES.md S20 to S24. Screenshots `messages`, `exit-interface`, `breach-protocol`, `vehicles-database`, `character-database`, `key-bindings`. Upstream `default/themed/*.tpl` (what is generated if we ship nothing), `docs/theming.md` (which files a cloned theme may not ship), `config/ghostty`, `config/starship.toml`.

## Build
**a. Terminal (P0):** `theme/ghostty.conf` (palette from tokens, `paper` text, cyan block cursor, 92% opacity + blur, Nerd Font kept, padding 14) with an optional custom shader `apps/ghostty/crt.glsl` enabled only at FX level `subtle` or `full`; equivalents for alacritty, kitty, foot without the shader. `apps/starship.toml`: two chamfered segments (path red caps on `redFaint`, git cyan on `cyanFaint`), prompt char `▸` cyan, error red; installed with backup of the user's existing file and restorable. `apps/fastfetch/` About layout with the brush wordmark as ASCII. `apps/tmux.conf.snippet` status line in hub-tab style.
**b. GTK and Qt (P1):** `apps/gtk-4.0/gtk.css` and `apps/gtk-3.0/gtk.css`: colours from `tokens.css`; 0 radius on everything; headerbars as flat `bg` with caps Rajdhani titles and a red bottom rule; list rows red text, selected = solid `redRow` with cyan text and a 6px left bar; buttons outline red, hover cyan fill with dark text; switches as two-state blocks; entries as control fields; thin red scrollbars; cut bottom-right corner on buttons and popovers through `border-image` with a small SVG where GTK allows it. Test on the file manager Omarchy ships, a file chooser, and one libadwaita app. `theme/qtengine.colors` from tokens for Qt apps.
**c. Editors and tools (P1):** Neovim colourscheme as a local plugin in `apps/nvim/omarchy-2077/` (base highlight groups, Treesitter, LSP, diagnostics, common plugins) loaded by `theme/neovim.lua`; VS Code theme as a local extension folder in `apps/vscode/` wired the way `theme/vscode.json` expects (ADR if upstream only accepts marketplace ids); `obsidian.css`; btop refinements; lazygit and helix palettes; `chromium.theme`. Syntax roles: keyword red, string gold, function cyan, type `streetCred`, constant green, comment `muted`, error `redHot` underline.

## Done when
- [ ] Scenes `terminal` (prompt, `ls --color`, a failing command, 256-colour chart), `btop`, `nvim` (a Lua and a TypeScript file with diagnostics), `files`, `file-chooser`, `adw-app`, `qt-app`, `browser`.
- [ ] Terminal text contrast ≥ 7:1; every ANSI colour ≥ 3:1 on `bg`.
- [ ] Uninstall restores the user's previous `starship.toml` and GTK CSS byte for byte.
- [ ] The theme directory, when cloned by `omarchy theme install` into a scratch home (code files dropped by upstream), still applies cleanly: colours right, no errors.
- [ ] Common acceptance checks that apply to non-shell surfaces pass.
