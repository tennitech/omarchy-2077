# Devin automation: fix upstream drift

**Only works while a Devin plan is active.** Without one, handle drift issues by hand with `docs/MAINTAINING.md`; nothing else depends on this recipe.

## Trigger

GitHub issue in `tennitech/omarchy-2077` labelled `drift` (opened or edited by the `upstream-watch` workflow; there is at most one open, titled `Upstream drift`). Ignore further edits to the same issue while a session for it is still running.

## Session prompt

```
Fix GitHub issue #{issue_number} ("Upstream drift") in tennitech/omarchy-2077.
Read AGENTS.md, then docs/MAINTAINING.md section "Handling a drift issue", then the issue body: it is the work order.
Work on one branch named drift-<short head sha from the issue>, one PR, "Fixes #{issue_number}".
Tick every checklist item in the PR description, with a one-line note for items that needed no change.
Run tools/check and the scenes workflow on the branch; set compat/pin to the head commit in the same PR;
re-run tools/upstream-watch against that commit and paste its exit status.
If a change contradicts an ADR in docs/decisions/, stop and say so in the PR instead of working around it.
Do not merge.
```

## Mode and spend cap

- Mode: Fusion.
- Spend cap: the plan's default per-session cap; drift fixes are usually one file to a few files. A session that hits the cap stops and reports in the PR; restart it with a larger cap at most once.
