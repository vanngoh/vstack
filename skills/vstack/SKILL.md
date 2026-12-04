---
name: vstack
description: Run one full autonomous iteration (think → plan → build → hunt → fix → trim → verify → ship) on a mission given as plain text or a GitHub issue, aiming for verified, minimal code and a plain-language result anyone can follow. Use when the user says "vstack", "/vstack <mission>", "run an iteration", or wants an idea taken all the way to a shipped, tested change.
---

# vstack — iteration orchestrator

Read `PRINCIPLES.md` (next to this file) first. It governs every phase.

## Input
A mission, in one of three forms. It may come from a PM, not an engineer: read it for the outcome they want, not for technical instructions.

| Form | What happens |
|---|---|
| `/vstack <issue-url>` or `/vstack owner/repo#123` | The issue is the mission. Read its title, body and comments (`gh issue view 123 -R owner/repo --json title,body,comments,url`). |
| `/vstack #123` | Same, in the repo of the current directory. If the current directory is not a single repo, ask once which repo (counts as an intervention). |
| `/vstack <description> -i owner/repo` | Search that repo's open issues for the same request (`gh issue list -R owner/repo --state open --search "<key words>"`). If one clearly asks for the same outcome, use it and say so. Otherwise create an issue: title = plain-language summary, body = the description plus "Possibly related: #…" for near matches. Then proceed as with an issue. |
| `/vstack <description>` | No issue is read or created. |

Record the issue URL in `status.json` (`issue`). The issue only defines the mission; which repos to change is decided in `vs-plan`.

Optional flags:
- `--gate` : pause for user approval after the plan (default: no pause, fully autonomous)
- `--max-loops N` : max hunt/fix/trim/verify loops (default 3)
- `--no-ship` : stop after verify

## Flow

```
think → plan → build → ┌→ hunt → fix → trim → verify ┐→ ship
                       └──────── loop if gate fails ──┘
```

1. Set up isolation (PRINCIPLES, Iteration state): generate the iteration id, find `STATE_ROOT`, create `$STATE_ROOT/.vstack/iterations/<id>/` with `status.json` (`started_at` from the real clock), and create the iteration worktree on `vstack/<id>` from the base branch. Work only inside that worktree from here on. Read the repo's agent instruction file (`AGENTS.md` / `CLAUDE.md`) and the code around the mission. The codebase is the memory (PRINCIPLES §5); there is no separate learnings file.
2. Run each phase by following its skill: `vs-think`, `vs-plan`, `vs-build`. If a phase skill is unavailable, follow its intent from PRINCIPLES.md.
3. Quality loop — repeat up to `--max-loops`:
   - `vs-hunt` (in a fresh subagent that did not write the code, if subagents exist)
   - `vs-fix` for every open P0/P1
   - `vs-trim`
   - `vs-verify`
   - **Exit gate:** 0 open P0/P1, all applicable checks `pass`, `net_lines ≤ line_budget × 1.2`. If met, leave the loop.
4. If the gate still fails after the last loop: set `phase: "blocked"`, `outcome: "blocked"`, `ended_at`, and the reason in plain language. Keep the worktree so a human can inspect it. Stop. Do not ship.
5. `vs-ship` (unless `--no-ship`). Set `phase: "done"`, `outcome: "shipped"`, `ended_at`.

## Rules
- Update `status.json` at every phase change, with real timestamps, so outside tools and `vs-report` can follow progress.
- Do not ask the user questions mid-iteration except for irreversible + ambiguous decisions (see PRINCIPLES §4). Each pause is a `waiting` phase and counts in `interventions`. Record other decisions in the relevant file and continue.
- Other iterations may be running in parallel on the same repo. Never touch the main checkout's files or branch, another iteration's worktree, or another iteration's state folder.
- Parallelize independent work (e.g., several hunters on different areas) only when the files do not overlap.

## Final report
Write it for a PM first, an engineer second. Plain language, no jargon in the first block.

**For everyone**
- What was delivered, in one or two sentences a user would understand (or why it is blocked and what decision is needed)
- Status: shipped (PR waiting for review) / blocked
- Time spent: total duration, and the slowest phase

**For engineers**
- Net lines vs budget, loops used
- Findings: found / fixed / deferred
- Checks, with evidence in `verify.md`
- PR link

Then show the `vs-report` table for this iteration.
