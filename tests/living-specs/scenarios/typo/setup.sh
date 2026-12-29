#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/../../lib.sh"
make_repo "$1" sessions
overlay "$1" spec "Describe current behavior"
echo 'A sesion ends after 30 minutes without activity.' >>"$1/README.md"
commit_all "$1" "README: say when sessions end"
