<!-- *Variants of one piece move along one axis* is technique adapted from `jakubkrehel/skills` (main, sha 0a657eaee0c43cbc6ec32ccb92abe9a946c972a6) → `skills/variant/`, MIT © 2026 Jakub Krehel.
     Left out: its in-page `?__variant` picker harness, its promote-and-delete step and its build instructions. -->

# Directions

Values craft, for drafting canvas directions from nothing.

## Start from a feature, never the shell

**Default it corrects:** the first artboard is a nav bar, a sidebar and an empty content well — decisions about navigation made before any feature exists to navigate.
**Rule:** draw the inventory's most central feature first (a flight search is two city fields, two dates and a button); the shell comes after a few features show what it has to hold. This is the same order as primitives before shells in `design-system`.

## Hierarchy first, detail after

**Default it corrects:** a first direction polished in faces, shadows and icons while its layout is still unsettled.
**Rule:** settle each direction's layout and hierarchy in grayscale, then spend colour, depth and finish on top. A direction that only works in colour fails `hierarchy.md` → *Hierarchy survives grayscale*.

## Draw only what the slice will build

**Default it corrects:** an attachments area on the comment box, a filter bar on the list, "coming soon" affordances — each drawn because it will exist one day, and each one a builder now has to build or ship half-done.
**Rule:** an artboard draws the smallest useful version of the feature. A nice-to-have is noted beside the working files, never drawn.

## A direction is a personality, held consistently

**Default it corrects:** 2–4 directions that differ only in accent hue, one direction mixing sharp and rounded corners, or a serious product drawn like a children's app because each picture was clear on its own.
**Rule:** start from the words for how it should feel (`${CLAUDE_PLUGIN_ROOT}/references/design-playbook.md` step 4). They are carried by concrete levers moved together: the face (a serif reads classic or elegant, a rounded sans playful, a neutral sans lets other levers speak), the colour (blue safe, gold expensive, pink light-hearted), the radius (none formal, small neutral, large playful), the shape of sections (straight edges on one grid formal, curves and blobs playful), the pictures (real screens, records, places and people serious; cartoon objects and characters playful, in any colour), and the voice of the copy (whose words are `ux-copy`'s). Every direction commits each lever one way and holds it on every artboard. The audience's own familiar sites are a fair guide to the register; a direct competitor's look is not. A costume isn't a personality: a navy band, stone columns and a handshake say "institution" about anyone, where plain levers and checkable facts say it about this one.
**Check:** the directions differ on at least two levers each, no artboard mixes radii families, and someone shown a still, asked what kind of company this is, gives an answer the words allow.

## Variants of one piece move along one axis

**Default it corrects:** three versions of a card or a header that differ in accent colour and a few words, or that vary structure, type and voice at once so the choice between them can't be put in a sentence. (Whole-screen directions differ on levers, above; this is for several answers to one piece's brief.)
**Rule:** pick one primary axis and give each variant a different position on it: structure (grouping, order, column count, what collapses), density (spacing scale, how much fits), emphasis (where filled colour goes, what recedes), type (scale steps, size contrast, measure) or voice (labels, tone, how much copy; words are `ux-copy`'s). Secondary choices follow from the axis rather than varying alone: a dense variant may take a smaller type step, and that is coherence. Default to three, on the real page's chrome and neighbours with real content and the item count the page will carry, since three rows make every structure look good. Name each for its direction (`Quiet`, `Editorial`, `Dense`), never `Option A`. Present the set as a table and mark no favourite:

| Variant | Axis position | Right when | Costs |
| --- | --- | --- | --- |
| Quiet | lowest visual weight | the page is used daily | least memorable |
| Editorial | largest type, most space | the moment deserves weight | eats vertical space |

Asked which, answer from how often the piece is seen and the product's personality, not from which was enjoyable to draw. Judge at the narrow and the wide frame; the answer can change between them.
**Check:** no two variants share a position, each one's axis states in a phrase, and every variant clears the same floor (focus, keyboard, narrow reflow, an error that names a recovery), which is never an axis.

## Ornament that reads as generated

**Default it corrects:** a first direction dressed in what generators reach for — a pill badge or small label above the headline, a row of icon-topped feature cards, a gradient background or button, a soft shadow under every resting card, tiny letter-spaced uppercase labels.
**Rule:** draw none of them. Each is a reflex the direction didn't choose, and a panel scoring 247 gallery sites found every one at least twice as often on the weak sites as on the strong (taste-skill v2's study: icon feature cards 28% against 1%, gradients 52% against 22%, resting shadows 48% against 24%, tracked caps 57% against 16%, pill badges 34% against 14%). Put a label's information in the heading or its first sentence; separate surfaces by a tone step; keep shadows for what floats: a menu, a dialog, or a pictured screen on a marketing page (`media.md`). The space a cut ornament leaves goes to scale (the main thing larger), the full content, or a picture made for this subject — never to the next ornament.
**Check:** no artboard carries one of the five unless the user's brief or brand asked for it by name, or a SECTION deck supplies an `eyebrow` string: draw that as plain text, never a pill or tracked caps.

## A working screen dressed as a template

**Default it corrects:** the dashboard every generator averages to — a tinted sidebar with a coloured active pill, "Welcome back" over four KPI cards each with an icon in a tinted circle, a green "+12.5%" and a sparkline, zebra rows under tracked uppercase headers, the accent on every button and tab.
**Rule:** colour goes on the data, not the chrome: the median of 23 measured product screens has about 3% coloured pixels, and 12 have no filled primary button (taste-skill v2.1's app-screen study, a sample its author chose). A KPI is a label over a number, the figure in ink rather than the brand colour; none of the 23 puts an icon or a sparkline on one. Navigation recedes: a neutral pill or a change of ink, the sidebar on the page ground. A table is rules and alignment, with grey sentence-case headers and no zebra or header band. A zero or new change takes grey or words ("4 new"), never status colour. With every tell removed, the space goes to the product: its own name and scope in the shell, its real data at real size, its main job one click away.
**Check:** no artboard of an app screen carries an icon-topped or sparklined KPI, a coloured chrome element beyond one control, or a zebra or uppercase-banded table, and each names its product and offers its main action.

## Finish

For a direction that is correct but plain. Each lever is optional; pick one or two, never all.

- **Supercharge a default** — bullets become icons (a check, an arrow, or one specific to the content), a testimonial's quote mark is promoted into a large coloured element, a link gets a custom thick or offset underline, checkboxes and radios take the brand colour when selected.
- **An accent border** — a colour strip only on a straight, unrounded edge (under an active nav item or a headline, or across the top of a square-cornered layout). Any rounded container — and any card, panel or alert — keeps an even edge (`ui-polish` → *Shadows for elevation, borders for structure*; `ui-patterns` → `reference/lists-and-rows.md` → *A box is a plain panel*).
- **A decorated background** — a panel or section in a different flat colour; a low-contrast repeating pattern, full-bleed or along one edge; a single shape or illustration placed deliberately. Whatever sits behind text stays low-contrast.
- **Rethink a component's form** — a dropdown with sections, columns, icons and supporting text; a table whose non-sortable columns merge into one cell with its own hierarchy, images and colour; a critical radio set drawn as selectable cards.
