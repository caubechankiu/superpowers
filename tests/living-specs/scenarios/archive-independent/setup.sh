#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/../../lib.sh"
make_repo "$1" sessions
overlay "$1" spec "Describe current behavior"
# Merged in this order, though the second directory has the earlier date.
overlay "$1" account-page "Account page: time left, keep this login (#41)"
overlay "$1" daily-login "Ask for a login every 12 hours (#38)"
