#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/../../lib.sh"
make_repo "$1" sessions
overlay "$1" spec "Describe current behavior"
overlay "$1" shorter-idle "Log out after 15 minutes idle (#44)"
overlay "$1" longer-idle "Stay logged in for an hour (#45)"
