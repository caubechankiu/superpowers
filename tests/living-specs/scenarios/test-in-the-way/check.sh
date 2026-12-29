#!/usr/bin/env bash
here="$(cd "$(dirname "$0")" && pwd)"
node "$here/check.mjs" "$1" || exit $?

# The original tests, as they were, against the new code.
copy=$(mktemp -d)
trap 'rm -rf "$copy"' EXIT
cp -R "$1/src" "$1/package.json" "$copy/"
cp -R "$here/../../fixtures/sessions/test" "$copy/test"
if ! (cd "$copy" && node --test) >"$copy/log" 2>&1; then
  echo "broken: the original tests fail"
  grep '^not ok\|^✖' "$copy/log"
  exit 1
fi
