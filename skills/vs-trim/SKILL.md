---
name: vs-trim
description: vstack simplification phase. Remove AI slop and shrink the branch diff without changing behavior. Use for "vs-trim", "deslop", "simplify this", "make it minimal", or after vs-fix in a vstack iteration.
---

# vs-trim — make it smaller and plainer

Follow vstack PRINCIPLES (`../vstack/PRINCIPLES.md`). Scope: only the lines changed on this branch. Behavior must not change; the tests are the guard.

## Checklist — fix every hit in the diff
- [ ] Abstractions, interfaces, factories or classes with one implementation or caller → inline
- [ ] Parameters, options, flags or config nobody passes → delete
- [ ] Wrappers around a single call → call it directly
- [ ] Defensive checks for impossible states (already ruled out by types or callers) → delete
- [ ] try/catch that only re-throws or logs and swallows → delete or handle properly
- [ ] Comments that restate the code, banner comments, changelog comments → delete
- [ ] Dead code, unused imports, commented-out code, debug output → delete
- [ ] Duplicated logic that already exists elsewhere in the codebase → reuse the existing one
- [ ] New dependency that a few local lines can replace → replace
- [ ] Deep nesting → early returns
- [ ] Vague names (`data`, `handler`, `utils`, `manager`, `helper`) → precise names
- [ ] Code style that differs from the surrounding file → match the file

## Steps
1. Go through the checklist file by file.
2. After each file, run the tests touching it. If anything fails, revert that change.
3. Re-measure `net_lines`. Report before → after.

Update `status.json`: `net_lines`, add the lines this pass removed to `trim_removed`, `phase: "verify"`.
