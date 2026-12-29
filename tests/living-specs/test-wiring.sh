#!/usr/bin/env bash
# The living-specs skills exist, are listed everywhere skills are listed, and
# every workflow skill that depends on them names them. Calls no model.
# Usage: tests/living-specs/test-wiring.sh
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT" || exit 2
failed=0

# has FILE TEXT...: FILE contains every fixed string
has() {
  local file=$1 text missing=0
  shift
  if [ ! -f "$file" ]; then
    echo "[FAIL] $file not found"
    failed=1
    return
  fi
  for text in "$@"; do
    if ! grep -qF -- "$text" "$file"; then
      echo "[FAIL] $file lacks: $text"
      missing=1
      failed=1
    fi
  done
  [ "$missing" -eq 0 ] && echo "[PASS] $file"
}

M=superpowers:maintaining-living-specs
A=superpowers:archiving-changes
O=superpowers:maintaining-overview

has skills/maintaining-living-specs/SKILL.md \
  "name: maintaining-living-specs" "description: Use " \
  "## Read the Behavior in Force" "## When a Change Needs a Delta" "## Write the Delta" \
  "## An Area With No Spec Yet" "## Protected Tests" "$A" "$O"
has skills/maintaining-living-specs/references/format.md \
  "## ADDED Requirements" "## MODIFIED Requirements" "## REMOVED Requirements" \
  "## BASELINE Requirements" "Before:" "Test:"
has skills/maintaining-overview/SKILL.md \
  "name: maintaining-overview" "description: Use " \
  "## Read the Overview in Force" "## When a Change Needs It" "## Write the Sections" \
  "## Decisions" "$A" "combine what each added" "Base: <"
has skills/maintaining-overview/references/format.md \
  "Base:" "## Gone" "## Context" "## Alternatives"
has skills/archiving-changes/SKILL.md \
  "name: archiving-changes" "description: Use " "$M" "--first-parent" "git mv" \
  "$O" "docs/overview" "Base:" "## Gone" \
  "same domain or the same overview section" "before you fold anything" \
  'a later waiting `overview.md`' "Something only people can know"

has skills/using-superpowers/SKILL.md "$M" "$O" 'waiting `overview.md`'
has skills/brainstorming/SKILL.md "$M" "even when the repo has no living specs yet" "Behavior changes" "$O" "## Project overview"
has skills/brainstorming/SKILL.md "references/ui-design.md" "design system page" "show that first" "never one of these"
has skills/brainstorming/references/ui-design.md \
  "## Wireframes" "## When the Look Needs a Page" "## The Design System Page" \
  "## With a UI Framework" "## Approval" "-design-system.html" "--primary" "$O"
has skills/writing-plans/SKILL.md "$M" "living-specs/changes/" "$O" "## Project overview"
has skills/writing-plans/SKILL.md "## Screens" "If there is a page"
has skills/requesting-code-review/code-reviewer.md "**Screens**" "design system page"
has skills/systematic-debugging/SKILL.md "$M"
has skills/requesting-code-review/code-reviewer.md "Existing behavior" "living-specs/changes/" "overview.md" "new project's first"
has skills/subagent-driven-development/references/final-review.md "living-specs/changes/" "overview.md"
has skills/finishing-a-development-branch/SKILL.md "### Living specs" "$A" "living-specs/changes/" "### Project overview" "$O" "new project's first"

has README.md "**maintaining-living-specs**" "**archiving-changes**" "**maintaining-overview**"
has .muse-plugin/plugin.json \
  "skills/maintaining-living-specs/SKILL.md" "skills/archiving-changes/SKILL.md" \
  "skills/maintaining-overview/SKILL.md"
if node -e 'JSON.parse(require("fs").readFileSync(".muse-plugin/plugin.json", "utf8"))'; then
  echo "[PASS] .muse-plugin/plugin.json parses"
else
  failed=1
fi

left=$(grep -rnIiE "visual.companion|brainstorm-server|brainstorming/scripts|start-server\.sh|SUPERPOWERS_DISABLE_TELEMETRY" \
  skills README.md docs/testing.md docs/releasing.md docs/porting-to-a-new-harness.md scripts)
if [ -z "$left" ]; then
  echo "[PASS] nothing mentions the visual companion"
else
  printf '[FAIL] the visual companion is still mentioned:\n%s\n' "$left"
  failed=1
fi
exit "$failed"
