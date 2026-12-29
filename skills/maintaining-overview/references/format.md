# Project Overview Format

## What each file holds

| File | Holds | Leaves out |
|------|-------|------------|
| `README.md` | What the project is, for whom, what problem it solves; what to read first; where waiting changes are | Install, run, and test steps: the repo's own README has them |
| `architecture.md` | The main parts and what each is responsible for, a Mermaid diagram, the main data flow, outside systems, boundaries that must not be crossed | Directory listings, classes |
| `features.md` | Each feature: what it does, for whom, which features it depends on **and why**, a link to its living spec | Detailed behavior |
| `screens.md` | Each screen: its purpose, what people do there, where it leads, which feature it belongs to | Routes, every button |
| `design-system.md` | UI principles: tone, layout, what colors mean, when to use which pattern | Tokens, component names, props |
| `decisions/<slug>.md` | One decision in force | Small choices that are easy to reverse, and decisions no longer in force |

A file exists once it has something to say. Keep each to about two pages.

## A file in `docs/overview/`

`# <Title>`, then one `## ` section per part, feature, screen, or principle.
The heading is how a later change finds the section, so keep it short and
stable. The diagram goes under `## How it fits together`.

`README.md` always says that work merged but not described yet is under
`changes/` in [living specs](../superpowers/living-specs/). Link to that
folder: `changes/` itself disappears whenever nothing is waiting.

A decision:

```markdown
# Carts are kept on the server

## Context
## Decision
## Alternatives
## Consequences
```

## A change's `overview.md`

- `# Overview: <topic>`, then `Base: <commit>`: the commit on the base branch
  whose overview in force you read. Archiving uses it to notice that another
  change rewrote a section after you read it. If you take in newer work from
  the base branch, read the overview again and update both the sections and
  `Base:`.
- `## <file>` for each file touched, with each affected section under it as
  `### <heading>` and its full text.
- For a decision, `## decisions/<slug>.md`, then its title as `### ` and its
  four parts as `#### `.
- `## Gone`, only if something no longer exists: one line each,
  `- <file>: <heading>` or `- decisions/<slug>.md`.
- Links are written as they will work from the file in `docs/overview/`.

`Base:` and `## Gone` are for archiving. They never reach `docs/overview/`.

```markdown
# Overview: Cart
Base: 3f2a9c1

## features.md

### Cart
Holds what a customer has picked until they pay.
Depends on Catalog, because prices are always the current ones.
Details: [cart](../superpowers/living-specs/cart.md)

### Checkout
Takes payment for what is in the cart.
Depends on Cart, because that is the only place an order starts.

## screens.md

### Cart
Customers review and change what they picked. Leads to Checkout. Part of Cart.

## decisions/cart-storage.md

### Carts are kept on the server

#### Context
Many customers pick on their phone and pay on their computer.

#### Decision
A cart belongs to the account and is kept on the server.

#### Alternatives
Keeping it in the browser needs no account, but the cart stays on one device.

#### Consequences
Customers log in before they can fill a cart.

## Gone
- screens.md: Buy now
```
