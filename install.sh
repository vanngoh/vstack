#!/usr/bin/env sh
# Install vstack skills.
#   ./install.sh            -> ~/.claude/skills (Claude Code, all projects)
#   ./install.sh --project  -> ./.claude/skills (current repo only)
#   ./install.sh --codex    -> ~/.codex/skills
#   ./install.sh --grok     -> ~/.grok/skills (Grok Build)
#   ./install.sh --agents   -> ~/.agents/skills (Grok Build, grok-cli and other Agent Skills hosts)
set -eu

src="$(cd "$(dirname "$0")" && pwd)/skills"

case "${1:-}" in
  --project) dest="$PWD/.claude/skills" ;;
  --codex)   dest="$HOME/.codex/skills" ;;
  --grok)    dest="$HOME/.grok/skills" ;;
  --agents)  dest="$HOME/.agents/skills" ;;
  "")        dest="$HOME/.claude/skills" ;;
  *) echo "usage: $0 [--project|--codex|--grok|--agents]" >&2; exit 1 ;;
esac

mkdir -p "$dest"
for dir in "$src"/*/; do
  name="$(basename "$dir")"
  rm -rf "${dest:?}/$name"
  cp -R "$dir" "$dest/$name"
  echo "installed $name -> $dest/$name"
done
echo "done. In your agent, run: /vstack <mission>"
