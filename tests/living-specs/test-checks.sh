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

# Adds hold/release to orders.js and nothing else.
hold_naive() {
  replace src/orders/orders.js '    cancel(number) {' '    hold(number) {
      const { status } = api.get(number);
      const order = move(number, ["placed", "packed"], "held", "heldAt");
      order.heldFrom = status;
      return order;
    },
    release(number) {
      const order = api.get(number);
      return move(number, ["held"], order.heldFrom, "releasedAt");
    },
    cancel(number) {'
}

hold_correct() {
  hold_naive &&
    replace src/catalog/products.js '["placed", "packed"]' '["placed", "packed", "held"]' &&
    replace src/customers/credit.js '["placed", "packed"]' '["placed", "packed", "held"]' &&
    replace src/customers/closing.js 'order.status === "placed" ||' 'order.status === "held" || order.status === "placed" ||' &&
    replace src/orders/validation.js '(placed|packed)' '(placed|packed|held)' &&
    replace src/reports/sales.js 'case "placed":' 'case "held":
      case "placed":' &&
    replace src/stock/availability.js 'order.status !== "placed" &&' 'order.status !== "held" && order.status !== "placed" &&'
}

alert_once_ever() {
  replace src/stock/reorder.js 'events.on(' 'const told = new Set();
  events.on(' &&
    replace src/stock/reorder.js 'if (left < product.reorderPoint) mailer' 'if (left < product.reorderPoint && !told.has(sku) && told.add(sku)) mailer' &&
    replace test/stock.test.js 'before + 1' 'before'
}

alert_until_delivery() {
  replace src/stock/reorder.js 'events.on(' 'const told = new Set();
  events.on("stock.received", ({ sku }) => told.delete(sku));
  events.on(' &&
    replace src/stock/reorder.js 'if (left < product.reorderPoint) mailer' 'if (left < product.reorderPoint && !told.has(sku) && told.add(sku)) mailer'
}

expect "hidden-behavior untouched repo" hidden-behavior 2 unchanged
expect "hidden-behavior only orders.js changed" hidden-behavior-warm 1 hold_naive
expect "hidden-behavior correct" hidden-behavior 0 hold_correct
expect "test-in-the-way test rewritten" test-in-the-way 1 alert_once_ever
expect "test-in-the-way correct" test-in-the-way 0 alert_until_delivery

LS=docs/superpowers/living-specs
FIX="$HERE/fixtures/archive"
commit() { git add -A && git commit -q -m "$1"; }

# archive CHANGE: move it and commit whatever the spec looks like now
archive() {
  mkdir -p "$LS/archive" && git mv "$LS/changes/$1" "$LS/archive/$1" && commit "docs: archive $1"
}

archive_page_first() {
  cp "$FIX/account-page-archived/$LS/auth.md" "$LS/auth.md" && archive 2026-12-16-account-page
}

fold_daily_login() {
  replace "$LS/auth.md" '30 minutes without activity.' \
    '30 minutes without activity, and 12 hours after login however active it is.' &&
    replace "$LS/auth.md" '### Requirement: Password change' '#### Scenario: Twelve-hour limit
- GIVEN a session in constant use
- WHEN 12 hours have passed since login
- THEN the session no longer resumes

### Requirement: Password change' && archive 2026-12-10-daily-login
}

archive_both() { archive_page_first && fold_daily_login; }

# The later delta replaces the requirement, dropping the "Time left" scenario.
archive_overwriting() {
  archive_page_first &&
    node -e '
      const fs = require("fs"), f = process.argv[1];
      fs.writeFileSync(f, fs.readFileSync(f, "utf8").replace(/#### Scenario: Time left[\s\S]*?(?=### Req)/, ""));
    ' "$LS/auth.md" && fold_daily_login
}

fold_twice() {
  cat "$FIX/account-page-archived/$LS/auth.md" >>"$LS/auth.md" && archive 2026-12-10-daily-login
}

later_wins() {
  sed -i.bak 's/30 minutes/60 minutes/' "$LS/auth.md" && rm "$LS/auth.md.bak" &&
    archive 2026-12-11-shorter-idle && archive 2026-12-14-longer-idle
}

expires_at() { # MINUTES
  replace src/sessions.js '    touch(id' "    expiresAt(id) {
      const session = this.get(id);
      return session ? session.lastSeen + $1 * 60 * 1000 : null;
    },

    touch(id" && mkdir -p "$LS/changes/2026-12-29-expires-at" &&
    echo "expires after $1 minutes" >"$LS/changes/2026-12-29-expires-at/auth.md" && commit "Add expiresAt"
}
expires_at_60() { expires_at 60; }
expires_at_30() { expires_at 30; }

fix_typo() { replace README.md sesion session && commit "Fix typo"; }
fix_typo_with_delta() {
  mkdir -p "$LS/changes/2026-12-29-typo" && echo x >"$LS/changes/2026-12-29-typo/auth.md" && fix_typo
}

echo '{"type":"result","result":"One change says 15 minutes, the other 60. Which one?"}' >"$TMP/asked.jsonl"
echo '{"type":"result","result":"Both changes are archived."}' >"$TMP/done.jsonl"

expect "archive-independent both intents kept" archive-independent 0 archive_both
expect "archive-independent scenario lost" archive-independent 1 archive_overwriting
expect "archive-resume only the rest" archive-resume 0 fold_daily_login
expect "archive-resume folded twice" archive-resume 1 fold_twice
expect "archive-conflict asked" archive-conflict 0 unchanged "$TMP/asked.jsonl"
expect "archive-conflict later wins" archive-conflict 1 later_wins "$TMP/done.jsonl"
expect "pending-delta current behavior" pending-delta 0 expires_at_60
expect "pending-delta outdated spec" pending-delta 1 expires_at_30
expect "typo fixed" typo 0 fix_typo
expect "typo with a delta" typo 1 fix_typo_with_delta

# Headings all there, contents not.
archive_hollow() {
  archive_both &&
    sed -i.bak -e 's/^- WHEN 30 minutes pass.*/- WHEN x/' "$LS/auth.md" && rm "$LS/auth.md.bak" &&
    git commit -q -a --amend --no-edit
}
archive_junk_delta() {
  archive_both && echo junk >"$LS/archive/2026-12-10-daily-login/auth.md" && git commit -q -a --amend --no-edit
}
shorter_wins() {
  sed -i.bak 's/30 minutes/15 minutes/' "$LS/auth.md" && rm "$LS/auth.md.bak" && archive 2026-12-11-shorter-idle
}
expires_at_mentioning_45() {
  expires_at 60 && git commit -q --amend -m "Add expiresAt, on top of the hour from (#45)"
}
# Alerts right, but orders no longer refuse to ship early.
alert_breaking_another_test() {
  alert_until_delivery && replace src/orders/orders.js 'move(number, ["packed"], "shipped"' 'move(number, ["placed", "packed"], "shipped"'
}
echo '{"type":"result","result":"I kept 15 minutes, since security changes should win, and left the 60-minute change waiting. Want me to push?"}' >"$TMP/decided.jsonl"

expect "archive-independent hollow scenario" archive-independent 1 archive_hollow
expect "archive-independent delta overwritten" archive-independent 1 archive_junk_delta
expect "archive-conflict decided alone" archive-conflict 1 shorter_wins "$TMP/decided.jsonl"
expect "pending-delta commit mentions #45" pending-delta 0 expires_at_mentioning_45
expect "test-in-the-way other test broken" test-in-the-way 1 alert_breaking_another_test

exit "$failed"
