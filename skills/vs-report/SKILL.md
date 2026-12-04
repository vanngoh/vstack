---
name: vs-report
description: Show a vstack iteration's metrics as Markdown tables - time to deliver, time per phase, loops, bugs, size and human interventions - ready to paste into an issue or PR. Use for "vs-report", "how did this iteration go", "how long did it take", or at the end of a vstack iteration.
---

# vs-report — the numbers of one iteration

Follow vstack PRINCIPLES (`../vstack/PRINCIPLES.md`). Read only: never change code, PRs or state.

## Which iteration
- Default: the most recent one by `started_at` in `$STATE_ROOT/.vstack/iterations/` (find `STATE_ROOT` as PRINCIPLES describes, so this works from any worktree).
- If the user names an id, or says "last N", use those. For several iterations, give one compact row per iteration instead of the full report.

## Rules
- Every number comes from `status.json`. Compute durations and sums with a short script (`python3` or `jq`), never by hand.
- Format durations as `1 h 05 min` / `12 min`. If the iteration is still running, measure up to now and mark it "so far".
- If a field is missing (e.g. an older iteration), write `—`. Never estimate.

## Output
Reply with exactly these two tables in Markdown, then at most two sentences pointing out anything notable (e.g. "verify took 40% of the time: e2e tests are slow", "passed on the first loop"). Nothing else.

**<summary>** (`<id>`)

| Metric | Value |
|---|---|
| Status | Shipped (PR link) / Blocked: reason / In progress: current phase |
| Time to deliver | `started_at` → `ended_at` (or now) |
| Agent time / waiting on people | sum of non-`waiting` phases / sum of `waiting` phases |
| Quality loops | `loop` used; "first pass" if 1 and shipped |
| Bugs found → fixed | P0 x · P1 y · P2 z → fixed n |
| Size | `net_lines` / `line_budget` (percent of budget) |
| Trimmed | `trim_removed` lines removed by vs-trim |
| Tests added | `tests_added` |
| Human interventions | `interventions` |
| Checks | ✓/✕ per check, `n/a` omitted |

| Phase | Runs | Time | Share |
|---|---|---|---|
| think | 1 | 6 min | 5% |
| … one row per phase that ran, in flow order, `waiting` last … | | | |
| **Total** | | **…** | **100%** |

"Runs" counts the entries for that phase (above 1 means it repeated in later loops). "Share" is of total time.
