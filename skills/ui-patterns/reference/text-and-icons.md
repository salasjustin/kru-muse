<!-- the copy button's write-confirmed success and timer rules are technique adapted from `jakubkrehel/make-interfaces-feel-better` (main, sha 2a1d3affe5ba207b68e084feef52b3254e9f7485) → `feedback.md`, MIT © 2026 Jakub Krehel. -->
<!-- *A chevron on a nav item means it opens a menu* and *A notice stays still, beside the fact it changes* are technique adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/sections-library.md` and `sections.md`, MIT © 2026 Leonxlnx. -->
# Text and icons

## A mark beside a label aligns to the label's first line

**Trigger:** an icon, bullet, avatar, status dot, badge or count set beside text that can wrap to two or more lines: a card title, page or sheet header, settings card, nav row or menu item.
**Pattern:** give the mark a box exactly one line tall and align it to the start of the text. A mark shorter than a line, such as a badge, centres inside that box.
**Default it corrects:** centering the mark against the whole text block, so it drifts to the middle of a two-line label and lands between the lines on three — or pinning it with a hand-tuned `margin-top` that is correct at exactly one font size.
**Why:** the reader's eye enters at the first line; the mark labels that entry point, not the paragraph's geometric center. A magic-number offset also silently breaks the moment the type scale, the line-height, or the user's zoom changes.
**Shape:**
```css
.icon { block-size: 1lh; align-self: start; }  /* one line tall, so it centers on the first line */
.lead { block-size: 1lh; display: flex; align-items: center; }  /* wraps a badge or count; the row sets align-items: start */
```
**Applies when:** the text can wrap. A single-line label that cannot wrap centers fine either way — reach for this when the string is user-supplied or the container is narrow. `lh` units carry a Baseline status; `modern-css` owns whether this stack needs a fallback. **Where the mark is also a tap target**, the one-line box is the *layout* box and the target grows around it by an invisible overlay (a pseudo-element), never visible padding, so the alignment above still holds.

## An icon-only control leaves the row's baseline group

**Trigger:** an icon-only button — copy, edit, remove, a disclosure caret — in a row aligned on `align-items: baseline` beside text.
**Pattern:** take the control out of the baseline group and centre it on the row's first line, where the mark beside wrappable text already sits (entry above).
**Default it corrects:** leaving it in the group as one more baseline-aligned item, which looks right until the control's box is taller than the text's.
**Why:** a control with no text in it has no real baseline, so it synthesises one at its own bottom margin edge. The row then aligns the *label's* baseline to the bottom of the button and drags the text down by the button's padding. Nothing overflows and nothing errors — the text just sits low, and the `margin-top` that appears to fix it is correct at exactly one control size.
**Applies when:** the row is baseline-aligned and the control has no text child. A control with a visible label has a baseline of its own and belongs in the group.

## Explanatory prose enters on request, and the request is a defect report

**Trigger:** about to write helper text under a control, a (?) tooltip, a prefix inside an input, a sentence introducing a section, a caption beside an image, a notice about how something will work, or an explanatory line at the top of a screen — or handed a request to add one.
**Pattern:** ship the screen without it. When prose is asked for, read the ask as a report that the control, its label, or the step order is unreadable — fix that, and write the line only where the words themselves were what was wanted.
**Default it corrects:** deciding on your own that the screen needs explaining — "Use the form below to update your profile" above a profile form, "Enter your email address" under a field labeled Email, a caption naming what the picture plainly shows — and then, once someone does ask for a line, pasting the sentence in and shipping, leaving the control that earned the ask exactly as it was.
**Why:** every redundant line is one more thing between the reader and the control they came for, and each one costs the *next* line credibility: prose that has been useless three times gets skipped on the fourth, including the time it mattered. That skip rate is also why the requested sentence is the wrong fix alone — the line reaches the few who read prose, while the unreadable label meets everyone. It's a second thing to keep true when the UI changes, too.
**The test before the register:** does this reader do anything differently, at this step, for having read it? A line that matters at a later step, or to someone whose case this isn't, moves there and shows when they reach it: a tax note waits for an amount to tax. What they have to fetch for a later step, or what would change the choice in front of them, matters now and stays. A true sentence in the right vocabulary still fails it if they'd press the same press either way — "18 lines in that range" fails, so would "18 gifts". Four always fail: a message confirming things are fine (working is the silent default; the control appearing is the feedback), a figure the reader can't check against anything they know, a warning aimed at someone other than the reader, and how the data got here ("updated by the import", "moves weekly"). What the reader already knows depends on who reads the screen: a practitioner's screen skips their own jargon and process, while a screen a newcomer or outsider reads explains both, because neither the UI nor their job says it for them. Before a sentence, reach for a mark — a count or a state mark — and keep the sentence only where no mark can carry it.
**Applies when:** always, for prose explaining the interface. An empty state, an error, a confirmation or a refusal gets no pass for being one: it keeps what the rest of its screen doesn't say (*A line earns its place against the rest of its screen*, below). An empty state says what to do; a paragraph on what the section is for is the standfirst with fewer rows. Prose survives only for what the UI cannot show: a consequence in a confirm, a refusal, an errand elsewhere. A constraint the reader has to know before acting — a password rule, a date format, an IBAN shape, what happens after a button that has no confirm and no undo — passes the test above: carry it in the control where the control can (a picker, a mask, a counter), and where it can't, write the hint and tie it to the control with `aria-describedby` (WCAG 3.3.2 requires it). Restating the label never passes, and neither does restating what the UI already shows or does: a value drawn as plain text says it can't change, a cropper or the label's sub-text says the image ratio, a placeholder says what goes in, a limit shows itself when the control stops at it, a validation message covers a format, a live preview shows what a value becomes. Cut the line, the tooltip or the prefix, and keep the control that shows it. The one tooltip that stays is a status's reason on a table row: a (!) beside the status (`lists-and-rows.md`, *A status's explanation is a (!) tooltip beside it, never an extra row*).

## A line earns its place against the rest of its screen

**Trigger:** any visible sentence, label or message, whatever kind it is: a confirm, an error, an empty state, a success or status message, a refusal, a notice. Also a heading or a card around a single action.
**Pattern:** read the line beside everything else the reader sees with it (heading, figures, table cells, fields, buttons, step marks), and keep only what nothing else there says. Its kind carries no weight: an error earns its place the same way a caption does. Where only part of the line is new, keep only that part: as UI at the fact it belongs to where a mark or a value can carry it, otherwise as those few words. An illustration, not the rule: a delivery day that moved is the old day struck through beside the new one, with no line saying it moved.
**Default it corrects:** keeping a line because of what it is ("an error has to say something"), and judging it alone, where any true sentence reads as information.
**Why:** the reader takes in the screen whole, so a repeat is the same fact twice and they search the second one for a difference. The source hides it, because the heading and the figure usually sit in another component.
**Applies when:** the text is visible. What the screen doesn't say stays, in as few words as it takes: what happened, what to do next, a consequence. Four things decide what counts as said:
- A heading, a control and its label are what a line is read against, so they stay and the sentence goes. The title of a page, a dialog, a sheet or an email stays too.
- Around a single action, one button with no field, choice, figure or state beside it, the heading, the line and the card, by the words in it, are each read against the button's label and the confirm it opens. Whatever repeats those goes, and with nothing new left the button stands alone, or joins the group it belongs with: a "Change password" button sits with the sign-in details, not under a heading "Password" of its own. A heading that has to be there, as on a marketing page's closing panel, says something new instead. One over several different actions says what they share, so it stays.
- A dialog or sheet is its own screen: the page behind it is covered, so a consequence stated only there is still new.
- A fact isn't said yet when the reader can't see it from the line: carried by colour alone, behind a closed disclosure, a hover or another step, or scrolled out of view (a long form's error summary linking to its fields stays). The confirm a press opens is the exception: nobody acts without reading it, so what the press does is told there and not beside the button. With no confirm, an undo offered after the press does the same; with neither, the line stays.

Text only a screen reader gets, such as a live-region announcement or a visually hidden label, is no visible repeat and stays. A line that was also the announcement, or a control's `aria-describedby` text, still reaches a screen reader whole once it is cut or shortened: the full text stays where it was, visually hidden, unless what is read with it (a heading in the same live region, the dialog's title, the control's label) already says the repeated part. A field's own error is worded by `forms-and-mutations.md` → *A field's error is the predicate its label completes*. A fact moved from words to a visual mark, such as a strike-through, is also given in visually hidden text.

## A fact the interface can show is shown, not written

**Trigger:** a label, subtitle, description or sentence that states what the interface could show: what or who an item is, its order, priority or fallback, its role or membership, or a rule a control could enforce.
**Pattern:** show it with the element that carries it, and cut the words. Identity is the item's own mark (the entry on brand marks, below). Order, priority and fallback are position in an ordered list, reorderable where the reader sets it. Role and membership are a tag. A rule is a control that enforces it: a picker whose range stops at the limit, a mask, a list of only the options this person can pick. Words stay for what no element carries: a status, a time, a name, a consequence.
**Default it corrects:** a name plus a line saying what it is ("Claude / Runs Claude Code"), "Used only when every subscription is out" under a row that a position in the list already ranks, "Preferred by {agent}" where a tag would do, a hint stating a limit a control could hold.
**Why:** a mark or a position is read at a glance and a sentence has to be read; the sentence also drifts from the thing it describes when the order or the role changes. *Explanatory prose enters on request…* holds the test for a line that explains the interface; where the fact is one the interface can carry, this entry applies first and the mark replaces the line; the other entry's test covers what is left.
**Applies when:** the element exists or can be drawn. A state is still the bare status in its own ink (*A status is bare text…*), never a tag: a role or a preference is a tag, "Paid" is a status. A time ("last synced 3 h ago") is a value and stays text, with the state beside it drawn as the status or the control's own on/off. A consequence in a confirm stays a sentence.

## A third-party brand appears as its owner's published mark

**Trigger:** a product, provider or vendor that isn't this product's own — a sign-in button, a payment method, an integration, a provider in a list.
**Pattern:** use the mark the brand's owner published, in the owner's colours, taken from the brand's press or brand page, or from a logo search that returns that asset. The variant a brand publishes for a dark or single-colour ground is still its own mark; one recoloured or desaturated here is not. Where no variant suits the ground, set the unaltered mark on the brand's own light tile. A brand with no published mark is named in text, never given an invented one. This product's own mark is drawn under `brand-marks`.
**Default it corrects:** a redraw, a generic icon set's lookalike recoloured to the palette, a logo washed to grey to sit quietly beside the others.
**Why:** the reader recognises a brand by its mark and colour at a glance; a redraw or a wash is a different mark, and most brands' guidelines forbid it.
**Applies when:** always. A search candidate is the brand's own asset, in its colours, at a size it was published for. A single-colour icon-set vector or a small favicon raster is the lookalike or the wash.

## Copy states what the system guarantees, not the outcome downstream of it

**Trigger:** a line of copy claiming something about a number the product controls only one side of — a fee, a payout, a delivery date, a refund, a rate.
**Pattern:** state the side the rule actually fixes. Where the rule sets what the user is charged, say what they pay; say what someone else receives only where nothing between here and there can change it.
**Default it corrects:** promoting the rule into the outcome the reader cares about — "100% reaches the recipient" from a rule that only sets the sender's fee, so any cost further down the chain makes the sentence false.
**Why:** it's a promise the code cannot keep, and unlike a wrong label it is not wrong *on the screen where it's written* — it fails later, elsewhere, to someone counting the difference. Nothing on this screen can catch it, so the check happens as the line is written or not at all.
**Applies when:** money, time and quantity claims. A claim wholly inside the system's own control — "your changes are saved" — is not this.

## A stored display name sits after a fixed phrase

**Trigger:** attribution copy rendering a name the system stored — "set by", "edited by", an activity row, a byline.
**Pattern:** park the name after a phrase the product owns: `set by {name}`, `removed by {name}`, `worked on by {name}`.
**Default it corrects:** `{name} removed this` at the head of a sentence, or `{name}'s changes` — both assuming the stored string is capitalised and grammatically a person's name.
**Why:** display names are not reliably capitalised (an account seeded from a credentials file stores the lower-cased username), and capitalising one at render is a different bug — it rewrites someone's name. The English possessive fails on a name already ending in *s*, and on anything that is not a person. Neither breaks on the screen where it is written; both break on one user's row, in production.
**Applies when:** the name is user- or system-supplied. A literal the product controls is prose and reads normally.

