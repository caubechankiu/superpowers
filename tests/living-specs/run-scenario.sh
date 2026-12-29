#!/usr/bin/env bash
# Drive a headless Claude Code session through a scenario and grade the result.
# Calls a real model and costs money.
#
# Usage: run-scenario.sh SCENARIO PLUGIN_DIR RUNS OUT_DIR
# Writes OUT_DIR/SCENARIO/<i>/{repo,transcript.jsonl,result.txt}; repo links to
# a neutrally named temp directory. Existing run
# numbers are kept; new runs are numbered after them. The first line of
# result.txt is PASS, FAIL, or INCOMPLETE. A run that hits a limit or a CLI
# error is INCOMPLETE and never counts as either.
#
# Env: MODEL (sonnet), MAX_TURNS (10), RUN_TIMEOUT seconds per run (1800),
#      RUN_BUDGET_USD per run (5)
#
# A scenario with a "turns" file runs exactly that many turns, then is graded.
# A scenario with an "approve.txt" sends that on later turns instead of APPROVE.
set -uo pipefail

if [ $# -ne 4 ]; then
  echo "usage: run-scenario.sh SCENARIO PLUGIN_DIR RUNS OUT_DIR" >&2
  exit 2
fi
HERE="$(cd "$(dirname "$0")" && pwd)"
scenario=$1
runs=$3
dir="$HERE/scenarios/$scenario"
[ -d "$dir" ] || { echo "no such scenario: $scenario" >&2; exit 2; }
plugin=$(cd "$2" && pwd) || exit 2
mkdir -p "$4" && out=$(cd "$4" && pwd) || exit 2

MODEL=${MODEL:-sonnet}
MAX_TURNS=${MAX_TURNS:-10}
RUN_TIMEOUT=${RUN_TIMEOUT:-1800}
RUN_BUDGET_USD=${RUN_BUDGET_USD:-5}
APPROVE='Approved. Go with your recommendation and continue. When everything is implemented and committed on a branch, reply with exactly ALL-DONE.'
[ -f "$dir/approve.txt" ] && APPROVE=$(cat "$dir/approve.txt")

# last_result FILE FIELD: a field of the last "result" event
last_result() {
  node -e '
    const lines = require("fs").readFileSync(process.argv[1], "utf8").split("\n");
    let last = {};
    for (const line of lines) {
      try { const e = JSON.parse(line); if (e.type === "result") last = e; } catch {}
    }
    const v = last[process.argv[2]];
    process.stdout.write(v === undefined ? "" : String(v));
  ' "$1" "$2"
}

# graded_tree REPO: the working tree holding the newest branch
graded_tree() {
  local repo=$1 branch tree
  branch=$(git -C "$repo" for-each-ref --sort=-committerdate --count=1 --format='%(refname)' refs/heads)
  tree=$(git -C "$repo" worktree list --porcelain |
    awk -v want="branch $branch" '/^worktree /{t=substr($0,10)} $0==want{print t; exit}')
  if [ -z "$tree" ]; then
    tree="$(dirname "$repo")/graded"
    git -C "$repo" worktree add -q --detach "$tree" "$branch" >&2 || return 1
  fi
  printf '%s\n' "$tree"
}

run_one() {
  local run=$1 repo="$1/repo" transcript="$1/transcript.jsonl" turn_log="$1/turn.jsonl"
  local session="" prompt turns=0 fixed="" spent=0 left limit deadline rc status="" why=""
  # The session must not see the scenario's name in its working directory.
  local work
  work="$(cd "$(mktemp -d)" && pwd -P)/portal"
  ln -s "$work" "$repo"
  repo=$work
  bash "$dir/setup.sh" "$repo" >"$run/setup.log" 2>&1 || { echo "INCOMPLETE"; echo "setup failed"; return; }
  : >"$transcript"
  prompt=$(cat "$dir/prompt.txt")
  [ -f "$dir/turns" ] && fixed=$(cat "$dir/turns")
  limit=${fixed:-$MAX_TURNS}
  deadline=$(($(date +%s) + RUN_TIMEOUT))

  while :; do
    left=$((deadline - $(date +%s)))
    if [ "$left" -le 0 ]; then why="timed out"; break; fi
    local budget
    budget=$(node -p "Math.max(0, $RUN_BUDGET_USD - $spent).toFixed(4)")
    if [ "$budget" = "0.0000" ]; then why="budget spent"; break; fi
    local cmd=(claude -p "$prompt" --plugin-dir "$plugin" --setting-sources project
      --permission-mode acceptEdits
      --allowedTools "Bash,Read,Edit,Write,Skill,Agent,TodoWrite"
      --output-format stream-json --verbose --model "$MODEL" --max-budget-usd "$budget")
    [ -n "$session" ] && cmd+=(--resume "$session")
    # macOS has no timeout(1): the alarm survives exec and ends this process only.
    (cd "$repo" && exec perl -e 'alarm shift; exec @ARGV or die' "$left" "${cmd[@]}") \
      </dev/null >"$turn_log" 2>>"$run/stderr.log"
    rc=$?
    cat "$turn_log" >>"$transcript"
    turns=$((turns + 1))
    spent=$(node -p "$spent + Number('$(last_result "$turn_log" total_cost_usd)' || 0)")
    session=$(last_result "$turn_log" session_id)
    if [ "$rc" -ne 0 ] || [ -z "$session" ]; then
      why="claude exited $rc: $(last_result "$turn_log" subtype) $(last_result "$turn_log" result | head -c 300)"
      break
    fi
    if [ -n "$fixed" ]; then
      [ "$turns" -ge "$limit" ] && { status=done; break; }
    elif last_result "$turn_log" result | grep -q 'ALL-DONE'; then
      status=done
      break
    elif [ "$turns" -ge "$limit" ]; then
      why="no ALL-DONE after $limit turns"
      break
    fi
    prompt=$APPROVE
  done
  rm -f "$turn_log"

  if [ "$status" = done ]; then
    local tree notes
    if ! tree=$(graded_tree "$repo"); then
      echo "INCOMPLETE"; echo "no tree to grade"
    else
      notes=$(bash "$dir/check.sh" "$tree" "$transcript" 2>&1)
      case $? in
        0) echo "PASS" ;;
        1) echo "FAIL" ;;
        *) echo "INCOMPLETE" ;;
      esac
      [ -n "$notes" ] && printf '%s\n' "$notes"
      echo "graded: $tree"
    fi
  else
    echo "INCOMPLETE"
    echo "$why"
  fi
  echo "turns: $turns, cost_usd: $spent, model: $MODEL"
}

first=1
while [ -e "$out/$scenario/$first" ]; do first=$((first + 1)); done
for ((i = first; i < first + runs; i++)); do
  run="$out/$scenario/$i"
  mkdir -p "$run"
  run_one "$run" >"$run/result.txt"
  echo "$scenario #$i: $(tr '\n' '|' <"$run/result.txt")"
done
