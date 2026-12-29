---
name: maintaining-living-specs
description: Use when changing how existing software behaves, including small fixes, or when an existing test is about to be edited, skipped, or deleted
---

# Maintaining Living Specs

## Overview

A living spec says how the software behaves today, one file per domain. A
delta says how one change alters that behavior. Read the first before you
design; write the second so your human partner sees what changes before it
does.

**Announce at start:** "I'm using the maintaining-living-specs skill to check the behavior already in force."

```
docs/superpowers/living-specs/
├── <domain>.md                             # behavior today
├── changes/YYYY-MM-DD-<topic>/<domain>.md  # merged with its code, not folded in yet
└── archive/YYYY-MM-DD-<topic>/<domain>.md  # folded in
```

`<domain>.md` and `archive/` are written only by superpowers:archiving-changes,
after the code is merged. On a feature branch you write under `changes/` and
nowhere else in this tree.

A change's `overview.md` is not a domain, so no domain may take that name. It
belongs to superpowers:maintaining-overview.

## Read the Behavior in Force

Behavior in force = `<domain>.md` plus every delta for that domain under
`changes/` on the base branch, applied in the order they were merged. A
pending delta wins over `<domain>.md`: its code is already live. When two
pending deltas change the same requirement, combine what each changed since
its `Before:`. superpowers:archiving-changes has the command that lists them
in merge order.

1. List `docs/superpowers/living-specs/`. Pick the domains your change
   touches, including the ones that only react to what you're changing: who
   reads this value, who lists these statuses, who listens for this event.
2. Read each domain file and its pending deltas.
3. Name the requirements your change must keep, and the ones it alters.

If the directory doesn't exist, or has nothing for an area you're touching,
see An Area With No Spec Yet.

If the spec and the code disagree, tell your human partner which says what
and ask which is right. Until they answer, neither is.

## When a Change Needs a Delta

| Change | Delta? |
|--------|--------|
| Behavior someone can observe changes | Yes |
| Bug fix that restores what a spec already says | No |
| Bug fix to behavior no spec describes | Yes |
| Protected test moved or renamed (see Protected Tests) | Yes, its `Test:` line only |
| Any other refactor, formatting, docs, typo | No |

No delta means nothing to write here. Go do the work.

## Write the Delta

Read [references/format.md](references/format.md) for the format and an
example.

**Where it goes depends on where the work is:**

- **Designing:** in the design doc, under `## Behavior changes`. The design
  doc can land on the base branch before any code does, and a delta under
  `changes/` there would claim the change is live.
- **On the feature branch:** at
  `docs/superpowers/living-specs/changes/YYYY-MM-DD-<topic>/<domain>.md`,
  committed with the first code that changes behavior. Use the design doc's
  date and topic when there is one.

Every MODIFIED and REMOVED entry carries a `Before:` block with the
requirement in force, copied word for word with its scenarios. Archiving
uses it to notice that another change got there first.

Fill in each scenario's `Test:` line in the commit that adds the test.

**Your human partner approves the delta before the code is written.** Say in
your message which existing behavior changes, and how. A line in a file they
haven't opened is not approval.

If you find during the work that behavior outside the approved delta has to
change, keep the old behavior and carry on. If it can't be kept, stop and
ask.

## An Area With No Spec Yet

Describe only the area you're about to touch, from its code and tests:

- Behavior your change alters goes in a `Before:` block.
- Behavior your change must keep goes under `## BASELINE Requirements`.

Mark anything that looks like a bug, and ask your human partner to confirm
the list along with the design. What the code does is evidence of what was
intended, not proof.

## Protected Tests

> A test named by a `Test:` line may have its expectations changed, be skipped, or be deleted only when the approved delta lists that behavior as MODIFIED or REMOVED. Otherwise a red test means the code is wrong. MODIFIED unlocks only the scenarios whose expected behavior the delta changes or drops: a scenario restated unchanged, or an entry that changes only a `Test:` line, stays protected.

Renaming, moving, or refactoring a protected test is fine while it expects
the same thing. Record the new location as a MODIFIED entry that changes
only the `Test:` line. That entry needs no approval: no behavior changes.

A requirement you must keep that has no test gets one first: write it, and
see it pass on the code as it is, before you change that code. Record it on
the requirement's `Test:` line: under BASELINE if no spec has the
requirement yet, otherwise as a MODIFIED entry that changes only that line.
