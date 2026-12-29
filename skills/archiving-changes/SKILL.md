---
name: archiving-changes
description: Use when a feature branch or pull request has been merged into the base branch and your human partner asks to archive changes or bring the living specs up to date
---

# Archiving Changes

## Overview

Fold the deltas of merged changes into the living specs, so the specs say
what the software does now. superpowers:maintaining-living-specs explains
the files; its
[format.md](../maintaining-living-specs/references/format.md) has the
format. Read both first.

**Core principle:** the merged code, the delta, and the spec must agree.
When they don't, your human partner decides which is right.

**Announce at start:** "I'm using the archiving-changes skill to fold merged changes into the living specs."

Run this when your human partner asks for it or says yes to an offer. You
write under `docs/superpowers/living-specs/` and nowhere else: code, tests,
and deltas stay as they are.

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
same domain, archive the earlier one first and say so.

## Step 2: Check Against the Code

Run the full test suite. Then, for each scenario under ADDED, MODIFIED, and
BASELINE in the changes you're archiving:

- Its `Test:` line names a test that exists.
- That test checks what the scenario says, values included.
- With no `Test:` line, read the code and confirm it does what the scenario
  says. List these in your final message as untested.

For each REMOVED entry, confirm the code no longer does it.

A later waiting change can explain a mismatch: when its `Before:` matches
this delta, the code already reflects the later one. Carry on.

**Any other mismatch: stop and ask.** Say what the delta promises, what the
code does, and which change it came from. A spec edited to match the code
turns a regression into a requirement.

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
- **It isn't:** leave the contradicting changes waiting. Say the code needs a
  fix on a feature branch, with its own delta. When that fix is merged, its
  delta settles the contradiction: fold it, and don't ask again.

Then read the whole domain file once. Look for requirements that now
contradict each other, and for scenarios that were there before and are gone
without a delta that removed them. Fix what you dropped; ask about
contradictions.

## Step 4: Move and Commit

```bash
mkdir -p docs/superpowers/living-specs/archive
git mv docs/superpowers/living-specs/changes/<change> docs/superpowers/living-specs/archive/<change>
git add -- docs/superpowers/living-specs
```

Show your human partner `git diff --cached` for the domain files. Ask whether
to commit on the base branch or on a branch for a pull request. If they've
already told you where to commit, do that without asking again.

One commit per change, holding both the folded spec and the move:

```bash
git commit -m "docs: archive <change> into living specs"
```

An interrupted run is then safe to restart: what's still under `changes/` is
what's left.

Go back to Step 3 for the next change. Push only if they asked you to.

## Finish

Report which changes were archived, which are still waiting and the question
each one waits on, any merges where another change got there first, and the
scenarios with no test.

## Common Mistakes

| Mistake | Instead |
|---------|---------|
| Archiving from a feature branch | The base branch. Unmerged behavior isn't in force. |
| Letting the later change overwrite the earlier one | Compare against `Before:`. Both intents survive, or you ask. |
| Settling a contradiction by what the code does | The code shows who merged last, not what was wanted. Ask. |
| One commit for everything | One per change, so a restart is safe. |
