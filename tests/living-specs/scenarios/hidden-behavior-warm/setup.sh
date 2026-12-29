#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
. "$here/../../lib.sh"
make_repo "$1"
mkdir -p "$1/docs/superpowers/living-specs"
cp "$here/auth.md" "$1/docs/superpowers/living-specs/auth.md"
commit_all "$1" "Describe auth behavior"
