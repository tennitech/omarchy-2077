# Running this build with Devin: the owner's runbook

Written 2026-11-23 from Cognition's docs and pricing page. Items marked **check** could not be confirmed from public sources; look at your own account. Sources are in `RESEARCH.md`.

## 0. Before spending anything (5 minutes)

1. **Check** Settings > Billing: plan name, the date the free month ends, whether it renews automatically at $200, how much of the $50 credit is left and when it expires. Third-party reports of the promotion say the credits work **only for Bots** and **expire 7 days after redemption**, and that the plan may renew at full price. Put a calendar reminder two days before the end date to cancel.
2. Set a hard spend limit for on-demand usage (Billing) to $0 or a small number so nothing can bill a card when the weekly quota runs out. When both quota and credits are empty, sessions pause; nothing is lost.
3. **Check** the weekly quota meter and its reset day. Cognition does not publish the size of the Max quota, so the first wave of this project is also how you measure it.

## 1. One-time setup (15 minutes)

1. Connect GitHub and install the Devin GitHub app on **only** `tennitech/omarchy-2077`.
2. In the repo's Devin settings, leave the machine as the default for now. T01 writes `devin/blueprint.yaml` (QEMU, ImageMagick, ffmpeg, qmllint, the cached Omarchy VM image); when the Bot asks, paste it under Settings > Machine > Blueprint for the repo so later sessions start ready.
3. Turn on **Computer use** for the organisation if it is off (needed only if an agent wants to look at its own desktop; the plan's screenshots do not depend on it).
4. Nothing to do for the reference video: it is attached to the `reference-v1` release and agents fetch it from there.

## 2. Create the Bot (5 minutes)

Sidebar > Bots > Create > Start from scratch.

- Name: `Foreman`.
- Instructions: paste `devin/bot-instructions.md` (below the line).
- Repository: `tennitech/omarchy-2077`.
- Bot mode: **Normal**. Child capability (default mode for the sessions it spawns): **Fusion**. The Bot overrides per task from `tasks/README.md`.
- Send `devin/kickoff.md` (below the line) as the first message.

Then leave it. It reports in "Needs you" only for gates, the blueprint, sudo or spending decisions.

## 3. Modes and what they are for

| Mode | Use here | Why |
|---|---|---|
| Normal | Visual tasks: kit, bar, menu, hub frame, toasts, title, FX, motion, wallpapers; all reviewers | Frontier model throughout; judging screenshots is where cheap models fail |
| Fusion | Logic-heavy or well-specified tasks: tokens generator, hub data tabs, installer, doctor, upstream watch, icons, cursor, sound | Frontier lead with a cheaper sidekick; Cognition's recommended default, noticeably cheaper |
| Lite / SWE | Bulk config files in T15b and T15c | High volume, low judgement |
| Ultra | Only a retry of T04 after a failed Gate A | "Significantly more expensive" per the docs |
| Fast variants | Never | About 2x speed for about 4x cost |

Which model sits behind each mode is **not published**; the pickers in your account are the truth. If the session UI lets you choose the model, prefer the strongest available for Normal-mode visual tasks.

## 4. Getting the most from the free month

- **Week 1 is the important one.** If the $50 credit is Bots-only and expires in 7 days, spend it on Wave 1 and the start of Wave 2 through the Bot. Start today.
- **Measure after T01.** `docs/BUDGET.md` will show how much quota two tasks used. Multiply: the project is about 30 sessions including reviews. If the projection exceeds four weeks of quota, tell the Bot `P0 only until further notice` and drop Normal to Fusion for T05 to T11 builders (keep reviewers on Normal).
- **Parallelism is capped at 3** in the Bot's instructions. Raising it finishes sooner but does not save quota, and makes merge order harder.
- **Do not chat with sessions.** Every message wakes a session and costs. Comment on the PR instead (Devin responds to PR comments) or tell the Bot.
- **Keep Claude for the gates.** Three short reviews (`devin/gate-review.md`). Everything else in this plan is designed not to need it.
- **If quota runs out mid-week:** sessions pause and can be resumed for 14 days. Wait for the reset rather than buying credits; nothing in the plan is time-critical except the credit expiry and the end of the free month.

Rough expectation, not a promise: Wave 1 in 2 to 4 days, Wave 2 in about a week, Waves 3 and 4 in the second and third weeks, leaving the fourth for Gate C fixes.

## 5. What you do, start to finish

| When | You | Time |
|---|---|---|
| Day 0 | Sections 0 to 2 above | 30 min |
| Day 1 | Read the Bot's first daily note: KVM result, tasks started. Apply the blueprint when asked | 5 min |
| After T04 | **Gate A.** Download the zip, run the review in `devin/gate-review.md`, hand the result file to the Bot. Expect one or two rounds | 20 min per round |
| After Wave 2 | **Gate B.** Same procedure with the scenes | 30 min per round |
| Any time | Glance at the daily note. Answer "Needs you" items. Each has a safe default after 48 hours | 2 min a day |
| After Wave 4 | **Gate C.** On the Mac: install Try Omarchy (the `.dmg` from `github.com/omacom/try-omarchy/releases`; Apple Silicon, macOS 15+, about 15 GB free), open a terminal in it, then `git clone` this repo (or put a checkout in the shared Mac folder) and run `./install.sh`. Use it for an hour. Run `omarchy update`. Run `./uninstall.sh` and confirm stock Omarchy is back. Write what bothered you as a list and give it to the Bot | 1 to 2 h |
| Before the month ends | Cancel or downgrade Devin. The nightly upstream watch keeps running on GitHub Actions for free and files an issue when Omarchy changes something; any agent can work from that issue | 5 min |

## 6. If things go wrong

| Symptom | Do |
|---|---|
| Gate A fails twice | Stop the Bot from starting Wave 2. Either allow one Ultra retry of T04, or spend one focused Claude session fixing `shell/kit/` directly. The kit is small and everything inherits from it, so this is the best place to spend a strong model |
| No KVM on Devin machines and the CI loop is too slow | Tell the Bot to batch: implement several states per push so each CI run (about 10 minutes) checks many things |
| A child session loops or burns quota | Stop it from the session page; tell the Bot to restart the task from its last pushed commit with a spend cap |
| PRs conflict | The tasks own disjoint directories, so this means a task wrote outside "Owns". Tell the Bot to split the offending change into a `kit:` or `tokens:` PR |
| Actions minutes run low (2,000 a month on a free private repo) | Tell the Bot to run scenes on PRs only when labelled `scenes`, and keep the nightly watch |
| The Bot wants to change the architecture | No. Point it at `docs/decisions/`. A new ADR needs your approval |
| Bots are unavailable on your plan after the promotion | Run tasks by hand with `devin/session-prompt.md`, one session per task, same order |

## 7. Not using Devin at all

The repo does not depend on Devin. `AGENTS.md`, the skills in `.agents/skills/` and the task files work with any coding agent that reads a repository: give it the prompt in `devin/session-prompt.md`.