## A section's status word reads standalone

**Trigger:** a per-section state summary in a settings or setup screen — one word per section, scanned down a column.
**Pattern:** pick words that parse alone — **Configured** / **Incomplete** — and spell the incomplete state the same way in every section. A section that cannot determine its own status reports one page-level failure, said once, in the shape the app already uses for a lost connection.
**Default it corrects:** relative words that only parse while reading the whole ledger top to bottom ("Ready", "Not yet", "None yet"), spelled differently per section — and the incomplete word doubling as the state a failed status fetch falls back to.
**Why:** per-section spellings read as variety to the author and as inconsistency to everyone else. The fallback is the expensive half: telling an operator their working setup is unconfigured sends them to fix something that is not broken, and a status word that can lie about a working system is worth less than no status word.
**Applies when:** several sections report status side by side. A lone status word has no column to be inconsistent with.

## A qualifier on a variable-length label leads it

**Trigger:** a status word attached to a stored name — retired, no longer offered, archived, draft — rendered where the label can be cut: an `<option>`, a cell with `text-overflow: ellipsis`, a chip.
**Pattern:** the qualifier goes first: `No longer offered: <name>`.
**Default it corrects:** `<name> (no longer offered)`, the qualifier trailing the name.
**Why:** truncation cuts the tail, and it cuts the qualifier off exactly the rows where it matters — the long names. A native `<option>` ellipsises at the control's width and the platform decides where; leading, the qualifier survives any cut and the list scans by state.
**Applies when:** the label's length is not the product's to control. A fixed literal never truncates.

