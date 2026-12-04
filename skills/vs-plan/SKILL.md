---
name: vs-plan
description: vstack architecture phase. Design types, signatures and module boundaries before implementation, set a line budget and a test plan. Use for "vs-plan", "plan this", "architect this", or as step 2 of a vstack iteration.
---

# vs-plan — design the skeleton, budget the diff

Follow vstack PRINCIPLES (`../vstack/PRINCIPLES.md`). Input: `brief.md`.

## Steps
1. Map the relevant code: entry points, data flow, existing patterns, and who owns what. Put new code where the codebase already puts similar code.
2. Write the skeleton first: the types, function signatures and module boundaries the slice needs, as real code stubs or in `plan.md`. The design lives in the signatures.
3. Challenge the skeleton:
   - Can any new type, function or file be removed by reusing what exists?
   - Does every abstraction have at least two real callers? If not, inline it.
   - Is any new dependency avoidable?
4. Write the test plan: the behaviors that prove "done", the edge cases, and the failure modes. Name test files.
5. Set a **line budget**: an honest estimate of net added lines (added − deleted, excluding tests). Smaller is better; explain anything over 200.

## Output
`plan.md`:
- **Skeleton** (types and signatures)
- **Files** to create / change / delete
- **Test plan** (behavior → test)
- **Line budget** and the reasoning behind it
- **Decisions** made and the rejected alternatives (one line each)

Update `status.json`: `phase: "build"`, `line_budget`.
If the iteration runs with `--gate`, stop here and ask for approval (record the pause as a `waiting` phase and count it in `interventions`).
