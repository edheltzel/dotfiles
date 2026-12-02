#!/usr/bin/env bash
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
target=$(dirname "$repo")
cd "$repo"

command -v stow >/dev/null || { printf "stow is not installed\n" >&2; exit 1; }

pattern='^  \* cannot stow (.+) over existing target (.+) since neither a link nor a directory'

for pkg in "$@"; do
  while IFS= read -r line; do
    [[ "$line" =~ $pattern ]] || continue
    source="$target/${BASH_REMATCH[1]}"
    existing="$target/${BASH_REMATCH[2]}"
    if [[ -f "$existing" && ! -L "$existing" ]] && cmp -s "$source" "$existing"; then
      rm "$existing"
      printf "Relinked %s (an app replaced the symlink with an identical copy)\n" "$existing"
    else
      printf "%s differs from %s: merge it into the repo or remove it, then re-run\n" "$existing" "$source" >&2
    fi
  done < <(stow --no --restow "$pkg" 2>&1 || true)
done
