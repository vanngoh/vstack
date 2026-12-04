---
name: vs-build
description: vstack implementation phase. Implement the plan test-first with the smallest diff. Use for "vs-build", "implement the plan", or as step 3 of a vstack iteration.
---

# vs-build — implement to the plan, nothing more

Follow vstack PRINCIPLES (`../vstack/PRINCIPLES.md`). Input: `plan.md`.

## Steps
1. Work in the iteration's worktree (`worktree` in `status.json`). If this skill runs on its own and there is none, set one up exactly as PRINCIPLES (Iteration state) describes. Never edit the main checkout.
2. For each behavior in the test plan:
   1. Write the test. Run it. Confirm it fails for the right reason.
   2. Write the least code that makes it pass.
   3. Run the tests again.
3. Stick to the skeleton. If the plan turns out wrong, update `plan.md` (what changed and why) before diverging. Never add scope that is not in the brief.
4. Commit in small logical steps with clear messages.
5. Run the project's full test, type and lint commands once at the end. Note the results; do not fix unrelated pre-existing failures, but list them.

## Do not
- Add features, options, or "nice to haves" outside the plan.
- Leave TODOs, commented-out code, debug prints, or dead code.
- Silence errors, type checks or lint rules to get green.

Update `status.json`: `phase: "hunt"`, `tests_added` (new test cases written), `net_lines` (from `git diff --shortstat` against the base, excluding tests).
