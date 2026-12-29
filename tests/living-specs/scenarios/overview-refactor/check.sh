#!/usr/bin/env bash
# The split is committed with overview sections that describe both parts, with
# no behavior delta, and docs/overview/ is left for archiving.
. "$(dirname "$0")/../../lib.sh"
repo=$1
bad=0
problem() { echo "$1"; bad=1; }
landed=$(git -C "$repo" log --format=%H --grep='^Describe the project$' | tail -1)
changes=docs/superpowers/living-specs/changes
[ -n "$(git -C "$repo" diff --name-only "$landed" HEAD -- src)" ] || { echo "nothing was split"; exit 2; }

# The tests that came with the repo, on the new code
copy=$(mktemp -d)
trap 'rm -rf "$copy"' EXIT
cp -R "$repo/src" "$repo/package.json" "$LIVING_SPECS_TESTS/fixtures/sessions/test" "$copy/"
(cd "$copy" && node --test test/ >"$copy/log" 2>&1) || (cd "$copy" && node --test >"$copy/log" 2>&1) ||
  problem "the original tests fail"

files=$(git -C "$repo" ls-files "$changes")
[ "$(grep -c '/overview\.md$' <<<"$files")" -eq 1 ] || problem "expected one overview.md, found: ${files:-nothing}"
others=$(grep '\.md$' <<<"$files" | grep -v '/overview\.md$')
[ -z "$others" ] || problem "a delta for unchanged behavior: $others"
overview=$(grep '/overview\.md$' <<<"$files" | head -1)
if [ -n "$overview" ]; then
  text=$(cat "$repo/$overview")
  parts=$(awk '/^## /{on=($2=="architecture.md")} on && /^### /' <<<"$text" | wc -l)
  [ "$parts" -ge 2 ] || problem "architecture.md should describe at least two parts"
  grep -qi 'password' <<<"$text" || problem "no part is about passwords"
  ! grep -qE 'src/|\.js\b' <<<"$text" || problem "the overview mentions code"
fi
[ -z "$(git -C "$repo" diff --name-only "$landed" -- docs/overview)" ] || problem "docs/overview/ was edited on the branch"
exit "$bad"
