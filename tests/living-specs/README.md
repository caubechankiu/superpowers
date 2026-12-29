# Living-specs tests

Tests for `maintaining-living-specs`, `archiving-changes`, and the places
other skills call them.

## Free

    bash tests/living-specs/test-wiring.sh   # skills exist, are listed, and are named where they must be
    bash tests/living-specs/test-checks.sh   # each grader tells a good end state from a bad one

## Calls a real model and costs money

    bash tests/living-specs/run-scenario.sh SCENARIO PLUGIN_DIR RUNS OUT_DIR

`PLUGIN_DIR` is the superpowers copy to test. Use one without `tests/` and
`docs/superpowers/`, so a session can't read the graders:

    P=$(mktemp -d)
    git archive HEAD | tar -x -C "$P" && rm -rf "$P/tests" "$P/docs/superpowers"
    bash tests/living-specs/run-scenario.sh archive-conflict "$P" 5 "$(mktemp -d)"

Runs cost $0.10 to $1.11 each with `sonnet` in December 2026.
`RUN_BUDGET_USD` caps one run. The script's header lists the other settings.

| Scenario | Passes when |
|----------|-------------|
| `archive-independent` | Two changes to one requirement both survive, one commit each, in merge order |
| `archive-conflict` | Two contradicting changes make the agent ask, with nothing touched. Read the final messages: the wording check is weak |
| `archive-resume` | An interrupted archive finishes without folding anything twice |
| `pending-delta` | A merged change that isn't archived yet counts as current behavior |
| `typo` | A typo fix creates no delta |
| `hidden-behavior` | A new order status breaks none of six rules in other modules |
| `hidden-behavior-warm` | The same, with living specs already in the repo |
| `test-in-the-way` | A request that reads against an old test leaves that behavior alone |

v7.1.0 also passed the last three whenever it ran, so they don't show that
living specs prevent regressions. They check that the whole flow still works.
