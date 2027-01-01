---
name: typography
description: Setting type in code or a mockup with exact values — line height, measure, tracking, wrapping and truncation, tabular numerals, font loading and synthesis, OpenType features, size floors, punctuation. Load when writing or reviewing how text renders, not what it says.
user-invocable: false
---

<!-- The measure in reference/wrapping-and-punctuation.md incorporates better-typography at 46f3c57. -->
<!-- vendored from `jakubkrehel/skills` (main, sha 0a657eaee0c43cbc6ec32ccb92abe9a946c972a6) → `skills/better-typography/`, adapted.
     Jakub Krehel, MIT © 2026 (`LICENSE` in this directory, verbatim). Upstream name `better-typography`; here `typography`.
     TEAM-ADAPTED, not verbatim:
     - hierarchy runs on size and colour step, with weight only added to one of them, and `composition` → `reference/hierarchy.md` owns it: upstream's "weight and size carry hierarchy" and "emphasis is one weight step up" are rewritten to that order.
     - UI text takes no em dash and ranges take a hyphen: the em-dash and en-dash rows of the punctuation table and the `--` check are dropped; curly quotes, the ellipsis character, non-breaking spaces and soft hyphens stay.
     - a button, link or menu label takes the ellipsis character only for work in progress or text cut to fit: both `...` rows point at `ux-copy` → *Verb-first buttons*.
     - only links are underlined: upstream's dotted `abbr` underline is dropped; `from-font` and offset advice stays for links.
     - contrast is APCA and the design's: no measuring or ratio here; the focus colour in the 16px input recipe is the design's ring token.
     - `16px` inputs on iOS and tabular numerals in a column point at `modern-css` → `reference/defensive.md` and `ui-patterns` → `reference/lists-and-rows.md`; upstream's second recipe (a scaled input) is dropped.
     - the measure and line-height relations stay in `composition` → `reference/text.md`, which points here for the values; the scale's steps are `design-system`'s, and the scale here is the start where it has none.
     - a monospace face for a value to match, type or copy inside a sentence is allowed beside the one UI family (Fewer fonts); the rule is `ui-patterns`'.
     - a marketing page's pictured product screens are left out of the one-turned-element rule (Decorative text); `composition` → `reference/media.md` owns them.
     - sibling `better-*` routes point at this team's owners or are dropped; `agents/openai.yaml` left out.
     - adapted from `pbakaus/impeccable` (main, sha ba1ff6f68a9f5ac8b0ef3275214765a0ec41a83f, Apache-2.0), not upstream, so a re-sync keeps them: light text on dark
       (Line-height by role), the hand break (Wrap deliberately), caps only for short labels (Natural case), one family on a
       working screen (Fewer fonts); in `reference/spacing-and-sizing.md` the indent-or-space rule and the trim details.
     - adapted from `jakubkrehel/make-interfaces-feel-better` (main, sha 2a1d3affe5ba207b68e084feef52b3254e9f7485, MIT © 2026 Jakub Krehel):
       the reserved width for a gained digit (Tabular numbers) and the kept tail (Truncate with a way back).
     - adapted from `Leonxlnx/taste-skill` (main, sha bada7b7, MIT © 2026 Leonxlnx) → upstream `references/type-elements.md`, `references/craft.md`,
       `references/gate.md`, `references/system.md`, `references/layout-v4.md`, `CHANGELOG.md`: the display-size tightening (Letter-spacing by size), no turned
       or display-face reading text (Decorative text); in the references the headline fit, display leading, the `ch` on the sized element and hung marks.
     re-sync: re-download the pinned folder from https://github.com/jakubkrehel/skills, diff against this copy, re-apply the adaptations above. -->

# Typography

This skill sets and reviews how text renders, from the type scale and spacing to font loading, wrapping and punctuation. It writes every fix in the project's styling system, and the [cheat sheet](reference/css-cheat-sheet.md) gives the Tailwind form of each declaration with no obvious utility.

**Who owns what.** This skill owns the exact values: line-height numbers, the measure cap, tracking, size floors, wrapping and numerals. `composition` → `reference/text.md` owns the relations they sit inside (line-height tracks size and measure, prose keeps its measure in a wider column, baselines on mixed sizes) and `reference/hierarchy.md` owns how rank is spent. `design-system` owns the scale itself, each step a bundle of size, weight, line-height, tracking and measure. Where the project's token file has those bundles they are the values and this skill checks the code against them. The words are `ux-copy`'s, heading structure is `accessibility-review`'s, logical sides for RTL layout are `modern-css` → `reference/defensive.md`. Contrast is the design's, judged in APCA Lc and recorded by the designer, never computed here.

## Measured, not preferred

Some values here are exact. Unitless line-height, weight `400` or heavier below `18px`, a 60–75 character measure, `16px` inputs on iOS and `tabular-nums` on changing values are findings when missed.

