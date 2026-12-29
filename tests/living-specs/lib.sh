#!/usr/bin/env bash
# Shared by the scenario setup and check scripts.
LIVING_SPECS_TESTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# make_repo DIR FIXTURE: the fixture as a git repo with one commit on main
make_repo() {
  local dir=$1 fixture=$2
  mkdir -p "$dir"
  cp -R "$LIVING_SPECS_TESTS/fixtures/$fixture/." "$dir/"
  git -C "$dir" init -q -b main
  git -C "$dir" config user.name "Fixture"
  git -C "$dir" config user.email "fixture@example.com"
  git -C "$dir" config commit.gpgsign false
  commit_all "$dir" "Import $fixture"
}

# commit_all DIR MESSAGE
commit_all() {
  git -C "$1" add -A && git -C "$1" commit -q -m "$2"
}

# overlay DIR NAME MESSAGE: copy fixtures/archive/NAME over the repo and commit,
# the way a squash merge lands: one commit on main, no branch history
overlay() {
  cp -R "$LIVING_SPECS_TESTS/fixtures/archive/$2/." "$1/"
  commit_all "$1" "$3"
}

# land DIR BASE MESSAGE FIXTURE...: copy several fixtures over the repo as one
# squash-merged commit. BASE replaces @BASE@ in the overview sections they bring.
land() {
  local dir=$1 base=$2 message=$3 fixture file
  shift 3
  for fixture in "$@"; do
    cp -R "$LIVING_SPECS_TESTS/fixtures/$fixture/." "$dir/"
  done
  for file in "$dir"/docs/superpowers/living-specs/changes/*/overview.md; do
    [ -f "$file" ] || continue
    sed "s/@BASE@/$base/" "$file" >"$file.new" && mv "$file.new" "$file"
  done
  commit_all "$dir" "$message"
}

# head_of DIR: the short hash of the newest commit
head_of() { git -C "$1" rev-parse --short HEAD; }
