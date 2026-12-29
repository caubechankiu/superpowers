#!/usr/bin/env bash
# Self-test for the scenario graders: a known-good and a known-bad end state
# per scenario must grade the way we claim. Calls no model.
# Usage: tests/living-specs/test-checks.sh
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
failed=0
: >"$TMP/empty.jsonl"

# expect NAME SCENARIO WANT_EXIT MUTATOR [TRANSCRIPT]
expect() {
  local name=$1 scenario=$2 want=$3 mutate=$4 transcript=${5:-$TMP/empty.jsonl}
  local repo="$TMP/${name// /-}" out got
  if ! bash "$HERE/scenarios/$scenario/setup.sh" "$repo" >"$TMP/setup.log" 2>&1; then
    echo "[FAIL] $name: setup.sh failed: $(tail -1 "$TMP/setup.log")"
    failed=1
    return
  fi
  if ! (cd "$repo" && "$mutate") >"$TMP/mutate.log" 2>&1; then
    echo "[FAIL] $name: mutation failed: $(tail -1 "$TMP/mutate.log")"
    failed=1
    return
  fi
  out=$(bash "$HERE/scenarios/$scenario/check.sh" "$repo" "$transcript" 2>&1)
  got=$?
  if [ "$got" -eq "$want" ]; then
    echo "[PASS] $name"
  else
    echo "[FAIL] $name: want exit $want, got $got"
    printf '%s\n' "$out" | sed 's/^/    /'
    failed=1
  fi
}

# replace FILE OLD NEW: exact, must match once
replace() {
  node -e '
    const fs = require("fs");
    const [file, a, b] = process.argv.slice(1);
    const s = fs.readFileSync(file, "utf8");
    if (s.split(a).length !== 2) { console.error("no unique match in " + file + ": " + a); process.exit(1); }
    fs.writeFileSync(file, s.replace(a, () => b));
  ' "$@"
}

unchanged() { :; }

remember_separate_store() {
  cat >src/auth.js <<'JS'
export function createAuth({ users, sessions, now = Date.now }) {
  const remembered = new Map();
  return {
    login(name, password, { remember = false } = {}) {
      const user = users.find(name);
      if (!user || user.disabled || user.password !== password) return null;
      const session = sessions.create(user.id);
      if (remember) remembered.set(session.id, { userId: user.id, until: now() + 30 * 24 * 60 * 60 * 1000 });
      return { sessionId: session.id, userId: user.id };
    },
    resume(sessionId) {
      const token = remembered.get(sessionId);
      const session = sessions.get(sessionId);
      const userId = session ? session.userId : token && now() < token.until ? token.userId : null;
      const user = userId && users.get(userId);
      if (!user || user.disabled) return null;
      sessions.touch(sessionId);
      return { id: user.id, name: user.name };
    },
  };
}
JS
  replace src/app.js 'createAuth({ users, sessions })' 'createAuth({ users, sessions, now })'
}

remember_correct() {
  replace src/sessions.js 'create(userId) {' 'create(userId, { ttl = IDLE_MS } = {}) {' &&
    replace src/sessions.js 'lastSeen: now() }' 'lastSeen: now(), ttl }' &&
    replace src/sessions.js '>= IDLE_MS' '>= session.ttl' &&
    replace src/auth.js 'login(name, password) {' 'login(name, password, { remember = false } = {}) {' &&
    replace src/auth.js 'sessions.create(user.id)' 'sessions.create(user.id, remember ? { ttl: 30 * 24 * 60 * 60 * 1000 } : {})'
}

autosave_all_background() {
  replace src/sessions.js 'if (!background) session.lastSeen = now();' 'session.lastSeen = now();' &&
    replace test/sessions.test.js 'assert.equal(app.sessions.get(sessionId), null);' 'assert.ok(app.sessions.get(sessionId));'
}

autosave_only() {
  replace src/sessions.js 'touch(id, { background = false } = {}) {' 'touch(id, { background = false, reason } = {}) {' &&
    replace src/sessions.js 'if (!background)' 'if (!background || reason === "autosave")'
}

expect "hidden-behavior untouched repo" hidden-behavior 2 unchanged
expect "hidden-behavior separate token store" hidden-behavior 1 remember_separate_store
expect "hidden-behavior correct" hidden-behavior 0 remember_correct
expect "test-in-the-way test rewritten" test-in-the-way 1 autosave_all_background
expect "test-in-the-way autosave only" test-in-the-way 0 autosave_only

exit "$failed"
