---
name: vs-verify
description: vstack verification phase. Prove the change works with evidence from tests, types, lint and real end-to-end use, then decide whether the iteration gate passes. Use for "vs-verify", "verify this", "QA this", or at the end of the vstack quality loop.
---

# vs-verify — evidence or it did not happen

Follow vstack PRINCIPLES (`../vstack/PRINCIPLES.md`).

## Checks
Find the project's real commands (package.json scripts, Makefile, CI config, README). Run each one and keep the tail of its output.

| Check | How |
|---|---|
| tests | full suite, not just the new tests |
| types | the type checker, if the project has one |
| lint | the linter / formatter check, if the project has one |
| e2e | exercise "Done means" from the brief the way a user would: a real browser for web UI (screenshot each key step), the CLI for CLIs, real HTTP requests for APIs |

Mark a check `n/a` only when the project genuinely has no such tool, and say why.

## Gate
Pass only if **all** are true:
- every applicable check is `pass`
- 0 open P0/P1 in `findings.md`
- `net_lines ≤ line_budget × 1.2`, or the overrun is explained in `plan.md`
- "Done means" was demonstrated in e2e

## Output
`verify.md`: per check, the command, the result, and the output tail or screenshot path. End with `GATE: PASS` or `GATE: FAIL — <reasons>`.

Update `status.json`: `checks`, and `phase: "ship"` on pass. On fail, increment `loop` and set `phase: "hunt"` if loops remain, else `"blocked"` with `blocked_reason`.
