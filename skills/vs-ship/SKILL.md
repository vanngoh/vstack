---
name: vs-ship
description: vstack release phase. Package a verified branch into a clean pull request with an honest summary. Use for "vs-ship", "ship it", "open the PR", or after vs-verify passes in a vstack iteration.
---

# vs-ship — a PR a reviewer can trust in two minutes

Follow vstack PRINCIPLES (`../vstack/PRINCIPLES.md`).

## Preconditions
`verify.md` ends with `GATE: PASS`. If not, refuse to ship and say why.

## Steps
1. **Memory check** (PRINCIPLES §5): did this iteration learn anything the code does not yet show — a wrong assumption in the plan, a wrong test command, a trap? Encode it in a test, type, name or why-comment, or as a short edit to `AGENTS.md` / `CLAUDE.md` if code cannot hold it. Most iterations need nothing here.
2. Sync with the base branch (rebase or merge, following the repo's convention). Re-run the test suite if anything came in.
3. Make sure no stray files are committed. `.vstack/` stays out of git (add it to `.gitignore` if missing).
4. Set `ended_at` and `outcome: "shipped"` in `status.json`.
5. Push the branch and open a PR (use `gh` if available). Title: the plain-language summary. Body follows PRINCIPLES §6 (at most 10 lines plus optional `<details>`):
   ```
   <What changed for users, one plain sentence.> Closes owner/repo#123
   - How: <the one or two key design decisions>
   - Size: 90/120 lines · tests +7 · bugs fixed 2
   - Verified: ✓ tests ✓ types ✓ lint ✓ e2e
   - Limits: <only if any>
   <details><summary>Evidence</summary>…command output tails, screenshots…</details>
   ```
   Use `Closes owner/repo#N` when there is an issue (the full form works across repos), so merging closes it. Omit lines that would be empty.
6. Remove the worktree (`git worktree remove <path>`); the branch stays on the remote. If review later asks for changes, recreate it with `git worktree add <path> vstack/<id>`.
7. Never merge, deploy to production, or force-push a shared branch without explicit user approval.

Update `status.json`: `phase: "done"`, `pr: "<url>"`.