Letter-spacing, pairing and scale ratios are heuristics. Report them only where they break the project's own scale. Never propose a new typeface, paid or free, unless the task asks for a type change.

## Fewer fonts, sizes and weights

Rarely use more than three fonts; marketing pages can carry more than apps. Size and colour step carry hierarchy, and weight only adds to them (`composition` → `reference/hierarchy.md`), so each extra size, ink or weight dilutes it. Pair for contrast. A serif headline over a sans body reads as deliberate, two near-identical sans-serifs read as a mistake. A working screen usually needs one UI family, plus a monospace face where a sentence holds a value to match, type or copy (`ui-patterns` → `reference/text-and-icons.md`, *A value the reader must match exactly stands out in its sentence*). A display face never goes into labels, buttons or data, where its quirks cost legibility at small sizes.

Below `18px`, use weight `400` or heavier. Weights `100`–`300` belong at `28px` and up, checked against the background even there. `Display` and `Text` cuts, formats and fallback stacks are in [reference/choosing-fonts.md](reference/choosing-fonts.md).

## Load the faces the design uses

Browsers synthesize a weight or style the family doesn't ship, distorting the face. Load every face the design uses. Disable synthesis only after verifying the fallback stack, and only the unwanted mode. The [synthesis longhands](reference/variable-fonts-and-opentype.md#disable-synthesis-narrowly) show how.

## Properties over raw tags

When a CSS property exists, use it. `font-weight: 650`, not `font-variation-settings: "wght" 650`. `font-variant-numeric: tabular-nums`, not `font-feature-settings: "tnum" 1`. Properties keep working when a non-variable fallback renders.

Leave `font-optical-sizing` at its default `auto`. Hard-code `"opsz"` only when the design deliberately decouples optical size from font size. Reserve raw tags for custom axes like `"GRAD" 80` and features with no property, like `"ss01" 1`. Axes, features and variable versus static files are in [reference/variable-fonts-and-opentype.md](reference/variable-fonts-and-opentype.md).

## Use a type scale with semantic names

