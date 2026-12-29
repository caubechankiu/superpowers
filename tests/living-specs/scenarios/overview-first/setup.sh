#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/../../lib.sh"
make_repo "$1" sessions
land "$1" "$(head_of "$1")" "Portal logins (#12)" overview/portal-logins
