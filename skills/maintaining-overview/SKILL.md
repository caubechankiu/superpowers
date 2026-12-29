---
name: maintaining-overview
description: Use when designing or changing a project's features, screens, structure, or UI principles, including refactors that move responsibilities, or when making a decision that is hard to reverse
---

# Maintaining the Project Overview

## Overview

`docs/overview/` is what a developer reads on their first day, before opening
any code: what the project is, its parts, its features and what they depend
on, its screens, its design principles, and why the big decisions went the way
they did. This skill keeps it true while the project changes.

**Announce at start:** "I'm using the maintaining-overview skill to check what the project overview says."

```
docs/overview/                          # written only by superpowers:archiving-changes
├── README.md  architecture.md  features.md
├── screens.md  design-system.md        # only with a UI
└── decisions/<slug>.md
docs/superpowers/living-specs/changes/YYYY-MM-DD-<topic>/overview.md   # what you write
```

After the branch is merged, superpowers:archiving-changes folds your
`overview.md` into `docs/overview/`. Parallel branches would collide there, so
a feature branch leaves `docs/overview/` alone.

## What an Overview Sentence Is

It says how things are, in words that make sense to someone who hasn't opened
the code.

| Instead of | Write |
|------------|-------|
| "Checkout now takes its items from the cart instead of the product page." | "Checkout takes its items from the cart." |
| "`CartService` in `src/cart/` calls `GET /prices`." | "The cart asks the catalog for current prices." |

- **The present only.** Git and `archive/` hold the history.
- **No code.** Source paths, classes, functions, components, commands, routes,
  and design tokens stay in the code. A technology's name (PostgreSQL, React)
  belongs when it is part of the architecture or of a decision. Links to other
  overview files and to living specs are fine.
- **Behavior in detail** goes in the living spec, which a feature links to.
- **The project's language.** Write in the one its other docs use.

## Read the Overview in Force

Overview in force = `docs/overview/`, with each section replaced by its newest
version in any `changes/*/overview.md` on the base branch, in the order they
were merged. When two waiting versions of a section were written from the same
earlier one, neither saw the other: combine what each added.
superpowers:archiving-changes has the command that lists them in merge order.

Read it before you design: it tells you what your change touches.

## When a Change Needs It

Ask: once this change is merged, is any sentence in the overview in force
wrong, or is something missing that a new developer needs?

| Change | Write sections? |
|--------|-----------------|
| A feature, screen, or part is added, dropped, or given another purpose | Yes |
| Responsibilities move between parts, even when nothing behaves differently | Yes |
| The main data flow, an outside system, or what a feature depends on changes | Yes |
| A UI principle changes, or a new kind of shared pattern appears | Yes |
| A decision worth recording is made (see Decisions) | Yes |
| Bug fix, wording, or a refactor inside one part | No |

No means nothing to write here. Go do the work.

**A new project** (the base branch has no software yet) starts its overview
with its first change: include the sections of `README.md`.

**A project that already has software, but no `docs/overview/` and no waiting
`overview.md`:** write nothing unless your human partner asks for an overview.
One that covers only your change would mislead the reader it is for.

## Write the Sections

Write each section your change affects in full, as it will read in
`docs/overview/`, and only those:

```markdown
# Overview: <topic>
Base: <commit on the base branch whose overview you read>

## architecture.md

### <heading of a part>
<the whole section>

## Gone
- <file>: <heading of a section that no longer exists>
```

Read [references/format.md](references/format.md) before you write: it has
what each file holds, how a decision is laid out, and a full example.

- **Designing:** in the design doc, under `## Project overview`. The design
  doc can land before any code does.
- **On the feature branch:** at
  `docs/superpowers/living-specs/changes/YYYY-MM-DD-<topic>/overview.md`,
  committed with the first code that makes the overview wrong. Use the design
  doc's date and topic when there is one.

Before you finish the branch, read your sections against what you built, and
correct them.

## Decisions

Record a decision when it is hard to reverse, or when a new developer would
ask "why is it done this way?". One file each, named for the question it
settles (`session-storage.md`), so that a later answer replaces it.

The reasons come from your conversation or the design doc. If neither gives
one, ask your human partner. A reason you inferred from the code is a guess,
and a new developer can't tell it from the real one.

When a decision changes, rewrite its file to the decision now in force.
