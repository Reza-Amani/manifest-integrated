#!/usr/bin/env bash
# Links .claude/skills to .agents/skills on macOS/Linux.
# .agents/skills is the real skill directory. Claude Code reads .claude/skills.
# Safe to re-run. Run it once after each clone. Adding, renaming, or removing a
# skill does not require running it again.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
skills="$root/.agents/skills"
claude="$root/.claude"
link="$claude/skills"

if [ ! -d "$skills" ]; then
  echo "error: .agents/skills does not exist: $skills" >&2
  exit 1
fi

mkdir -p "$claude"

if [ -L "$link" ]; then
  target="$(readlink "$link")"
  resolved="$(cd "$claude" && cd "$target" && pwd)"
  if [ "$resolved" = "$skills" ]; then
    echo "Already linked: $link -> $skills"
    exit 0
  fi
  echo "error: $link points at '$target', not .agents/skills. Remove it yourself if you want this script to recreate it." >&2
  exit 1
fi

if [ -e "$link" ]; then
  echo "error: $link already exists and is not a symlink. Remove it yourself if you want this script to create the link." >&2
  exit 1
fi

ln -s "../.agents/skills" "$link"
echo "linked $link -> ../.agents/skills"
