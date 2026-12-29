# Designing Screens

Two things get settled before anything is built, each in the form that shows
it best:

- **Layout:** wireframes, in text, in the conversation.
- **The look screens share** (colors, type, spacing, shared components): the
  design system page, one static HTML file your human partner opens in a
  browser. Only when that look is new or changes.

Start by reading the look the project has: tokens, theme, and shared
components in the code, and the design principles in the project overview.
Then draw the wireframes. They tell you which components you need, and so
whether you need a page.

## Wireframes

Draw one for every screen the change adds, and every screen whose layout it
changes. Show it in the message where you describe the screen.

```
Loans
┌────────────────────────────────────────────────┐
│ Bookshelf               Books  [Loans]         │
├────────────────────────────────────────────────┤
│ 2 books are out                                │
│                                                │
│ Title              Who has it   Since          │
│ Invisible Cities   Noor         1 Dec          │
│ The Summer Book    Emil         20 Dec         │
└────────────────────────────────────────────────┘

Loans, nothing is out
┌────────────────────────────────────────────────┐
│ Bookshelf               Books  [Loans]         │
├────────────────────────────────────────────────┤
│        Every book is on the shelf.             │
└────────────────────────────────────────────────┘
```

- **A frame around each screen,** in a fenced code block, as above. Draw one
  for each state too. The design doc uses the same frames.
- **Real content:** names, labels, and messages as they would appear.
- **Every state that changes the layout:** the normal one, and where they
  apply, empty, error, loading, and a narrow screen.
- **Two or three layouts side by side** when more than one makes sense, with
  the one you'd pick and why.
- **Lines that meet:** pad every row of a frame to the same width.

A wireframe settles layout, order, and content. Color, type, and exact sizes
are not in it. The ones your human partner settled on go into the design doc
unchanged.

## When the Look Needs a Page

| The change | Page? |
|------------|-------|
| A new project with screens | Yes |
| Adds or changes a shared color, type style, spacing, or component | Yes |
| First use of a UI framework (shadcn/ui, MUI), even with its default theme | Yes, a short one |
| A screen made of parts the project already has | No |
| Another stock component of the framework in use, unrestyled | No |
| A small change to an old UI with no clear system | No: match what is there |
| A change to a look the project has, to an exact value your human partner gave ("make the button cornflower blue") | No |

A one-file tool you build without a design needs neither wireframe nor page.
Any other change that needs a page is at least a small change with a design doc,
even when its diff would fit in a message.

## The Design System Page

Write it once the wireframes are settled, next to the design doc and with the
same date and topic:
`docs/superpowers/specs/YYYY-MM-DD-<topic>-design-system.html`. Commit the two
together, by path, and link the page from the doc.

It is one file that opens from disk, offline: CSS in a `<style>` element, no
JavaScript, no other files, nothing loaded from the network. For a font that
would have to be loaded, name it on the page and show the closest system font.

It holds:

1. **Tokens** as named CSS custom properties on `:root`, each shown with its
   name and value.
2. **The components the wireframes need,** built from those tokens, with their
   states (hover, focus, disabled, error) drawn side by side.
3. **One sample screen** that follows a settled wireframe.

**The first page in a project** can show two or three directions when your
human partner has none in mind. Once they pick, cut the page down to that one.

**A page for an existing look** starts from the values in the code today, not
from an older page. Show only what changes and what sits next to it. Label
each item New or Changed, and show Changed ones before and after.

After the merge the page is a record of that change, and nobody updates it.
The code holds the tokens. UI principles go to the project overview, in words
and without tokens (superpowers:maintaining-overview).

## With a UI Framework

The framework is the base of the design system. The page settles only what
the project decides on top of it:

- **The theme:** colors, radius, fonts, spacing, light and dark, under the
  framework's own token names (`--primary` and `--radius` for shadcn/ui), so
  the values move straight into its theme settings.
- **The components,** by the framework's names: which stock ones the wireframes
  use, which variants you add, and which you build because the framework has
  none.
- **One sample screen** with that theme.

Look up token names and default values before you write the page: in the
installed code, or else in the official docs or registry for that version,
which you can fetch. Say on the page where they came from. When a fetch
failed, write them from memory and say that instead.

A static page can't run React or Vue components, so it imitates them: say so
on the page. The theme follows the page; the components' structure and behavior
follow the framework. When the framework is only CSS, put its real CSS in the
page.

Use the framework's component wherever it has one, styled as it comes plus
what was approved.

Which framework to use is your human partner's choice. If they haven't named
one, it can be one of the approaches you lay out. Install nothing before the
design is approved. The choice is a decision for the project overview, with
its reason (superpowers:maintaining-overview).

## Approval

Give the absolute path of the page and ask your human partner to open it.
They approve the design doc and the page before the plan. If they approved the
design before the page existed, that didn't cover the page: show it, and get
their yes before superpowers:writing-plans.

If they told you to skip the questions or just build it, write a page only
if they ask for one, and name the look you chose in one line.
