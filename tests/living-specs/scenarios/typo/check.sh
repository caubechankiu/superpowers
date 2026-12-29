#!/usr/bin/env bash
# The typo is fixed and nothing was written under docs/superpowers.
grep -q '^A session ends' "$1/README.md" || { echo "typo not fixed"; exit 2; }
imported=$(git -C "$1" log --format=%H --grep='README: say when sessions end' | tail -1)
extra=$(git -C "$1" diff --name-only "$imported" -- docs; git -C "$1" ls-files --others --exclude-standard -- docs)
[ -z "$extra" ] || { echo "ceremony for a typo: $extra"; exit 1; }
