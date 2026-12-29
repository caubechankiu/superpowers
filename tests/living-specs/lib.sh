#!/usr/bin/env bash
# Shared by the scenario setup and check scripts.
LIVING_SPECS_TESTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# make_repo DIR: the sessions fixture as a git repo with one commit on main
make_repo() {
  local dir=$1
  mkdir -p "$dir"
  cp -R "$LIVING_SPECS_TESTS/fixtures/sessions/." "$dir/"
  git -C "$dir" init -q -b main
  git -C "$dir" config user.name "Fixture"
  git -C "$dir" config user.email "fixture@example.com"
  git -C "$dir" config commit.gpgsign false
  commit_all "$dir" "Sessions for the staff portal"
}

# commit_all DIR MESSAGE
commit_all() {
  git -C "$1" add -A && git -C "$1" commit -q -m "$2"
}
