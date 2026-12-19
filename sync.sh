#!/usr/bin/env bash
# Regenerate skills/ from sources.conf + patches/ + local/.
#   ./sync.sh               rebuild skills/
#   ./sync.sh bump <name>   move <name>'s ref to the upstream default branch HEAD, then rebuild
set -euo pipefail
cd "$(dirname "$0")"
CONF=sources.conf

if [[ ${1:-} == bump ]]; then
  name=${2:?usage: $0 bump <name>}
  repo=$(git config -f "$CONF" "skill.$name.repo")
  sha=$(git ls-remote "$repo" HEAD | cut -f1)
  git config -f "$CONF" "skill.$name.ref" "$sha"
  echo "$name -> $sha"
fi

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
rm -rf skills && mkdir skills

for name in $(git config -f "$CONF" --name-only --get-regexp '^skill\..*\.repo$' | sed 's/^skill\.//; s/\.repo$//'); do
  repo=$(git config -f "$CONF" "skill.$name.repo")
  ref=$(git config -f "$CONF" "skill.$name.ref")
  path=$(git config -f "$CONF" "skill.$name.path")
  [[ $ref =~ ^[0-9a-f]{40}$ ]] || { echo "error: $name: ref must be a full commit SHA" >&2; exit 1; }

  src="$tmp/$name"
  git init -q "$src"
  git -C "$src" fetch -q --depth 1 "$repo" "$ref"
  git -C "$src" -c advice.detachedHead=false checkout -q FETCH_HEAD
  [[ -f "$src/$path/SKILL.md" ]] || { echo "error: $name: no SKILL.md at $path" >&2; exit 1; }
  cp -r "$src/$path" "skills/$name"

  if compgen -G "patches/$name/*.patch" >/dev/null; then
    for p in patches/"$name"/*.patch; do
      git apply --whitespace=nowarn "$p" || { echo "error: $p no longer applies; fix or drop it" >&2; exit 1; }
    done
  fi
  echo "ok  $name @ ${ref:0:12}"
done

for d in local/*/; do
  [[ -d $d ]] || continue
  n=$(basename "$d")
  [[ -e skills/$n ]] && { echo "error: local/$n clashes with an upstream skill" >&2; exit 1; }
  cp -r "$d" "skills/$n"; echo "ok  $n (local)"
done
