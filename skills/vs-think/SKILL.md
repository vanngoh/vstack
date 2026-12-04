---
name: vs-think
description: vstack ideation phase. Reframe a feature idea or problem before any code, and cut it to the smallest valuable slice. Use for "vs-think", "office hours", "is this the right thing to build", or as step 1 of a vstack iteration.
---

# vs-think — reframe before building

Follow vstack PRINCIPLES (`../vstack/PRINCIPLES.md`). Write no code in this phase.

## Steps
1. Read the mission (and the whole issue thread, if there is one), the repo README, and the code it touches. Learn what exists before proposing anything.
2. Answer the forcing questions, briefly and concretely:
   1. Who has this problem, and what do they do today without it?
   2. What does "done" look like from the user's side, in one sentence?
   3. What is the smallest slice that delivers that, shippable in one iteration?
   4. What can be reused or deleted instead of built?
   5. What would make this a waste of time? (wrong user, wrong problem, already solved)
   6. What are the non-goals?
3. Propose up to 3 alternative framings if the request looks like a symptom of a bigger or different problem. Pick one and say why.
4. If the honest answer to Q5 is "probably a waste", say so and stop the iteration with `phase: "blocked"`, `outcome: "blocked"`.

## Output
`brief.md`, at most one page:
- **Problem** (2–3 lines)
- **Done means** (1 line, user-observable)
- **Slice** (bullets, smallest valuable scope)
- **Reuse / delete** opportunities
- **Non-goals**
- **Risks / open questions** (only real ones)

If the iteration has an issue, post one comment there, following PRINCIPLES §6 (at most 6 lines), e.g.:

```
Working on this: users can search the member list by name.
- Scope: name search only; filters are out of scope.
- Done when: typing part of a name narrows the list instantly.
```

Add a line only for a real open question or a concern that the request may be the wrong thing to build.

Update `status.json`: `phase: "plan"`, `summary` (one plain-language sentence a non-engineer understands, e.g. "Users can search the member list by name").
