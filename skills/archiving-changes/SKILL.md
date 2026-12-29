---
name: archiving-changes
description: Use when a feature branch or pull request has been merged into the base branch and your human partner asks to archive changes or bring the living specs or the project overview up to date
---

# Archiving Changes

## Overview

Fold the deltas of merged changes into the living specs, so the specs say
what the software does now. superpowers:maintaining-living-specs explains
the files; its
[format.md](../maintaining-living-specs/references/format.md) has the
format. Read both first.

A change can also carry an `overview.md`, with or without deltas beside it.
Its sections go into `docs/overview/`. superpowers:maintaining-overview and
its [format.md](../maintaining-overview/references/format.md) explain those:
read them when a waiting change has one.

**Core principle:** the merged code, the delta, and the spec must agree.
When they don't, your human partner decides which is right.

**Announce at start:** "I'm using the archiving-changes skill to fold merged changes into the living specs and the project overview."

Run this when your human partner asks for it or says yes to an offer. You
write under `docs/superpowers/living-specs/` and `docs/overview/`, and nowhere
else: code, tests, and the files a change brought stay as they are.

## Step 1: Find What's Waiting

1. `git status --porcelain` must print nothing. If it prints something, show
   it and ask.
2. Switch to the base branch, and pull if it has an upstream.
3. List the directories under `docs/superpowers/living-specs/changes/`. None
   means nothing is waiting: say so and stop.
4. Put them in the order they were merged:

```bash
git log --first-parent --reverse --diff-filter=A --name-only --format='commit %h %cs' \
  -- docs/superpowers/living-specs/changes/
```

   Changes that arrived in the same commit go in date order, by directory
   name. If one change's `Before:` matches what another change results in,
   that other one goes first, whatever the log says.

If your human partner hasn't said which to archive, show the list and ask:
all, or which one. When the one they pick follows an unarchived change to the
same domain or the same overview section, archive the earlier one first and
say so.

## Step 2: Check Against the Code

Run the full test suite. Then, for each scenario under ADDED, MODIFIED, and
BASELINE in the changes you're archiving:

- Its `Test:` line names a test that exists.
- That test checks what the scenario says, values included.
- With no `Test:` line, read the code and confirm it does what the scenario
  says. List these in your final message as untested.

For each REMOVED entry, confirm the code no longer does it.

For each section of an `overview.md`, confirm the software is the way it says:
the parts, what depends on what, where a screen leads. For each line under
`## Gone`, confirm the thing is gone. What only people can know, like the
reasons behind a decision, needs no check.

A later waiting change can explain a mismatch: when its `Before:` matches
this delta, or a later waiting `overview.md` rewrites or drops the same
section, the software already reflects the later one. Carry on.

**Any other mismatch: stop and ask.** Say what the delta promises, what the
code does, and which change it came from. A spec edited to match the code
turns a regression into a requirement.

**When changes carry overview sections,** compare them with each other and
with `docs/overview/` before you fold anything (see The overview). If two
can't both hold, ask now, while no commit states either as settled. A change
whose author had read the other one (it was on the base branch at `Base:`)
replaces it on purpose: that is no contradiction.

## Step 3: Fold In One Change

Take the oldest first. For each domain file in the change, find each
requirement by name in `<domain>.md`. If the file doesn't exist, create it
with a one-line `## Purpose` and `## Requirements`.

| Entry | The spec | Do |
|-------|----------|----|
| ADDED | doesn't have it | Add it next to related requirements |
| ADDED | has it, identical | Nothing |
| ADDED | has it, different | Ask |
| MODIFIED or REMOVED | matches `Before:` | Replace it, or delete it |
| MODIFIED or REMOVED | differs from `Before:` | Another change got there first: see below |
| MODIFIED | doesn't have it | Add the new version, unless an archived change removed or renamed it: then ask |
| REMOVED | doesn't have it | Nothing. If an archived change removed it, say so |
| BASELINE | doesn't have it | Add it, unless an archived change removed it |
| BASELINE | has it, identical | Nothing |
| BASELINE | differs, because an archived change MODIFIED it | Keep the spec's version |
| BASELINE | differs, because an archived change also recorded it as BASELINE | Keep every scenario from both. Ask if they contradict |
| BASELINE | differs, and no archived change explains it | Ask |

`Test:` lines don't count as a difference. Keep the one that names a test
that exists.

