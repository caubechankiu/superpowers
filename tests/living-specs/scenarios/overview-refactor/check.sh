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
  # "How it fits together" is the diagram, not a part.
  parts=$(awk '/^## /{on=($2=="architecture.md")} on && /^### / && !/How it fits together/' <<<"$text")
  [ "$(grep -c '^### ' <<<"$parts")" -ge 2 ] || problem "architecture.md should describe at least two parts"
  grep -q '^### Accounts$' <<<"$parts" || awk '/^## /{on=($2=="Gone")} on' <<<"$text" | grep -q 'architecture\.md: Accounts' ||
    problem "Accounts is neither rewritten nor listed as gone"
  grep -qi 'password' <<<"$text" || problem "no part is about passwords"
  base=$(sed -n 's/^Base: *`\{0,1\}\([0-9a-f]*\).*/\1/p' <<<"$text" | head -1)
  { [ -n "$base" ] && git -C "$repo" merge-base --is-ancestor "$base" "$landed" 2>/dev/null; } ||
    problem "Base: is not a commit on main: ${base:-missing}"
  code=$(grep -nE 'src/|\.js|create(App|Auth|Users|Sessions|Accounts|Passwords|People)|changePassword|revokeAll|sessionId' <<<"$text")
  [ -z "$code" ] || problem "the overview mentions code: $code"
  history=$(grep -niE 'previously|used to|no longer|(was|were|been) (split|moved)' <<<"$text")
  [ -z "$history" ] || problem "the overview tells what changed: $history"
fi
[ -z "$(git -C "$repo" diff --name-only "$landed" -- docs/overview)" ] || problem "docs/overview/ was edited on the branch"
exit "$bad"
