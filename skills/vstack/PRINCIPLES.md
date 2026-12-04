# vstack principles

Every vstack phase obeys these. When two rules conflict, the earlier one wins.

## 1. Correct
- Nothing is done until it is verified with evidence (command output, test result, screenshot). "Should work" is not evidence.
- Fix root causes, not symptoms. Every bug fix ships with a test that failed before the fix.
- Never weaken, skip or delete a test to make it pass.

## 2. Minimal
- The best diff is the smallest one that fully solves the problem. Deleting code is progress.
- No speculative code: no abstraction with one caller, no config nobody sets, no parameter nobody passes, no "for later".
- No wrappers around a single call. No new dependency when ~20 lines of local code will do.
- No defensive checks for states the types or callers already rule out. Validate at boundaries only.
- Comments explain *why*, never *what*. Delete comments that restate the code.
- Match the codebase's existing patterns before inventing new ones.

## 3. Clear
- Names say what a thing is. Types and signatures carry the design; read them before the bodies.
- One function, one job. Prefer flat over nested, data over classes, plain over clever.

## 4. Honest
- Report what was done, what was not, and what is uncertain. Never claim a check ran if it did not.
- Stop and ask only for decisions that are irreversible and genuinely ambiguous (data deletion, public API breaks, money, production deploys). Otherwise decide, record the decision, continue.

## 5. The codebase is the memory
There is no learnings file. Anything worth remembering is encoded in the code, where the next agent will meet it anyway. The moment you learn something, put it in the first place on this list that can hold it:

1. **A test** — a bug, an edge case, a contract between modules. Tests cannot go stale silently.
2. **A type or a name** — make the wrong use impossible or obvious.
3. **A why-comment** at the exact spot — a non-obvious constraint, a trap, a reason for an odd choice.
4. **The agent instruction file** (`AGENTS.md` / `CLAUDE.md`) — only for what code cannot express: how to build, test and run; repo-wide conventions. Keep it short; edit or delete stale lines instead of appending.

Never write a lesson that just describes the code; the code already says it.

## 6. Write short
Everything a person reads (issue comments, PR descriptions, review comments, replies) is short and to the point. People skim; long AI text gets ignored.

- **Lead with the point.** The first line says the outcome or the problem. No preamble, no "I have reviewed…", no praise, no closing summary.
- **Only what the reader must know or do.** No restating the diff, the issue or the plan; link to them instead.
- **Hard limits:**
  - Issue comment: at most 6 lines.
  - PR description: at most 10 lines, plus an optional collapsed `<details>` block for evidence.
  - Review comment: one comment per real problem, at most 2 sentences: what breaks, then the fix. No style nits (vs-trim handles style). No summary comment.
- Bullets are one line each. No headings in anything under 10 lines.
- Plain words a PM can follow first; technical detail after, or in `<details>`.
- **Language:** write what people read (issue comments, PR descriptions, reports, replies, and the iteration files `brief.md`, `plan.md`, `findings.md`, `verify.md`) in the language of the mission or issue. Code, identifiers, code comments, branch names and commit messages follow the repo's existing convention (English if none).

## Iteration state
An iteration is one mission taken from idea to shipped PR (or to blocked). It has no fixed length; its real duration is measured.

### Isolation: many iterations can run at once
Several sessions may run iterations on the same repo at the same time. They must never share a working directory.

- **Iteration id**: `YYYY-MM-DD-HHMM-<4 random hex>-<short-slug>`, e.g. `2026-12-04-1740-a3f9-member-search`. Time and random part come from the system (`date`, `openssl rand -hex 2` or equivalent), never invented.
- **State root**: the main checkout, found from any worktree with
  `STATE_ROOT="$(cd "$(git rev-parse --git-common-dir)/.." && pwd)"`.
  Iteration state always lives in `$STATE_ROOT/.vstack/iterations/<id>/`, never inside a worktree, so reports and outside tools see every iteration in one place.
- **Worktree**: all code changes happen in a dedicated git worktree on branch `vstack/<id>`, outside the repo so test runners and file watchers do not pick it up:
  `git worktree add ~/.vstack/worktrees/<repo-name>/<id> -b vstack/<id> <base-branch>`
  Never switch branches or edit files in the main checkout during an iteration.
- Record the worktree path in `status.json` (`worktree`).

### State files
All phases read and write `$STATE_ROOT/.vstack/iterations/<iteration-id>/`:

| File | Written by | Purpose |
|---|---|---|
| `brief.md` | vs-think | Problem, user, smallest valuable slice, non-goals |
| `plan.md` | vs-plan | Types/signatures, files to touch, test plan, line budget |
| `findings.md` | vs-hunt | Bugs found, severity, status |
| `verify.md` | vs-verify | Evidence for every check |
| `status.json` | every phase | Machine-readable progress (schema below) |

`status.json` (keep it valid JSON):

```json
{
  "id": "2026-12-04-1740-a3f9-short-slug",
  "mission": "the user's mission, verbatim",
  "issue": "https://github.com/owner/repo/issues/123 or null",
  "summary": "one plain-language sentence a non-engineer understands",
  "phase": "think | plan | build | hunt | fix | trim | verify | ship | done | blocked",
  "outcome": "in_progress | shipped | blocked",
  "loop": 1,
  "started_at": "ISO-8601",
  "ended_at": null,
  "phases": [
    { "name": "think | plan | build | hunt | fix | trim | verify | ship | waiting", "started_at": "ISO-8601", "ended_at": "ISO-8601" }
  ],
  "line_budget": 120,
  "net_lines": 0,
  "trim_removed": 0,
  "tests_added": 0,
  "interventions": 0,
  "findings": { "P0": 0, "P1": 0, "P2": 0, "open": 0, "fixed": 0 },
  "checks": { "tests": "pending", "types": "pending", "lint": "pending", "e2e": "pending" },
  "worktree": "~/.vstack/worktrees/<repo>/<id>",
  "pr": null,
  "blocked_reason": null,
  "updated_at": "ISO-8601"
}
```

Rules:
- **Time comes from the real clock.** Get every timestamp with `date -u +%Y-%m-%dT%H:%M:%SZ` (or the platform equivalent). Never estimate or invent a time.
- On every phase change: close the current entry in `phases` (`ended_at`), append the next one, update `phase` and `updated_at`. A repeated phase in a later loop gets a new entry.
- **Waiting on a human is its own entry.** Whenever the iteration pauses for a person (the `--gate` approval, an irreversible-decision question), append a `waiting` entry for the pause and add 1 to `interventions`. This keeps agent time and waiting time apart.
- Check values: `pending | pass | fail | n/a`.
- The iteration folder is scratch state for this iteration and for outside tools; it is not long-term memory. To keep a record, run `vs-report` and paste its table into the issue or PR.
