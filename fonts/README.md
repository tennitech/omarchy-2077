# Fonts

The three typefaces the mod ships. All are SIL Open Font License 1.1; each family directory carries its `OFL.txt`. The files are byte-for-byte copies from Google Fonts (`google/fonts`, commit `06bfe0d62a98375cb09c942fa18e68bd32cff057`, directory `ofl/<family>/`), which is the official distribution of each upstream project. Nothing here was extracted from the game, and the game's commercial faces are not shipped (docs/RESEARCH.md).

The installer copies `fonts/*/*.ttf` to `~/.local/share/fonts/omarchy-2077/` and runs `fc-cache`.

| Family | Role | Weights | Upstream project |
|---|---|---|---|
| Rajdhani | Primary UI face | 400, 500, 600, 700 (static files) | https://github.com/itfoundry/rajdhani |
| Orbitron | Microtext, decorative numerals | 400 to 900 in one variable file (`wght` axis; named instances Regular 400, Medium 500, Bold 700 among them) | https://github.com/googlefonts/orbitron-vf (original: https://github.com/theleagueof/orbitron) |
| Chakra Petch | Computer-screen variant (stand-in for the game's commercial screen face) | 400, 600 (static files) | https://github.com/m4rc1e/Chakra-Petch (original: https://github.com/cadsondemak/Chakra-Petch) |

Orbitron is published by its project only as a variable font; the static 400/500/700 cuts are its named instances, so we ship the upstream file unmodified rather than instancing it ourselves ("Orbitron" is a Reserved Font Name, so a modified build could not keep the name).

Source URL pattern: `https://raw.githubusercontent.com/google/fonts/06bfe0d62a98375cb09c942fa18e68bd32cff057/ofl/<dir>/<file>` with `<dir>` = `rajdhani`, `orbitron`, `chakrapetch`.

## SHA-256

Verify with `(cd fonts && sha256sum -c SHA256SUMS)`.

```
98fcd638baa5c81ff0316b7538ce330ee3b23b1302726de3526d5933a8ecf986  chakra-petch/ChakraPetch-Regular.ttf
45264de3204ddbd5fb3e14a2402acd5c630d16650ae5fc221d2c52da46a6734b  chakra-petch/ChakraPetch-SemiBold.ttf
13831d02389d917d22fcfa6c79f98f8acbf61d230add0e73a4d4dc5f3bfb9e56  chakra-petch/OFL.txt
ab609b0e110d622435ff337cdf233288556e011bbf9bd0550be98846c0630819  orbitron/OFL.txt
f42db2dd16e642258e35782916eceb1dcdbea06fb958d77ad71dc5963587e8fd  orbitron/Orbitron[wght].ttf
f62ef357d3a1c3d27edd35a6e1ba350e8a8d13499797964eeadefbf0b3b15d1f  rajdhani/OFL.txt
691470dd3286a14e9677940d0bf75796179841ba5215cbda1a2c8910a3226afd  rajdhani/Rajdhani-Bold.ttf
12ff7dcfe4c206e3875ac53b1762eab57de6a2fa7f5a86c26b97b88d6591eac2  rajdhani/Rajdhani-Medium.ttf
6e1fc228a8318251a6e569502ec57bac1e4656c582f92f59ccecc4688e039b98  rajdhani/Rajdhani-Regular.ttf
94bbd25a18ca665999feb05a537de9fd2b860dcfb78bbe9ca00270825bf235da  rajdhani/Rajdhani-SemiBold.ttf
```
