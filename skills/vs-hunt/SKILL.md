---
name: vs-hunt
description: vstack adversarial review phase. Hunt for real bugs in the branch diff with fresh eyes and rank them by severity. Use for "vs-hunt", "find bugs", "adversarial review", "tear this apart", or as the first step of the vstack quality loop.
---

# vs-hunt — find what breaks

Follow vstack PRINCIPLES (`../vstack/PRINCIPLES.md`).

## Independence
The hunter must not grade its own work. If subagents are available, run this phase in a fresh subagent given only: the brief, the plan, and the diff. If a second model or CLI (e.g., Codex) is available, run a second independent hunter and merge the findings.

## Steps
1. Read the diff against the base branch, then the surrounding code it calls and is called by.
2. Attack it. For each change ask:
   - What input, state, ordering or timing breaks it? (empty, null, huge, unicode, concurrent, retried, partial failure)
   - What did it break elsewhere? (callers, contracts, migrations, performance)
   - Security: injection, auth bypass, secrets, unsafe deserialization, path traversal.
   - Does it actually meet "Done means" in the brief?
3. Prove each finding: a failing test, a reproduction command, or an exact code path. Drop anything you cannot substantiate.

## Severity
- **P0** crash, data loss, security hole, or "done" not met
- **P1** wrong behavior in a realistic case
- **P2** edge case unlikely in practice
- Style or simplicity issues are not bugs: pass them to `vs-trim`, do not file them here.

## Output
Append to `findings.md`, one entry per finding:
```
### F<n> [P0|P1|P2] <title> — open
Where: path:line
Proof: <test / command / code path>
Why it matters: <one line>
```
If asked to review a PR on GitHub, post one review comment per P0/P1 finding on the exact line, following PRINCIPLES §6: at most 2 sentences, what breaks then the fix, e.g. `[P1] Empty search string returns every member, including deactivated ones. Filter on active before matching.` Post P2 only if asked. No summary comment, no praise.

Update `status.json`: `findings` counts, `phase: "fix"` (or `"trim"` if no open P0/P1).