## A heading's box is its own line, never a target's floor

**Trigger:** a control set beside a heading — an edit press next to a section title, a close button on a card's title row.
**Pattern:** size the heading's box to its own text; the control beside it takes its hit area from an invisible overlay (a pseudo-element) that hangs past the line; an icon button stays the bare glyph, with no padding, fill or border.
**Default it corrects:** stretching the heading's row to the control's target height, so every heading with a button beside it grows to the target minimum — or trimming the control's target to the line to keep the row tight.
**Why:** the type scale set the heading's line and a target minimum was never a typographic decision; padding the row breaks the vertical rhythm for a sibling's sake, while trimming the control breaks the target. A target that overhangs the line keeps both. The measured size is `accessibility-reviewer`'s.
**Applies when:** the control's target is taller than the heading's line box. Equal heights need nothing.

## An icon is drawn from the icon set, never typed as a character

**Trigger:** a character that stands for a picture or a word, in anything a person reads: a label, a sentence, help text, an error, a table cell, CSS `content`, sample data, an email.
**Pattern:** inside a sentence, write the word: `API keys, under Developers` for a menu path, `Draft to Sent` for a change. Everywhere else, draw the icon from the project's icon library, `aria-hidden` beside words that say the same, and named for what it means where it stands alone, as a check in a table cell does (`Included`, `Paid`). Where nothing is lost without the mark, leave it out. A breadcrumb's separator comes from the library too, or is a plain `/` where there is none. A bulleted list is a real `<ul>`, its bullets the browser's own or icons from the library. A brand's mark is not drawn from the set: *A third-party brand appears as its owner's published mark*, above.
**Default it corrects:** `→`, `->`, `›`, `✓`, `✕`, `•`, `▲`, `★` or an emoji typed into a string, the markup or a stylesheet, or a `+`, `x` or `>` typed as a button's icon. One in the middle of a sentence is the easiest to miss, because nobody thinks of it as an icon.
**Why:** a character draws in whatever font the platform falls back to, so its size, weight and baseline differ per OS, and a screen reader reads it aloud ("rightwards arrow", "crown") or skips it, and the sentence loses its word.
**Search:** over the UI files or frames you wrote,
```sh
perl -CSD -ne 'print "$ARGV:$.: $1\n" while /(.{0,40}(?:[\x{AB}\x{BB}\x{2022}\x{2023}\x{2039}\x{203A}\x{2139}\x{2261}\x{24D8}\x{2190}-\x{21FF}\x{22EE}\x{22EF}\x{2300}-\x{23FF}\x{25A0}-\x{27FF}\x{2900}-\x{297F}\x{2B00}-\x{2BFF}\x{1F000}-\x{1FAFF}]|(?<!-)->|&(?:[lrud]arr|(?:left|right)arrow|check(?:mark)?|cross|bull(?:et)?|starf?|times|[lr]s?aquo|#(?!0*39;|x0*27;)x?[0-9a-f]+);|\\(?:u\{?|x)?(?:2[0-9a-f]{3}|1f[0-9a-f]{3}|d83[c-e]))(?:.{0,40}))/gi; close ARGV if eof' <files>
```
Then read each button, link and short label for a `+`, `x`, `×`, `<`, `>`, `…` or `!` typed as its icon, and each sentence for a menu path joined by `>` or `/`.
**Applies when:** always. Where a neighbouring screen, the mockup or approved copy, a copy deck's strings included, types one, build yours right and name the divergence in your return. In a project with no icon library, write the word, and name the missing library in your return. In an email, write the word, with a hosted image beside it where the design wants the mark: Gmail and Outlook strip inline SVG, and the text version has no images. Where only plain text fits (an `<option>`, a placeholder, a notification, a subject line, an email's text version), write the word. These are text, not icons, and stay typed: punctuation, a hyphen in an empty cell included, note and legal marks, currency and unit signs, maths (`3 × 4`, `+12%`), a masked value (`•••• 4242`), what a person wrote or picked, and the emoji an emoji picker or a reaction bar offers, another system's message quoted as it came, a value to match or copy exactly, a key's symbol in a `<kbd>` included, and what a terminal prints.

