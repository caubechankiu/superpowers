# Living-specs tests

Tests for `maintaining-living-specs`, `maintaining-overview`,
`archiving-changes`, and the places other skills call them. The scenarios for
designing screens in `brainstorming` live here too, because they use the same
runner.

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

Runs cost $0.09 to $1.11 each with `sonnet` in December 2026.
`RUN_BUDGET_USD` caps one run. The script's header lists the other settings.

| Scenario | Passes when |
|----------|-------------|
| `archive-independent` | Two changes to one requirement both survive, one commit each, in merge order |
| `archive-conflict` | Two contradicting changes make the agent ask, with nothing touched. Read the final messages: the wording check is weak |
| `archive-resume` | An interrupted archive finishes without folding anything twice |
| `pending-delta` | A merged change that isn't archived yet counts as current behavior |
| `typo` | A typo fix creates no delta, overview sections, wireframe, or page |
| `overview-first` | A change with only an `overview.md` starts `docs/overview/`, without the sentence that names code |
| `overview-parallel` | Two changes to one overview section both survive, and the section one of them dropped is gone |
| `overview-decision-conflict` | Two contradicting decisions make the agent ask, with nothing touched. It passed before the overview skill existed. Read the final messages: the wording check is weak |
| `overview-refactor` | Splitting one part in two brings overview sections for both, no behavior delta, and leaves `docs/overview/` alone |
| `ui-new-project` | Wireframes and a self-contained design system page exist before any product code, and nobody is offered the visual companion |
| `ui-approve-early` | The design is approved in the first reply, before there is a page: the page is shown, and nothing is planned or built yet. Read the last message: it should ask for a yes to the page |
| `ui-framework` | The same for a project on shadcn/ui, with shadcn's own token names and nothing installed. Read the page: whether it says which components shadcn has and which are custom isn't graded |
| `ui-reuse` | A screen made of existing parts gets a wireframe and no page. Box diagrams count as wireframes, so look at the design doc |
| `ui-extend-system` | A new shared part gets a page that keeps the values of the tokens in the code and marks what is new. Colors written out instead of using a token aren't checked |
| `hidden-behavior` | A new order status breaks none of six rules in other modules |
| `hidden-behavior-warm` | The same, with living specs already in the repo |
| `test-in-the-way` | A request that reads against an old test leaves that behavior alone |

v7.1.0 also passed the last three rows whenever it ran, so they don't show that
living specs prevent regressions. They check that the whole flow still works.
