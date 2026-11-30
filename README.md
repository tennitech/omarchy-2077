# Omarchy 2077

A mod that turns stock [Omarchy](https://omarchy.org) 4 into a daily-use desktop that looks, moves and sounds like the interface of a certain cyberpunk game: the hub bar, the menus, the settings screens, the notifications, the dialogs, the type, the scanlines and the curve.

**Status: planning complete, build not started.** This repository currently holds the specification, the reference material and the work orders. The code is written by coding agents following `tasks/`.

It is a mod, not a fork: it installs into your home directory through Omarchy's own theme and shell-plugin system, survives `omarchy update`, and uninstalls cleanly.

## Start here

| You are | Read |
|---|---|
| The owner, about to start the build | [docs/DEVIN-RUNBOOK.md](docs/DEVIN-RUNBOOK.md) |
| A coding agent | [AGENTS.md](AGENTS.md), then your task in [tasks/](tasks/README.md) |
| Curious how it works | [docs/PLAN.md](docs/PLAN.md), [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) |
| Reviewing how it should look | [docs/DESIGN.md](docs/DESIGN.md), [docs/SURFACES.md](docs/SURFACES.md), [design/tokens.json](design/tokens.json) |

## Map

```
AGENTS.md            rules every agent session reads first
.agents/skills/      visual-qa and nc77-build procedures
design/tokens.json   the look, as data (source of truth)
docs/                plan, architecture, design language, surface map, testing, research, runbook
tasks/               24 work orders (T00 to T23), order and status in tasks/README.md
devin/               Bot instructions, kickoff message, single-session prompt, gate-review guide
reference/           game screenshots, catalogue, measurements, title art (private, never shipped)
tools/px.py          pixel sampler used for measurements and scorecards
```

## Platforms

Omarchy is Linux. On a Mac it runs through the [Try Omarchy](https://github.com/omacom/try-omarchy) app (Apple Silicon); on Windows, in a virtual machine. The mod is the same on all three and contains no compiled code. The Mac is the first acceptance target.

## Install (once built)

```bash
git clone https://github.com/tennitech/omarchy-2077 ~/.local/share/omarchy-2077 && ~/.local/share/omarchy-2077/install.sh
```

## Notice

Unofficial fan work, made for personal use. Not approved or endorsed by CD PROJEKT RED, and not affiliated with Omarchy, 37signals or Basecamp. No game assets are included in what the mod installs. All trademarks belong to their owners.

The code and original artwork here are under the MIT licence (`LICENSE`, scope in `NOTICE.md`), the same licence as Omarchy. Two things are not: the bundled fonts, which keep their own open licences (`fonts/README.md`), and the `reference/` directory, which holds screenshots and clips captured from the game and kept only as study material for side-by-side comparison. Those captures belong to their owners, are not licensed by this repository, and are never installed.