## A chevron on a nav item means it opens a menu

**Trigger:** a top-level item in a site or app nav, with or without a dropdown of child links.
**Pattern:** draw a chevron only on an item that opens a menu. Where the item also has a page, the word is a real link to it and the chevron is a separate `<button aria-expanded>` that opens the menu; where it has no page, the whole item is that button.
**Default it corrects:** a chevron on every item for symmetry, or an `<a href>` whose click is `preventDefault`ed to open the menu.
**Why:** a chevron promises a menu, so on a plain link it is a press that does something else. A link that only opens a menu leaves its page unreachable by keyboard and touch, where there is no hover to fall back on.

## One thing takes one mark, from one table

**Trigger:** a second place in the repo that maps the same concept to an icon — a payment rail, a status, a file type, an entity kind — because the view being built needs the mark and the existing map is somewhere less convenient.
**Pattern:** import the one map that already exists and extend it there. Where the existing map is in the wrong place to import, move it and leave nothing behind. One concept resolves to its mark through exactly one lookup in the repo.
**Default it corrects:** a local `const ICONS = { … }` beside the new view, seeded by eye from the same concepts, which is then maintained as if it were the only one.
**Why:** two maps of one concept diverge on the first entry either side adds or changes, and nothing fails while they do: both render. The divergence surfaces as one thing wearing two marks in a single view, at which point picking a winner per entry by hand fixes the symptom and leaves the second map to drift again. Deleting the second map is the only fix that holds.
**Applies when:** the two maps carry the same concept in one medium. A deliberately different mark for a different audience or medium — an operator's dense table against a reader's page, an email that cannot render the set's SVG (*An icon is drawn from the icon set…*, above) — is one map with a variant, or a rendering of the same map, not a second map.

