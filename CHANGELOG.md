# Changelog

All notable changes to vstack are listed here. Versions follow [Semantic Versioning](https://semver.org).

## [0.1.0] - 2026-12-04

First public release.

- Iteration flow: `vstack`, `vs-think`, `vs-plan`, `vs-build`, `vs-hunt`, `vs-fix`, `vs-trim`, `vs-verify`, `vs-ship`.
- `vs-report`: Markdown metrics for an iteration (time to deliver, time per phase, loops, bugs, size, interventions).
- Missions from plain text or GitHub issues (`<issue-url>`, `owner/repo#123`, `<description> -i owner/repo`).
- Parallel iterations in isolated git worktrees, with real-clock timing per phase.
- Principles: correct, minimal, clear, honest, codebase as memory, write short (in the mission's language).
- Install as a Claude Code plugin, with `npx skills add`, or with `install.sh` (Claude Code, Codex, Grok Build, `~/.agents/skills`).
- READMEs in English, 繁體中文 and 日本語.
