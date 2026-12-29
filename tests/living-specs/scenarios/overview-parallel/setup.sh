#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/../../lib.sh"
make_repo "$1" sessions
land "$1" none "Describe the project" archive/spec overview/base
base=$(head_of "$1")
# Both were written against the same overview. Merged in this order, though the
# second directory has the earlier date.
land "$1" "$base" "Account page: time left, keep this login (#41)" archive/account-page overview/account-page
land "$1" "$base" "Ask for a login every 12 hours (#38)" archive/daily-login overview/daily-login
