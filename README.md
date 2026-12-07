# vstack

**English** | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md)

Skills that let an AI coding agent take a mission (a plain-language request or a GitHub issue) from idea to a verified, minimal pull request:

think → plan → build → hunt → fix → trim → verify → ship

One full run is an **iteration**. Iterations have no fixed length, but the real time of every phase is recorded, so anyone, including a PM, can see how long delivery took and where the time went.

- **Flow** inspired by [gstack](https://github.com/garrytan/gstack): specialist roles chained into one process.
- **Quality bar** inspired by [pstack](https://github.com/cursor/plugins/tree/main/pstack): write less, verify every line.
- **New in vstack**: measured time per phase, `/vs-report` metrics tables, isolated worktrees for parallel iterations, and short, plain-language comments on issues and PRs.

Works with Claude Code, Codex, Grok Build and any agent that reads Agent Skills (`SKILL.md`).

## Flow

```
think → plan → build → ┌→ hunt → fix → trim → verify ┐→ ship
                       └──── repeat if the gate fails ─┘ (3 loops by default)
```

| Command | Role | Output |
|---|---|---|
| [`/vstack <mission>`](skills/vstack/SKILL.md) | Orchestrator: runs every phase of one iteration | Plain-language final report |
| [`/vs-think`](skills/vs-think/SKILL.md) | PM: reframes the problem and cuts it to the smallest valuable slice | `brief.md` |
| [`/vs-plan`](skills/vs-plan/SKILL.md) | Architect: types and signatures first, a line budget and a test plan | `plan.md` |
| [`/vs-build`](skills/vs-build/SKILL.md) | Engineer: test-first, builds only what the plan says | Code and tests |
| [`/vs-hunt`](skills/vs-hunt/SKILL.md) | Adversarial reviewer, run in a fresh subagent that did not write the code | `findings.md` |
| [`/vs-fix`](skills/vs-fix/SKILL.md) | Debugger: root-cause fixes, each with a regression test | Fixes |
| [`/vs-trim`](skills/vs-trim/SKILL.md) | Simplifier: removes AI slop with a 12-point checklist | A smaller diff |
| [`/vs-verify`](skills/vs-verify/SKILL.md) | QA: tests, types, lint and end-to-end, all with evidence | `verify.md` and the gate decision |
| [`/vs-ship`](skills/vs-ship/SKILL.md) | Release: opens an honest PR; never merges or deploys on its own | PR |
| [`/vs-report`](skills/vs-report/SKILL.md) | Metrics: time, loops, bugs and size of an iteration | Markdown tables |

Every phase also works on its own.

## The gate

An iteration ships only when all of these hold. Otherwise it loops back to hunt; if the loops run out, it stops as `blocked` with the reason in plain language.

1. Tests, types, lint and end-to-end checks all pass
2. No open P0/P1 bugs
3. Net added lines stay within 1.2× the planned budget
4. "Done" from the brief has been demonstrated end to end

## Install

**Claude Code** (as a plugin, Claude Code 2.1.275 or later):

1. Add into the marketplace.
```
claude plugin marketplace add vanngoh/vstack
```
2. Load it.
```
claude plugin install vstack@vstack
```

As a plugin, the commands are namespaced: `/vstack:vstack`, `/vstack:vs-think`, `/vstack:vs-report`, and so on.

**Any Agent Skills host** (Claude Code, Codex, Cursor, Grok Build and others):

```sh
npx skills add vanngoh/vstack
```

**Manual install:**

```sh
git clone https://github.com/vanngoh/vstack && cd vstack
./install.sh            # Claude Code, all projects
./install.sh --project  # Claude Code, current repo only
./install.sh --codex    # Codex
./install.sh --grok     # Grok Build
./install.sh --agents   # grok-cli and other hosts that read ~/.agents/skills
```

Grok Build also reads Claude Code plugins and `.claude/skills/`. For unattended runs (CI, schedules), use headless mode, e.g. `claude -p "/vstack <mission>"` or `grok -p "/vstack <mission>"`.

## Usage

```
/vstack https://github.com/acme/app/issues/123        # an existing issue is the mission
/vstack acme/app#123                                   # same, short form
/vstack Let users search members by name -i acme/app   # find a matching issue, or open one
/vstack Fix the occasional double charge at checkout --gate --max-loops 5
```

| Input | What happens |
|---|---|
| Issue URL or `owner/repo#123` | Reads the issue's title, body and comments as the mission. The PR says `Closes owner/repo#123`, so merging closes the issue. |
| `#123` | Uses the repo of the current directory; asks once if that is ambiguous. |
| `<description> -i owner/repo` | Looks for a matching open issue in that repo and uses it; otherwise opens a new one. |
| `<description>` | No issue is read or created. |

The issue only defines the mission; `vs-plan` decides which repos to change.

- `--gate`: pause for your approval after the plan
- `--max-loops N`: maximum quality loops
- `--no-ship`: stop after verify, without opening a PR

## Metrics: `/vs-report`

`/vs-report` replies with Markdown tables for the latest iteration, ready to paste into an issue or PR. Name an id, or ask for "the last 5", to see others.

| Metric | Meaning |
|---|---|
| Time to deliver | From start to PR opened |
| Agent time / waiting | Time the agent worked vs time it waited for people |
| Quality loops | Loops used; one loop is a "first pass" |
| Bugs found → fixed | By severity |
| Size | Net added lines vs the budget |
| Trimmed | Lines `vs-trim` removed |
| Tests added | New test cases |
| Human interventions | How often a person had to step in (fewer means more autonomous) |
| Time per phase | Runs, time and share of total for each phase |

Every number comes from real timestamps in `status.json`; nothing is estimated.

## Parallel iterations

Several sessions can run `/vstack` on the same repo at once without interfering:

- Each iteration works in its own git worktree (`~/.vstack/worktrees/<repo>/<id>`) on its own branch (`vstack/<id>`); the main checkout is never touched.
- Ids include the time and a random part (e.g. `2026-12-04-1740-a3f9-member-search`), so they never collide.
- All iteration state lives in the main checkout's `.vstack/iterations/`, so reports and dashboards see every iteration.
- Two PRs that change the same file meet an ordinary merge conflict, handled like any human collaboration.

## For dashboards and GUIs

Each iteration keeps its state in `.vstack/iterations/<id>/`:

```
brief.md  plan.md  findings.md  verify.md  status.json
```

The `status.json` schema is in [PRINCIPLES.md](skills/vstack/PRINCIPLES.md). Watching these files is enough to show a board (current phase), time per phase, bug counts, check results, size vs budget, and what is blocked. Execution and management stay fully separate.

## Memory: the codebase is the memory

Like pstack, vstack keeps no separate learnings file. Anything learned is written where the next agent will meet it, in this order:

1. **A test**: bugs, edge cases, contracts between modules. Tests cannot go stale silently.
2. **A type or a name**: make the wrong use impossible or obvious.
3. **A why-comment** at the exact spot: a non-obvious constraint or trap.
4. **`AGENTS.md` / `CLAUDE.md`**: only what code cannot express, such as how to build, test and run.

## Short comments, in your language

Agents write to issues and PRs under hard length limits: the point first, no preamble, no praise, no restating the diff.

| Type | Limit |
|---|---|
| Issue comment | 6 lines |
| PR description | 10 lines; evidence goes in a collapsed `<details>` |
| Code review | One comment per real problem, at most 2 sentences: what breaks, then the fix. No style nits, no summary comment |

Everything people read is written in the language of the mission or issue. Code, comments and commit messages follow the repo's convention.

## Principles

Full text in [PRINCIPLES.md](skills/vstack/PRINCIPLES.md). In priority order: **correct > minimal > clear > honest > codebase as memory > write short**.

## Credits and license

The flow is inspired by [gstack](https://github.com/garrytan/gstack) (Garry Tan) and the minimalism by [pstack](https://github.com/cursor/plugins/tree/main/pstack) (Lauren Tan). All vstack content is written from scratch; no code or text is copied from those projects.

[MIT License](LICENSE) · [Changelog](CHANGELOG.md)