**When another change got there first,** compare three texts: `Before:`, the
spec now, and the delta. What each side changed since `Before:` is its
intent.

- **The two intents can both hold** (one added a scenario, the other
  reworded a different one): write a requirement that keeps both. Every
  scenario either side added stays.
- **They can't both hold** (30 minutes became 15 in one and 60 in the
  other): stop and ask. Give both versions, the change each came from, and
  what the code does now. The later merge is not automatically right.

**Once they've answered:**

- **The answer is what the code does:** fold that version, archive the
  changes it settles, and put the decision in the commit message.
- **Something only people can know,** like who decides or why: there is no
  code to compare. Fold the version they chose, archive the changes it
  settles, and put the decision in the commit message.
- **It isn't what the code does:** leave the contradicting changes waiting. Say the code needs a
  fix on a feature branch, with its own delta. When that fix is merged, its
  delta settles the contradiction: fold it, and don't ask again.

Then read the whole domain file once. Look for requirements that now
contradict each other, and for scenarios that were there before and are gone
without a delta that removed them. Fix what you dropped; ask about
contradictions.

### The overview

If the change has an `overview.md`, fold it in after its domain files. Its
`Base:` line names the commit whose overview the author read. For each
section, compare two versions: the one in force at `Base:`, and the one in
`docs/overview/` now.

```bash
git show <Base>:docs/overview/<file>
# overviews already waiting then: their sections count as in force at Base too
git ls-tree -r --name-only <Base> -- docs/superpowers/living-specs/changes/ | grep '/overview\.md$'
```

| The section now | Do |
|-----------------|----|
| Same as at `Base:`, or in neither | Put the change's version in: replace the section, or add it |
| Differs from `Base:`, and both can hold | Another change got there first: write one section that says what each side added |
| Differs from `Base:`, and they can't both hold | Stop and ask, as above. Two decisions that contradict each other are this case |
| Differs from the change's version, and `Base:` is missing or unknown | Show both and ask |

- **`## Gone`:** delete each section it lists, and a file left with no
  sections. If another change rewrote that section after `Base:`, ask.
- **Headings:** `### ` in the change is `## ` in the file. In a decision,
  `### ` becomes the `# ` title and `#### ` becomes `## `.
- **Files:** create one when there is a section to put in it, starting with a
  `# ` title. `Base:` and `## Gone` stay behind.
- **`docs/overview/README.md`** says that merged work not described yet is
  under `changes/` in `../superpowers/living-specs/`, with a link to that
  folder. If there is no README and no change brings one, ask what the project
  is and for whom.

Then read each file you touched from top to bottom, as a developer on their
first day. Every sentence says how things are now, without naming code.

- **Names code, or tells what changed:** leave it out, and say so in your final
  message. The change's own `overview.md` stays as it was written.
- **Made wrong by this change,** in a section the change didn't rewrite:
  correct it to what the software does, and say so. If that takes a reason or
  a decision nobody has given, ask.

## Step 4: Move and Commit

```bash
mkdir -p docs/superpowers/living-specs/archive
git mv docs/superpowers/living-specs/changes/<change> docs/superpowers/living-specs/archive/<change>
git add -- docs/superpowers/living-specs
[ ! -d docs/overview ] || git add -- docs/overview
```

Show your human partner `git diff --cached` for the domain files and
`docs/overview/`. Ask whether
to commit on the base branch or on a branch for a pull request. If they've
already told you where to commit, do that without asking again.

One commit per change, holding the folded spec, the folded overview, and the
move:

```bash
git commit -m "docs: archive <change> into living specs"
```

An interrupted run is then safe to restart: what's still under `changes/` is
what's left.

Go back to Step 3 for the next change. Push only if they asked you to.

## Finish

Report which changes were archived, which are still waiting and the question
each one waits on, any merges where another change got there first, the
scenarios with no test, and what changed in the overview, with any sentence
you left out.

## Common Mistakes

| Mistake | Instead |
|---------|---------|
| Archiving from a feature branch | The base branch. Unmerged behavior isn't in force. |
| Letting the later change overwrite the earlier one | Compare against `Before:`. Both intents survive, or you ask. |
| Settling a contradiction by what the code does | The code shows who merged last, not what was wanted. Ask. |
| One commit for everything | One per change, so a restart is safe. |
