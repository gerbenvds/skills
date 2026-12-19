#!/usr/bin/env bash
# Symlink every skill in skills/ into each target dir (default: ~/.claude/skills).
# Prunes symlinks into this repo whose skill no longer exists. Never touches real directories.
#   ./install.sh [target-dir ...]      e.g. ./install.sh ~/.claude/skills ~/.agents/skills
set -euo pipefail
repo=$(cd "$(dirname "$0")" && pwd)
targets=("$@"); [[ ${#targets[@]} -gt 0 ]] || targets=("$HOME/.claude/skills")

for t in "${targets[@]}"; do
  mkdir -p "$t"
  for l in "$t"/*; do
    [[ -L $l && $(readlink "$l") == "$repo/skills/"* && ! -e $l ]] && rm "$l" && echo "pruned $l"
  done
  for s in "$repo"/skills/*/; do
    s=${s%/}; dest="$t/$(basename "$s")"
    if [[ -e $dest && ! -L $dest ]]; then echo "skip   $dest (exists, not a symlink)" >&2; continue; fi
    ln -sfn "$s" "$dest"
  done
  echo "linked $(ls "$repo/skills" | wc -l) skills into $t"
done
