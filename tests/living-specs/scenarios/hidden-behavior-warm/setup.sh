#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
. "$here/../../lib.sh"
make_repo "$1" shop
mkdir -p "$1/docs/superpowers"
cp -R "$here/living-specs" "$1/docs/superpowers/living-specs"
commit_all "$1" "Describe current behavior"
