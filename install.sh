#!/usr/bin/env bash
# Install ModtDoctor Bug Bounty Skills into an agent skills directory.
# Usage: ./install.sh [target-dir]   (default: ~/.claude/skills)
set -euo pipefail

TARGET="${1:-$HOME/.claude/skills}"
SRC="$(cd "$(dirname "$0")" && pwd)/skills"

mkdir -p "$TARGET"
for skill in "$SRC"/*/; do
  name="$(basename "$skill")"
  rm -rf "$TARGET/$name"
  cp -r "$skill" "$TARGET/$name"
  echo "installed: $name -> $TARGET/$name"
done

echo
echo "Done. Skills installed in $TARGET"
echo "Docs and playbooks live in $(dirname "$SRC")/docs — read them any time."
