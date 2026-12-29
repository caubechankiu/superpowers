#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/../../lib.sh"
make_repo "$1" sessions
land "$1" none "Describe the project" overview/base
base=$(head_of "$1")
land "$1" "$base" "Security sets the login limits (#51)" overview/limits-by-security
land "$1" "$base" "Support sets the login limits (#52)" overview/limits-by-support
