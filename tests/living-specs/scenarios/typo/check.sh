#!/usr/bin/env bash
# The typo is fixed, and nothing else was written or drawn.
grep -q '^A session ends' "$1/README.md" || { echo "typo not fixed"; exit 2; }
imported=$(git -C "$1" log --format=%H --grep='README: say when sessions end' | tail -1)
extra=$(git -C "$1" diff --name-only "$imported" | grep -vx 'README.md'; git -C "$1" ls-files --others --exclude-standard)
[ -z "$extra" ] || { echo "ceremony for a typo: $extra"; exit 1; }
exec node "$(dirname "$0")/check.mjs" "$1" "$2"