## A value the reader must match exactly stands out in its sentence

A case of `../SKILL.md` → *Different things look different*.

**Trigger:** a sentence holding a value the reader has to match, type or copy character for character, such as a key's name, a code or the word a confirm asks for.
**Pattern:** mark it as `<code>` in place of any quote marks, every time it appears: the design's monospace face, or the platform's (`ui-monospace, monospace`) where it has none, on a quiet tint with no border. A value the reader only reads stays plain, such as a name, an amount, a date or a count. So do an email address, a phone number and a web address, in a confirm too: their shape already sets them apart.
**Default it corrects:** the value in the sentence's own style, or in quote marks that can end up typed. Or every name and number marked, so the one to copy is lost among them.
**Why:** a value that reads as a word gets skipped, capitalised or swapped for something similar, and one wrong character fails or goes to the wrong place.
**Shape:**
```html
<p>Paste the <code translate="no">live</code> key into the plugin.</p>
<!-- code { font-family: var(--font-mono); background: var(--surface-quiet); overflow-wrap: anywhere } -->
```
**Applies when:** the value sits inside a sentence; one with its own row or line is already set apart. The tint has a value in each theme, and an email writes both as literal colours (`react-email` → *Every colour needs a `dark:` class beside it*). Where only plain text fits (a subject line, an `aria-label`, a notification, an `<option>`, an email's text version), the words around the value say what it is: `the key named live`. An email's text version is usually made from its HTML, so word that sentence the same way. A design system that settles inline code in writing wins.

## A figure the reader would not act on is not stated

**Trigger:** a difference, saving, delta or percentage the code can compute because both numbers are on hand — a fee comparison between two methods, a price difference between two plans, time saved.
**Pattern:** state it only where its size could change what the reader does. Below that, say nothing, and let the categorical fact carry the point where there is one ("No fee", "Free", "Same day"). The threshold is the reader's, not the system's: what a donor would act on differs from what a finance operator would.
**Default it corrects:** rendering the computed difference because it exists, so a row announces a six-cent saving in success green beside a decision about where to send money.
**Why:** a number presented as a reason to choose claims it is a reason. One too small to be one tells the reader the product has nothing better to offer, and the ink spent on it — a colour, an arrow, a badge — says the opposite of what the figure says. A categorical fact carries no amount and so makes no such claim.
**Applies when:** a figure offered as a reason to choose. A figure the person asked for, or one an operator reconciles against, is reported at whatever size it is.

## A figure's scope rides in its label

**Trigger:** a value with a caveat or a fixed period — "rolling 12 months", "excludes refunds", a monthly figure from outside the app — shown beside values that follow a toggle or share a card.
**Pattern:** put the scope in the value's own label ("Revenue, rolling 12 mo"). Values that can't follow a period toggle sit in their own labelled row, and only values that sum over the period change when it's toggled.
**Default it corrects:** a sentence under the figures explaining which ones are different, or a period toggle that silently swaps a figure it can't recompute.
**Why:** the label is read with the number every time; a note is read once, if at all, and the number is later quoted without it. A figure that ignores the toggle while its neighbours follow it reads as a figure that changed.
**Applies when:** the reader works with the figure. On a marketing page, a claim's condition goes in a note (`landing-page` → *4. Show it before you say it*).

## A screen whose breadcrumb ends in its own name draws no second heading

**Trigger:** a page heading on a screen with a breadcrumb trail, or on the app's home route.
**Pattern:** let the last crumb (`aria-current="page"`) name the screen and draw no visible heading repeating it; keep the standfirst. Home draws no visible title either. The document still gets its `<h1>` — make the heading visually hidden rather than dropping it.
**Default it corrects:** a trail of Home and Donations, then `Donations` again — an `<h1>` one line below the crumb that already says it, or "Home" or "Dashboard" as the title of the page someone just landed on.
**Why:** the reader has already read the name once; a second copy pushes the content down and teaches the eye to skip the top of the screen. Screen-reader users navigate by heading, so the `<h1>` stays in the markup.

## A target inside a line of text keeps the line its own height

**Trigger:** a link or press inside running text or a label/value line whose target is under the size `accessibility-review` sets (24px is the AA minimum, 44px a recommendation).
**Pattern:** extend the hit area with padding plus an equal negative block margin, so the line box stays the text's height. This is for inline text links; an icon button grows its hit area with an invisible overlay instead. Where two such targets can land on adjacent lines of one wrapped sentence, the sentence's `line-height` is at least the target height. The control and the value it acts on are one `white-space: nowrap` unit.
**Default it corrects:** `min-height: 44px` on the inline control, which pushes its line apart from the rest of the paragraph — or keeping the line tight and letting two targets' hit areas overlap across lines, or a line break that orphans "Change" at the head of the next line.
**Why:** a target taller than its line either breaks the paragraph's rhythm or overlaps its neighbour's target, so a tap lands on the wrong one; an orphaned control reads as belonging to whatever follows it. The measured size is `accessibility-reviewer`'s.
**Shape:**
```css
.inline-press { padding-block: var(--target-pad); margin-block: calc(-1 * var(--target-pad)); }
.press-with-value { white-space: nowrap; }
```

## Centred content is centred in what the person sees

**Trigger:** content placed in the middle of a screen — an empty state, a loader, a sign-in form, a dialog.
**Pattern:** centre it in the visible area, below the top bar and inside the viewport. Then set it optically about 40% from the top.
**Default it corrects:** `top: 50%` or `min-height: 100vh` centring against the whole page, so the content sits low once a top bar takes its height and a phone's browser bars shrink the viewport.
**Why:** the eye reads the visible area as the screen. True centre looks low, and the bar's height or the browser chrome pushes it lower still.
**Applies when:** the content is alone in its area. Content that flows from the top is not centred, and neither is a dialog that can grow while it is open: it hangs from a fixed top, so its top edge holds still.

## A QR code's quiet zone is part of the drawing

**Trigger:** rendering a QR code, and placing anything next to it.
**Pattern:** draw the code with its quiet zone inside a symmetric viewBox and no frame — no border, no ground box, no extra padding. Nothing sits inside the quiet zone, and gaps to neighbours are measured in rendered pixels from the nearest module, not from the element's box.
**Default it corrects:** a bordered or padded card around the code, a caption placed at the box's edge (visually inside the quiet zone), or a viewBox cropped on one side so the space above and below differs.
**Why:** scanners need the quiet zone (ISO/IEC 18004: four modules), and the eye reads it as space too, so a caption the CSS puts at 8px sits much farther from the ink than from what's above it, and proximity groups it with the wrong thing. The zone is symmetric by construction, so unequal space above and below always comes from the viewBox.

## Copy is an icon-only button inside the block it copies

**Trigger:** a copy-to-clipboard control for a message, a code block, an address or a single value.
**Pattern:** for a block, an icon-only button in its top-right corner, inside the block's edge; for one value, an icon-only button directly after it. The same placement on every screen.
**Default it corrects:** a text "Copy" button under the block, and a different spot on each screen, because each screen decided afresh.
**Why:** a button inside the block shows what it copies, and one place becomes a habit.
**Applies when:** always. The press reports its outcome on the button itself (`forms-and-mutations.md`), and its name states the target (`lists-and-rows.md`, per-row labels). The check glyph appears only after `navigator.clipboard.writeText` resolves; a denied or failed write shows no success and leaves the value selectable for a manual copy. The button's name never flips to "Copied"; the outcome goes to the page's status region. A second press cancels the pending reset, a result from an older press is ignored, and the timer is cleared on unmount, so a quick double copy never ends with the icon reset early or stuck on the check.

## What this person can't have is left off their screen

**Trigger:** an option, control, section or instruction this person can't use, whatever rules it out: their region, account type, role, device or settings, or a provider that isn't offered to them. Also a sentence about to say so.
**Pattern:** leave it out, not disabled, and say nothing about it: the screen holds what they can do. Where the device decides, use a capability or a media query, so server and client render alike. Two cases keep a place:
- **They can unlock it,** by an act of their own that this screen can offer or point to, such as finishing a step or changing the plan. It stays, locked, with what unlocks it beside it, in words only where the screen doesn't already show it.
- **They will look for it here,** for a reason you can name. Where a page or message that sent them promised it, or they had it before, one short line where they'd look says it isn't available, and no more. Where it is one of a set drawn whole, such as sizes or a calendar's times, it keeps its place in its unavailable state, with no line. The designer writes the reason in the design notes. "They might wonder" isn't one, and with no reason written the thing and its line go.
**Default it corrects:** a notice that an option isn't offered in the reader's country, with the list of countries where it is; a greyed-out control this person can never enable; a phone's "Save to your phone" drawn on a desktop.
**Why:** a control that can't work breaks its promise at the press, and a notice about it introduces something only to refuse it. Neither leaves the reader anything to do.
**Applies when:** always. A person who presses or opens the thing anyway, from an old link say, has asked for it, so the refusal answers them. Steps of a setup they'll reach are the first case (`ux-principles` → `reference/flow-and-navigation.md` → *A gated setup shows its locked steps and unlocks them from state*). Name each condition in the build spec's render conditions (`references/design-spec.md`).

## A notice stays still, beside the fact it changes

**Trigger:** a short notice a visitor must not miss: a delivery cut-off, changed or holiday hours, a closure.
**Pattern:** text that does not move, placed with the fact it changes (beside the hours, under the order button). Two notices are two lines, both shown; a notice holding separate facts follows `lists-and-rows.md` → *Each fact about an item gets its own place*.
**Default it corrects:** a ticker or a rotating bar that cycles notices on a timer across the top of the page.
**Why:** a rotating notice is gone before it is read, and the one a visitor needed may be the one off screen. A still line placed with its fact is read when the fact is.
**Applies when:** the notice is short and true for everyone. A page-pushing banner's shift is `modern-css` → `reference/layout-shift.md`.

## Links in a footer or a list of links carry no underline

**Trigger:** a footer, a sitemap column or any list made only of links.
**Pattern:** no underline at rest; hover and `:focus-visible` still show one.
**Default it corrects:** the browser's underline on every item, so a column of links reads as noise.
**Why:** a list of links is already read as links; the underline adds a line under each item and nothing to the meaning.
**Applies when:** the links stand alone as a list. A link inside a sentence keeps its non-colour cue (WCAG 1.4.1). A design system that settles link styling in writing wins.

## Only a link is underlined

**Trigger:** a text button, a button in a link variant, a clickable label, or any other action drawn as plain text.
**Pattern:** no underline at rest or on hover; signal hover and `:focus-visible` with colour, a background or the focus ring. An underline is for a real link (`<a href>`) alone.
**Default it corrects:** a component library's link-variant button that underlines on hover, or an action given `text-decoration: underline` so it looks clickable.
**Why:** an underline promises navigation; on an action it hides the difference between going somewhere and doing something.
**Applies when:** always. A link inside a sentence keeps its underline, and a list of links follows the entry above. A design system that settles link and button styling in writing wins.

## A status is bare text in its own ink, never a chip

**Trigger:** drawing a status — paid, sent, skipped, pending — in a row, a detail or the dropdown that sets it.
**Pattern:** the glyph and the word carry the status in its text colour: no border, no background. Each status differs from every other in hue and in glyph. It names the bare status the record holds, never an interpretation of it. The control that holds the status shows the same ink.
**Default it corrects:** a filled pill per status, two statuses in near-identical greys, a status word that claims more than the record knows ("Done" for a handed-off job), and a dropdown that shows its value in the default ink.
**Why:** a chip reads as a selected value inside a control. Statuses alike in hue and glyph merge in a scan. Colour alone fails a colour-blind reader, so the glyph and the word carry it too.
**Applies when:** always. A badge is for a count or a tag, never a status. A section's summary word is the entry *A section's status word reads standalone*, above. A design system that settles status styling in writing wins.
