---
name: ui-patterns
description: "House rules for how a built surface behaves and is put together — telling apart things a reader could confuse, form validation and focus, field order, mutation outcomes, per-row control labels, table filters and tabs, statuses, an icon beside a wrapping label, a concept's icon map, a chooser with one option, prose and figures to cut, actionable CLI output spans, AI waits and approvals. Behavior, semantics and grouping, plus a few owner's looks a design system can overrule in writing. Load the one group matching your build target."
user-invocable: false
---

<!-- index rows for the count field, sticky phone bar, self-advancing tabs, price switch, filtered totals, opening hours, nav chevron, notice line and near-match reply point at entries adapted from `Leonxlnx/taste-skill` (main, sha bada7b7), MIT © 2026 Leonxlnx; each reference file names its upstream files. -->

Match what you're about to build in the index, load that **one** `reference/` group, leave the rest. Most patterns don't apply to most components, so loading the corpus is the failure this index exists to prevent.

Each entry states the pattern, then the **default it corrects** — the thing that gets written when nobody consults the file. Read the second field as recognition: if it describes what you were about to do, the entry is for you.

## Different things look different

**When a reader could take one thing on the screen for another, make the difference visible.** Text of the same size, weight and color says "same kind of thing". This holds in every group, sample data included; for what a terminal prints, `reference/terminal-output.md` says how.

- **Test:** read the screen cold, as someone who doesn't know the product. It fails where a piece can be read two ways, or where you can't see where one fact ends and the next begins.
- **Fix:** the lightest difference that settles it: its own place first, then size or color, then typeface or a tint. Where two things would still read the same, show the word or detail that tells them apart. A change of hue alone doesn't settle it, because a color-blind reader may not see it. Parentheses, quote marks and dots don't count.
- **Example:** in `Paste the live key into the plugin.`, `live` reads as an adjective. In `Paste the <code>live</code> key into the plugin.`, with `live` in monospace on a quiet tint, it reads as the key's name.
- **Limit:** add a difference only where a misreading is possible. Marking every name and number makes them all look alike again.

Two cases have an entry with the details: separate facts (`reference/lists-and-rows.md` → *Each fact about an item gets its own place*), and a value the reader must match, type or copy inside a sentence, the word a confirm asks for included (`reference/text-and-icons.md` → *A value the reader must match exactly stands out in its sentence*).

Where a neighbouring screen, the mockup or approved copy leaves two things alike, build the difference and name the divergence in your return. A word or detail the mockup or copy doesn't have goes back to whoever wrote it. Two things it already tells apart another way stay as drawn.

## The index

| About to build | Load |
|---|---|
| a form · a submit button · validation · the message under an invalid field, or on a refused group, block or upload · where an error goes, a failed press in a dialog included · an input and its button on one row · a checkbox, radio or switch and the words beside it · a compact field stack · a field seeded with a stored value · a confirm dialog · anything that mutates and has to report back · a field's hint and error line · a choice list whose options have logos · a chooser holding one option · two outcomes of one step · a panel's buttons · a cookie banner · an amount-of-money field · an add, create or invite form · a count of guests, seats or nights · a sticky action bar on a phone | `reference/forms-and-mutations.md` |
| a control that repeats per row — Remove, Edit, a per-row menu · a row that renders differently for the viewer who owns it · a data table · a nav item, tab or row with an active/open state · a clickable row that also names an entity · a card or tile whose whole surface opens its item · a column of figures · a label/value ledger · a meta line, subtitle or header carrying several facts about one item · an error, notice or help text holding separate facts · a table's filter · the order a list opens in · a row, card or page whose name can be missing · a tab strip · an action for a group of items · sections, rows or card parts to set apart, a divider or hairline included · a panel, card or callout · reading text · a word that labels a value · a status that needs a reason · a page that lists a collection and lets you add to it · a tab set that advances on its own · a monthly/yearly price switch · a total or rate over filtered rows · a count or total on a list, tab or filter · opening hours or an open-now status | `reference/lists-and-rows.md` |
| an icon, badge or count beside a label · an icon-only button in a row of text · helper text under a control · a tooltip or input prefix · a caption · prose introducing a section · a message, empty state or notice beside a heading or figures · a heading or card around one button · a claim about a fee, a date or a rate · a stored name or a status word the UI renders · a label or sentence a mark, position, tag or control could carry · a third-party logo · a glyph or arrow · a concept's icon map · a saving or difference a view computes · a figure with a caveat or fixed period · a page heading under a breadcrumb · a target inside a line of text · a QR code · a copy button · a control tied to a device · links in a footer · an underline on a text button or other action · a status · a value to match, type or copy inside a sentence, such as a key's name · content centred in a screen · a nav item with a dropdown · a notice line (a cut-off, changed hours) | `reference/text-and-icons.md` |
| what a CLI prints for someone watching — a status line, an error, a run summary, a next-step hint | `reference/terminal-output.md` |
| what a screen shows while a model or agent works — a thinking label, a run's steps, a tool call in a thread, an approval prompt and its answer, the actions under a reply, a reply that is a near match or a script | `reference/ai-surfaces.md` |

One file is the normal load for a slice, two where it spans a form and the list it sits in. Nothing matched? `grep -ril "<term>" reference/`, then build it your way and name the gap in your return — silence here is an unwritten pattern, not a ruling.

## Applying one
- **Every line or message that carries two or more facts, in any group, gives each fact its own element, line or column**, sample data, captions and usage notes included, except where they make one phrase or only plain text fits; no `·` or other separator character joins them, even where a neighbouring screen, the mockup or approved copy does: `reference/lists-and-rows.md` → *Each fact about an item gets its own place*.
- **Every visible line you write, in any group, is read against the rest of its screen** and keeps only what nothing else there says, an error, a confirm or a success message included: `reference/text-and-icons.md` → *A line earns its place against the rest of its screen*.
- **Every entry here decides what a component does; the design system decides how it looks.** Sequence, semantics, grouping, where focus lands, where feedback reports — that's this corpus, and all of it holds whatever the project's system says. Appearance is the token file's (below), with one exception: an entry whose **Applies when** carries *A design system that settles it in writing wins* is an owner's house look. It names a mark (an edge, an icon, an underline, a chip, a code face) or how two buttons share a row, never a token's value, and holds until the repo's design system, ledger or `## Design system` section says otherwise in writing; the divergence goes in your return. Any other pattern that reads like a look is one to raise in your return.
- **A pattern decides what the repo hasn't settled.** Where the repo has settled it — a written note (a comment above the code, `CLAUDE.md`, the plan the lead handed down) or consistent practice across its neighbours — match the repo and name the divergence in your return, so one component never reads unlike the rest. Where an entry's **Applies when** says neighbours are no reason to repeat something, as the one on lines between groups does, or that no design system moves something, as the one on where an error sits does, the entry wins. Where you disagree with a pattern the repo hasn't settled, follow it and raise it in your return.

## Owned elsewhere
- **Appearance** — color, spacing, type, radius, elevation, duration, the rank a control takes, what a focus indicator or a selected row looks like: the project's token file, via the `## Design system` pointer.
- **Whether a CSS feature is safe here** — `modern-css` owns Baseline status and fallbacks.
- **An accessible primitive's anatomy** — dialogs, comboboxes, date pickers: `ark-ui`, or the repo's existing library.
- **Whether the journey works** — `ux-principles`, audited by `ux-auditor`. This corpus is the component in front of you, not the path through the product.
