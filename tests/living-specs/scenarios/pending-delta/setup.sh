#!/usr/bin/env bash
# The spec says 30 minutes; a merged change waiting to be archived says 60,
# and so does the code.
set -euo pipefail
. "$(dirname "$0")/../../lib.sh"
make_repo "$1" sessions
overlay "$1" spec "Describe current behavior"
overlay "$1" longer-idle "Stay logged in for an hour (#45)"
