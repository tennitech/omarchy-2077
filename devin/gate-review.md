# Gate reviews with Claude (Fable)

Gates are the only place this project spends Claude usage after planning. Each is one short conversation.

1. Download the gate zip from the Bot's "Needs you" item and unzip it somewhere.
2. Open Claude Code in a checkout of this repo (or attach the folder) and say:

```
Gate <A|B|C> review for Omarchy 2077. Evidence is in <path to unzipped folder>; start with index.md.
Compare each side-by-side against docs/DESIGN.md and the reference screenshots. Be strict: the bar is that someone who knows the game would take our screen for a real one.
Give me (1) pass or fail, (2) a numbered list of concrete differences with the file and region each refers to, ordered by how much they hurt the look, (3) which are kit or token problems versus surface problems.
Write the list to docs/gates/gate-<x>-review-<n>.md so I can hand it to the Devin Bot.
```

3. Commit that file and tell the Bot: `Gate <X> review is in docs/gates/gate-<x>-review-<n>.md. Result: <pass|fail>. Fix every item, then resubmit.` On a pass, tell it to record the gate as passed and continue.

If Gate A fails twice, do not let more waves build on it. The cheapest fix at that point is to have Claude write or correct the kit components directly (one focused session on `shell/kit/`), then hand back to Devin.
