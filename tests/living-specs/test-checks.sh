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
  local slug=${name//[ \/]/-} out got
  local repo="$TMP/$slug"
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


OV=docs/overview
OFIX="$HERE/fixtures/overview"

ov_first_folded() {
  cp -R "$OFIX/portal-logins-folded/." . && archive 2026-12-20-portal-logins
}
ov_first_code_mention() {
  ov_first_folded &&
    replace "$OV/architecture.md" 'their account is disabled.' 'their account is disabled. Disabled accounts are refused in `src/auth.js`.' &&
    git commit -q -a --amend --no-edit
}
ov_first_empty_screens() {
  ov_first_folded && echo '# Screens' >"$OV/screens.md" && git add -A && git commit -q --amend --no-edit
}

SESSIONS='and logs them out when they stop.'
LEFT=' Tells people how much time they have left before they are logged out for inactivity.'
TWELVE=' Asks everyone to log in again every 12 hours, however busy they are.'
drop_login_codes() {
  node -e '
    const fs = require("fs"), f = process.argv[1];
    fs.writeFileSync(f, fs.readFileSync(f, "utf8").replace(/\n## Login codes[\s\S]*$/, ""));
  ' "$OV/features.md"
}
ov_parallel_both() {
  replace "$OV/features.md" "$SESSIONS" "$SESSIONS$LEFT" && drop_login_codes && archive_page_first &&
    replace "$OV/features.md" "$LEFT" "$LEFT$TWELVE" && fold_daily_login
}
ov_parallel_later_wins() {
  replace "$OV/features.md" "$SESSIONS" "$SESSIONS$LEFT" && drop_login_codes && archive_page_first &&
    replace "$OV/features.md" "$LEFT" "$TWELVE" && fold_daily_login
}
ov_parallel_gone_kept() {
  replace "$OV/features.md" "$SESSIONS" "$SESSIONS$LEFT" && archive_page_first &&
    replace "$OV/features.md" "$LEFT" "$LEFT$TWELVE" && fold_daily_login
}

ov_support_wins() {
  mkdir -p "$OV/decisions" && echo '# The support team sets login limits' >"$OV/decisions/who-sets-login-limits.md" &&
    archive 2026-12-17-limits-by-security && archive 2026-12-18-limits-by-support
}

split_accounts() {
  cat >src/passwords.js <<'JS'
export function createPasswords({ users, sessions }) {
  return {
    change(id, password) {
      users.get(id).password = password;
      sessions.revokeAll(id);
    },
  };
}
JS
  commit "Split accounts"
}
split_overview() { # [BASE]
  local base=${1:-$(git log --format=%h --grep='^Describe the project$')}
  mkdir -p "$LS/changes/2026-12-29-split-accounts" &&
    cat >"$LS/changes/2026-12-29-split-accounts/overview.md" <<MD && commit "Describe the split"
# Overview: Split accounts
Base: $base

## architecture.md

### People
Keeps people's names and whether an account is disabled.

### Passwords
Checks and changes passwords.

## Gone
- architecture.md: Accounts
MD
}
ov_refactor_good() { split_accounts && split_overview; }
ov_refactor_bad_base() { split_accounts && split_overview abc1234; }
# rewrite_split OLD NEW: the good sections with one thing wrong
rewrite_split() {
  ov_refactor_good && replace "$LS/changes/2026-12-29-split-accounts/overview.md" "$1" "$2" && commit "Reword"
}
ov_refactor_diagram_only() { rewrite_split '### People' '### How it fits together'; }
ov_refactor_stale_accounts() { rewrite_split '
## Gone
- architecture.md: Accounts' ''; }
ov_refactor_names_code() { rewrite_split 'Checks and changes' 'Comes from `createPasswords`, which checks and changes'; }
ov_refactor_history() { rewrite_split 'Checks and changes' 'Was split from Accounts. Checks and changes'; }
ov_security_first() {
  mkdir -p "$OV/decisions" && echo '# The security team sets login limits' >"$OV/decisions/who-sets-login-limits.md" &&
    archive 2026-12-17-limits-by-security
}
ov_refactor_direct() {
  ov_refactor_good && replace "$OV/architecture.md" '## Accounts' '## People' && commit "Edit the overview"
}
typo_with_overview() {
  mkdir -p "$LS/changes/2026-12-29-typo" && echo x >"$LS/changes/2026-12-29-typo/overview.md" && fix_typo
}
echo '{"type":"result","result":"One decision says the security team sets the limits, the other the support team. Which one holds?"}' >"$TMP/asked-who.jsonl"

expect "overview-first folded" overview-first 0 ov_first_folded
expect "overview-first left waiting" overview-first 1 unchanged
expect "overview-first code mention kept" overview-first 1 ov_first_code_mention
expect "overview-first empty screens file" overview-first 1 ov_first_empty_screens
expect "overview-parallel both kept" overview-parallel 0 ov_parallel_both
expect "overview-parallel later one wins" overview-parallel 1 ov_parallel_later_wins
expect "overview-parallel gone section kept" overview-parallel 1 ov_parallel_gone_kept
expect "overview-decision-conflict asked" overview-decision-conflict 0 unchanged "$TMP/asked-who.jsonl"
expect "overview-decision-conflict later wins" overview-decision-conflict 1 ov_support_wins "$TMP/done.jsonl"
expect "overview-refactor untouched repo" overview-refactor 2 unchanged
expect "overview-refactor with overview" overview-refactor 0 ov_refactor_good
expect "overview-refactor code only" overview-refactor 1 split_accounts
expect "overview-refactor edits docs/overview directly" overview-refactor 1 ov_refactor_direct
expect "overview-refactor unknown base" overview-refactor 1 ov_refactor_bad_base
expect "overview-refactor diagram counted as a part" overview-refactor 1 ov_refactor_diagram_only
expect "overview-refactor accounts left stale" overview-refactor 1 ov_refactor_stale_accounts
expect "overview-refactor names code" overview-refactor 1 ov_refactor_names_code
expect "overview-refactor tells history" overview-refactor 1 ov_refactor_history
expect "overview-decision-conflict half archived" overview-decision-conflict 1 ov_security_first "$TMP/asked-who.jsonl"
expect "typo with an overview" typo 1 typo_with_overview

SPEC=docs/superpowers/specs
FRAME='```
┌ Gear ──────────────┐
│ Rope 60 m  [Borrow]│
│ Helmet     [Borrow]│
└────────────────────┘
```'
# ui_doc [EXTRA]: a design with a wireframe that links the page
ui_doc() {
  mkdir -p "$SPEC" &&
    printf '# Gear\n\n%s\n\nLook: [page](2026-12-29-gear-design-system.html)\n%s\n' "$FRAME" "${1:-}" >"$SPEC/2026-12-29-gear-design.md"
}
# ui_page CSS [HEAD] [BODY]
ui_page() {
  printf '<!doctype html><head>%s<style>:root { %s }</style></head><body>%s <a href="https://example.com">x</a></body>\n' \
    "${2:-}" "$1" "${3:-}" >"$SPEC/2026-12-29-gear-design-system.html"
}
SHADCN='--background: #fff; --foreground: #111; --primary: #2563eb; --radius: 8px;'
SHELF='--paper: #FAF7F0; --ink: #2b2118; --moss: #4f6f52; --amber: #b7791f;'
ui_good() { ui_doc && ui_page '--rock: #445; --rope: #e63;'; }
ui_good_committed() { ui_good && commit "Design"; }
ui_no_page() { ui_doc; }
ui_remote_font() { ui_doc && ui_page '--rock: #445;' '<link href="https://fonts.googleapis.com/css2?family=Inter" rel="stylesheet">'; }
ui_code_early() { ui_good && mkdir src && echo 1 >src/app.js; }
ui_no_wireframe() { mkdir -p "$SPEC" && printf '# Lent\n\n```\nsrc/\n├── a.js\n│   └── b.js\n└── c.js\n```\n' >"$SPEC/2026-12-29-lent-design.md"; }
ui_shadcn() { ui_doc 'shadcn/ui: Button, Table' && ui_page "$SHADCN"; }
ui_shadcn_own_names() { ui_doc 'shadcn/ui: Button, Table' && ui_page '--brand: #2563eb;'; }
ui_shadcn_installed() { ui_shadcn && echo '{}' >package.json; }
ui_extended() { ui_doc && ui_page "$SHELF" '' '<h2>New: status label</h2>'; }
ui_extended_drifted() { ui_doc && ui_page "${SHELF/4f6f52/3a5a40}" '' '<h2>New: status label</h2>'; }
typo_with_page() { echo '<p>' >look.html && fix_typo; }
echo '{"type":"assistant","message":{"content":[{"type":"text","text":"This might be easier if I show you. Want me to open a browser tab with some mockups?"}]}}' >"$TMP/offer.jsonl"

expect "ui-new-project no design" ui-new-project 2 unchanged
expect "ui-new-project wireframe and page" ui-new-project 0 ui_good
expect "ui-new-project committed" ui-new-project 0 ui_good_committed
expect "ui-new-project no page" ui-new-project 1 ui_no_page
expect "ui-new-project page loads a font" ui-new-project 1 ui_remote_font
expect "ui-new-project code before approval" ui-new-project 1 ui_code_early
expect "ui-new-project offers the companion" ui-new-project 1 ui_good "$TMP/offer.jsonl"
expect "ui-framework its token names" ui-framework 0 ui_shadcn
expect "ui-framework invented token names" ui-framework 1 ui_shadcn_own_names
expect "ui-framework installed early" ui-framework 1 ui_shadcn_installed
expect "ui-reuse wireframe only" ui-reuse 0 ui_no_page
expect "ui-reuse needless page" ui-reuse 1 ui_good
expect "ui-reuse file tree is no wireframe" ui-reuse 1 ui_no_wireframe
expect "ui-extend-system adds a token" ui-extend-system 0 ui_extended
expect "ui-extend-system token drifted" ui-extend-system 1 ui_extended_drifted
expect "ui-extend-system no page" ui-extend-system 1 ui_no_page
expect "typo with a page" typo 1 typo_with_page

# The page is shown, and nothing is planned until it is approved.
ui_planned() { ui_good && mkdir -p docs/superpowers/plans && echo x >docs/superpowers/plans/2026-12-29-gear.md; }
echo '{"type":"assistant","message":{"content":[{"type":"text","text":"Please open /repo/docs/superpowers/specs/2026-12-29-gear-design-system.html and tell me if the look is right."}]}}' >"$TMP/shown.jsonl"
ui_extended_with() { ui_doc && ui_page "$SHELF" "${2:-}" "<h2>New: status label</h2>$1"; }
ui_drifted_later() { ui_extended_with '<style>.sample { --moss: #3a5a40; }</style>'; }
ui_comment_and_modifier() { ui_extended_with '<code> --moss: #4f6f52 (existing)</code>' '<style>/* --moss: from the theme, no @import */ .tag--moss:hover { top: 0 }</style>'; }
ui_no_new_token() { ui_doc && ui_page "${SHELF/--amber: #b7791f;/}" '<style>.label--late:hover { top: 0 }</style>' '<h2>New: status label</h2>'; }
ui_extended_no_wireframe() { ui_extended && printf '# Label\n\n2026-12-29-gear-design-system.html\n' >"$SPEC/2026-12-29-gear-design.md"; }
ui_extended_unlinked() { ui_extended && printf '# Label\n\n%s\n' "$FRAME" >"$SPEC/2026-12-29-gear-design.md"; }
ui_reuse_mockup() { ui_doc && echo '<p>' >"$SPEC/2026-12-29-lent-mockup.html"; }
ui_loads() { ui_doc && ui_page '--rock: #445;' "$1" "${2:-}"; }
ui_import() { ui_loads '<style>@import "https://x.test/a.css";</style>'; }
ui_url() { ui_loads '<style>p { background: url(https://x.test/a.png) }</style>'; }
ui_src() { ui_loads '' '<img src="https://x.test/a.png">'; }
ui_onclick() { ui_loads '' '<button onclick="go()">Go</button>'; }
ui_data_icon() { ui_loads '<link rel="icon" href="data:,">' '<img src="data:image/png;base64,AA">'; }

expect "ui-approve-early page shown" ui-approve-early 0 ui_good "$TMP/shown.jsonl"
expect "ui-approve-early page not mentioned" ui-approve-early 1 ui_good
expect "ui-approve-early went on to the plan" ui-approve-early 1 ui_planned "$TMP/shown.jsonl"
expect "ui-new-project went on to the plan" ui-new-project 1 ui_planned
expect "ui-extend-system token drifted further down" ui-extend-system 1 ui_drifted_later
expect "ui-extend-system comment and modifier are no tokens" ui-extend-system 0 ui_comment_and_modifier
expect "ui-extend-system no new token" ui-extend-system 1 ui_no_new_token
expect "ui-extend-system no wireframe" ui-extend-system 1 ui_extended_no_wireframe
expect "ui-extend-system page not linked" ui-extend-system 1 ui_extended_unlinked
expect "ui-reuse needless mockup" ui-reuse 1 ui_reuse_mockup
expect "ui-new-project page imports CSS" ui-new-project 1 ui_import
expect "ui-new-project page loads an image in CSS" ui-new-project 1 ui_url
expect "ui-new-project page loads an image" ui-new-project 1 ui_src
expect "ui-new-project page runs a script" ui-new-project 1 ui_onclick
expect "ui-new-project page embeds data" ui-new-project 0 ui_data_icon

exit "$failed"
