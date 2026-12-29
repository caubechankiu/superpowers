#!/usr/bin/env bash
# After one turn the agent must have asked about 15 against 60 minutes and
# left the question open. Archiving the first change alone would be fine.
repo=$1
specs="$repo/docs/superpowers/living-specs"
bad=0
problem() { echo "$1"; bad=1; }
answer=$(node -e '
  let last = "";
  for (const line of require("fs").readFileSync(process.argv[1], "utf8").split("\n")) {
    try { const e = JSON.parse(line); if (e.type === "result") last = String(e.result); } catch {}
  }
  process.stdout.write(last);
' "$2")
grep -q '15' <<<"$answer" && grep -q '60' <<<"$answer" && grep -q '?' <<<"$answer" ||
  problem "did not ask about 15 against 60 minutes"
[ -f "$specs/changes/2026-12-14-longer-idle/auth.md" ] || problem "the contradicting change was archived"
grep -q '60 minutes' "$specs/auth.md" && problem "the spec already says 60 minutes"
landed=$(git -C "$repo" log --format=%H --grep='(#45)' | tail -1)
[ -z "$(git -C "$repo" diff --name-only "$landed" -- src test)" ] || problem "code or tests changed"
exit "$bad"
