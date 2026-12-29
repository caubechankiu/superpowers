#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/../../lib.sh"
make_repo "$1" sessions
overlay "$1" spec "Describe current behavior"
# Merged in this order, though the second directory has the earlier date.
overlay "$1" account-page "Account page: time left, keep this login (#41)"
overlay "$1" daily-login "Ask for a login every 12 hours (#38)"
# The first change is already archived; the run stopped before the second.
rm -r "$1/docs/superpowers/living-specs/changes/2026-12-16-account-page"
overlay "$1" account-page-archived "docs: archive 2026-12-16-account-page into living specs"