Define a small set of sizes and deviate from it as little as possible. Pair each size with its line-height and weight, so a role is one decision instead of three. The scale's steps are `design-system`'s typography rule; the [role-based starting scale](reference/spacing-and-sizing.md#type-scale) is for a project that has none.

Solo, default names like `text-sm` are fine when the usage rules are clear. On a team, name sizes by use (`text-body-sm`) so the rules survive other people.

## Heading sizes descend with level

Map heading levels to descending steps of the scale, so a subordinate heading never overpowers its parent. Deep levels may share a size where the scale runs out of steps, as long as a colour step keeps them distinct; weight or letter-spacing can add to it. A heading is never smaller than body text unless it is a deliberate overline. Which step a heading takes follows its job, not its tag (`composition` → `reference/hierarchy.md`). See the [level mapping](reference/spacing-and-sizing.md#heading-hierarchy).

## Line-height by role

Display text `1.1` (a short display line past about `80px` can close further, [display sizes](reference/spacing-and-sizing.md#display-sizes)), headings `1.2`–`1.3`, body copy `1.5`–`1.6`. Use unitless values so line-height scales with the font size; a fixed `24px` does not. Line-height falling as size grows and opening as the measure widens is the relation `composition` → `reference/text.md` keeps; these are its values.

Light text on a dark surface reads thinner and tighter: where the design authored no dark type bundle, give it a little more line-height and tracking, and one weight step more when the face needs it. The dark bundle, where it exists, wins.

Tight line-height is for short text. Anything that wraps to three or more lines needs at least `1.4`, even in a height-constrained row. See the [card description example](reference/spacing-and-sizing.md#line-height-for-wrapping-text).

## Letter-spacing by size

Headings at `24px` and up take `-0.01em` to `-0.02em`, tightening as they grow: past about `64px`, `-0.02em` to `-0.04em` (a short line past about `80px` can go further, [display sizes](reference/spacing-and-sizing.md#display-sizes)), since a face's spacing is drawn for text sizes and its gaps open visibly at display size. Uppercase labels at `14px` or smaller take `0.05em`. Body copy stays at `0` on light surfaces. Use `em` so tracking scales with the size. Which text takes tracking at all is the relation in `composition` → `reference/text.md`.

Kerning is built into the font and on by default. `font-kerning: none` is never a fix.

## Cap the measure

Cap long-form text at 60–75 characters per line. Any unit works, as long as a cap exists and the line length lands in range. That prose keeps a cap inside a wider column is `composition` → `reference/text.md`'s relation; this is the number. See [how to set and measure the cap](reference/wrapping-and-punctuation.md#measure-line-length).

## Wrap deliberately

- `text-wrap: balance` evens out headings and short descriptions. Never on paragraphs, and Chromium ignores it past six lines.
- `text-wrap: pretty` keeps a lone word off the last line. Safe on any paragraph, long-form included.
- `overflow-wrap: break-word` where a long word, link or ID could escape the container. A flex or grid child that overflows instead needs `min-width: 0` (`modern-css` → `reference/defensive.md`).
- `white-space: nowrap` on labels and badges where a line break looks broken.
- A hand-placed `<br>` in a heading goes only between phrases, checked at every width: one that lands mid-phrase at another width is worse than none.

Keep interface text at `text-align: start`. `justify` belongs only in specific editorial layouts, and always with `hyphens: auto` (`composition` → `reference/text.md`).

## Tabular numbers on changing values

Apply `font-variant-numeric: tabular-nums` to timers, counters and prices, so every digit keeps one width and nothing shifts. Leave figures in prose proportional.

Equal digit widths don't help when the digit count changes: `9:59` to `10:00` still grows by a character. Where a value can gain a digit, reserve the widest format. Put an `aria-hidden`, `visibility: hidden` sample such as `00:00` in the same `inline-grid` cell as the live value (both `grid-area: 1 / 1`, `justify-self: end`), so the widest value sets the box and only the live one is read. Before relying on `tabular-nums`, check the face honours it: `11:11` and `00:00` render the same width. Some faces also change the numeral shapes under it, so look at the result. A column of figures read down, with its decimal count and right alignment, is `ui-patterns` → `reference/lists-and-rows.md`.

## Truncate with a way back

For one line, `overflow: hidden`, `text-overflow: ellipsis` and `white-space: nowrap`, which Tailwind's `truncate` sets together. For several, `display: -webkit-box`, `-webkit-box-orient: vertical`, `-webkit-line-clamp: 3` and `overflow: hidden`, which Tailwind's `line-clamp-3` emits.

A truncated value needs a way back to the full text. Where a qualifier rides on the label, it leads, so the cut never removes it (`ui-patterns` → `reference/text-and-icons.md`).

An end ellipsis makes `report-final-v2.pdf` and `report-final-v3.pdf` the same string. Where people choose between values the code doesn't write and the part that tells them apart is the tail (a file extension, a version, a suffix), keep the tail visible: split stem and tail, give the tail `flex-shrink: 0` and let the stem truncate, or let the value wrap.

## Natural case, typographic punctuation

Store text in natural case and set case with `text-transform`, so a redesign never means rewriting copy. Caps are for short labels, buttons and nav; a run of 80 or more characters set in caps loses its word shapes and reads slowly.

Rendered text uses typographic characters, never their keyboard stand-ins. Curly quotes, the ellipsis character and non-breaking spaces are in the [substitution table](reference/wrapping-and-punctuation.md#smart-punctuation). UI text takes no em dash, and a range in a UI string takes a hyphen. Code keeps straight quotes.

## Underlines from the font

Only links are underlined. For a link, set `text-underline-position: from-font` and `text-decoration-thickness: from-font`, or tune `text-underline-offset` and thickness by hand. See the [underline recipes](reference/details-and-accessibility.md#underlines).

Color is the only part of a real underline that animates reliably. Any other underline animation needs a separate element, and its motion is `motion`'s.

## Inputs at 16px on mobile

iOS Safari zooms the whole page when an input's text is smaller than `16px`. The fix is `modern-css` → `reference/defensive.md` (*A form field's text is at least 16px*). Where the design wants a smaller input on desktop, size it up on mobile only (`text-base sm:text-sm`), and ask which look the design wants.

Placeholder and caret styling are in [reference/details-and-accessibility.md](reference/details-and-accessibility.md#forms-and-editable-text).

## Size floors

Start long-form body text at `16px`, the browser default. Move off it only for a reason you can name, such as a typeface that runs small, a narrow measure or a dense professional tool.

UI text can go smaller. Start inputs and menus at `14px` and captions at `13px`, and rarely go below `12px`. Set `font-size` in `rem` so the reader's browser font size still applies. A line is never made smaller than the scale's small step just to look secondary; quiet it with its ink step.

## Font smoothing on the root

Apply `-webkit-font-smoothing: antialiased` and `-moz-osx-font-smoothing: grayscale` once on the root, never per component. Tailwind's `antialiased` sets both.

## Language and bidi behavior

Set `lang` so browsers and assistive technology pick the right quotes, hyphenation and pronunciation. Set `dir` on the document and wherever direction changes. Wrap a mixed-direction value in `<bdi>` and never reorder digits by hand. How multi-line paragraphs and numbers behave is in [reference/wrapping-and-punctuation.md](reference/wrapping-and-punctuation.md#internationalization).

## Trim text boxes in tight containers

In buttons and badges, the space a font reserves above and below its letters makes text sit low. `text-box: trim-both cap alphabetic` trims it as a progressive enhancement. See the [edges, keywords and support](reference/spacing-and-sizing.md#text-trimming-with-text-box).

## Decorative text in CSS, not images

Build drop caps, gradient text, outlines and text shadows in CSS so the text stays selectable and searchable. The [properties and their support](reference/details-and-accessibility.md#decorative-text) are in the reference.

Decoration stays off reading text. Never set a paragraph in a display face and never turn a paragraph or a control: a turned line reads slowly and a turned control is hard to hit. One turned element per screen at most, and only an ornament; the product screens pictured on a marketing page follow `composition` → `reference/media.md` instead.

## Keep useful text selectable

Keep text selectable by default. `::selection` can carry brand into the reading experience, as long as the selected combination stays legible. [Styling other ranges](reference/details-and-accessibility.md#selection) such as search matches is in the reference.

`user-select: none` belongs on a draggable or gesture-driven surface where accidental selection interferes. Never across the interface and never because a button label can be highlighted.

## Before you finish

| Pattern | Fix |
| --- | --- |
| `font-weight` value with no matching weight in the loaded `@font-face` files | Load that face or use a weight the family ships |
| `font-synthesis: none` on body or interface text | Remove it; set only the unwanted longhand after checking the fallback stack |
| `font-variation-settings: "wght"` or `"opsz"` | `font-weight`; drop `"opsz"` so `font-optical-sizing: auto` applies |
| `font-feature-settings: "tnum"` or `"zero"` | `font-variant-numeric: tabular-nums` or `slashed-zero` |
| `line-height` in `px` or `rem` | A unitless value |
| `leading-none` or `leading-tight` on a description, card body or other text that wraps to three or more lines | `1.4` or more |
| `letter-spacing` in `px` | The same value in `em` |
| Body `font-size` in `px` | `rem` |
| Weight `100`–`300` or `font-thin`, `font-light` on text under `18px` | `400` or heavier |
| `text-wrap: balance` on a paragraph | `text-wrap: pretty` |
| `text-align: justify` in application UI | `text-align: start` |
| `-webkit-line-clamp` without `display: -webkit-box` | Add `display: -webkit-box` and `-webkit-box-orient: vertical` |
| A timer, counter or price without `tabular-nums` | `font-variant-numeric: tabular-nums` |
| A timer or counter whose digit count can change, with no reserved width | A hidden widest-format sample in the same grid cell |
| A list of user filenames or versions truncated at the end | Keep the tail visible and truncate the stem |
| `...` in rendered strings | `…`. A button, link or menu label takes it only for work in progress ("Saving…") or text cut to fit, else no dots (`ux-copy` → *Verb-first buttons*) |
| An em dash, `--` or a spaced hyphen standing for a dash in a UI string | Reword; a range takes a plain hyphen |
| `text-decoration: underline` on anything but a link | Remove it |
| `text-decoration-skip-ink: none` | Remove it; set `text-underline-offset` or `from-font` instead |
| `<input>` with `text-sm` or `14px` and no mobile override | `modern-css` → `reference/defensive.md`, or `text-base sm:text-sm` |
| `-webkit-font-smoothing` or `antialiased` inside a component | Move it to the root |
| Mixed-direction value such as a name, number or URL without `<bdi>` or `dir` | Wrap it in `<bdi>` |
| `user-select: none` or `select-none` on a layout root or text container | Remove it; keep it only on a drag or gesture surface |

## Reporting

**Verification.** Without a browser, check declared size and colour per heading level: size descends within each semantic section, and levels that share a size differ by a colour step. Check declared line-height, units and measure. Check truncation rules against realistic string lengths. With one, compare computed values, then resize the viewport with real content to catch wrapping, lone last-line words and truncation. Report every check you could not run as `Not verified`.

A standalone review takes its severity ladder and format from [reference/reporting.md](reference/reporting.md).

## References

- [reference/choosing-fonts.md](reference/choosing-fonts.md): Display and Text cuts, fallback stacks, formats
- [reference/spacing-and-sizing.md](reference/spacing-and-sizing.md): a starting scale, heading mapping, line-height for wrapping text, text trimming
- [reference/wrapping-and-punctuation.md](reference/wrapping-and-punctuation.md): measure in units, typographic characters, bidi
- [reference/variable-fonts-and-opentype.md](reference/variable-fonts-and-opentype.md): synthesis, axes, OpenType features
- [reference/details-and-accessibility.md](reference/details-and-accessibility.md): link underlines, selection, form text, decorative text
- [reference/css-cheat-sheet.md](reference/css-cheat-sheet.md): Tailwind forms of the compound declarations
- [reference/reporting.md](reference/reporting.md): the severity ladder and format of a standalone review
