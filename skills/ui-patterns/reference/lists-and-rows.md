<!-- *A tab set that advances itself*, *A price switch shows the total*, *A total under a filter*, *"Open now"* and *Days that share hours* are technique adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/interactions.md`, `sections.md`, `sections-library.md`, `compose.md` and `subskills/operations/SKILL.md`, MIT © 2026 Leonxlnx. -->
# Lists and rows

## A row helps people choose the right item

**Trigger:** deciding what belongs in each row of a list or table of records.
**Pattern:** keep the facts people use to tell the items apart, compare them or decide which needs attention. Give each row a **View** link to that item's own page nested under the list. Put the remaining details and the actions on that one item there. Give the link an accessible name that identifies the item (*A repeated control names its own row to assistive tech, not on screen*, below).
**Default it corrects:** every available field and action repeated down the list, or a list of names that forces people to open several items to find the right one.
**Why:** people need to recognise the right record before they act on it.
**Check:** compare the two rows easiest to confuse. Can the reader choose without opening either? Hide each field in turn. If the choice, comparison and order of attention stay clear, move it to the item page. Spare room and the cost of building a page carry no weight.
**Applies when:** the list leads to individual records. Keep selection and actions on a group with the list. A table used only to compare figures or a list of fields in a form needs no item pages.

## A repeated control names its own row to assistive tech, not on screen

**Trigger:** a repeated link or button, including View on a list of records.
**Pattern:** keep the visible word constant; give each instance its own accessible name from the row it acts on.
**Default it corrects:** either twelve buttons all announcing "Remove", or a visible label padded out per row ("Remove line 3") that makes the column noisy to read.
**Why:** a screen-reader user hits the button out of context and needs to know which row it drops; a sighted user reads it inside the row and needs no repetition of what the row already says.
**Shape:**
```html
<button aria-label="Remove {row.name}">Remove</button>
```
**Applies when:** any repeated control. Where the row's name is itself rendered adjacent, `aria-labelledby` pointing at both nodes beats duplicating the string.

## A "this is yours" marker resolves by id, server-side

**Trigger:** a row, comment or record rendering differently for the viewer who owns it — a *you* badge, an edit affordance, a highlighted row.
**Pattern:** compare ids on the server and send the boolean down with the row.
**Default it corrects:** comparing the display name snapshotted onto the record at write time against the current viewer's name, in the client.
**Why:** display names collide and they change. Two users sharing one name each see the other's rows as their own, and a rename silently un-owns everything that person wrote before it. The failure is toward silence — nothing throws, the marker simply sits on the wrong row — so it survives every test that lacks two same-named users.
**Applies when:** any per-viewer treatment. A name rendered purely as attribution needs no comparison at all.


## A table wider than the viewport scrolls inside its own frame

**Trigger:** a data table on a phone-width viewport.
**Pattern:** wrap the table in one `overflow-x: auto` frame; one rendering at every width.
**Default it corrects:** a breakpoint that swaps in a second, stacked (card) rendering of the same rows — or a table squeezed to fit because something collapsed its natural minimum.
**Why:** two renderings are two DOMs to keep true, doubling the markup, the a11y surface and every later edit; a scroller keeps the columns readable and the DOM singular. And the squeeze is usually self-inflicted — `overflow-wrap: anywhere` on an ancestor drops min-content to one character, so the table *can* shrink and does — check what destroyed the minimum before reaching for a breakpoint.
**Shape:**
```html
<div style="overflow-x: auto" tabindex="0" role="region" aria-labelledby="invoices-caption">
  <table><caption id="invoices-caption">Invoices</caption>…</table>
</div>
```
The frame scrolls; the page never does. When the table holds no focusable control, the frame takes `tabindex="0"`, `role="region"` and a name from the table's caption or heading so a keyboard user can scroll it; a table with links or buttons gets no `tabindex` on its frame (`accessibility-review`'s *tabindex rules*).

## A per-row boundary is a margin that adds to the grid gap

**Trigger:** a grid or flex list where one row needs more separation than the rest — the space before a total, a break between groups.
**Pattern:** `gap` is uniform by definition, so put the extra on the item as a margin, and make it the value you meant less the gap. Between groups that value is at least twice the gap (`composition` → `reference/layout.md` → *The space around a group is larger than the space inside it*), so the margin is at least the gap again.
**Default it corrects:** reaching for a per-row `row-gap`, or setting the margin to the full intended value and shipping a boundary that is too wide.
**Why:** the margin stacks on the gap rather than replacing it. The result is off by exactly the gap — small enough to read as intentional in review, large enough to break the rhythm every other row keeps.
**Shape:**
```css
.list { display: grid; gap: var(--space-1); }
.list > .group-end { margin-block-end: var(--space-1); } /* gap + margin: twice the gap */
```

## A row's active or open state never changes the label's width

**Trigger:** a nav item, tab, tree row or list row that marks itself current, open or selected.
**Pattern:** carry the state in ink and ground — anything that paints without re-measuring the text. The label's font weight is the same in every state.
**Default it corrects:** `font-weight: 600` on `.active` / `[aria-current]` / `[aria-expanded="true"]`.
**Why:** bold glyphs are wider, so the label re-lays-out as it's pressed — the name shifts under the pointer, a wrapped label changes its line count, and a row of tabs reflows its neighbours. What the ink and ground look like is the token file's; that the state leaves the text's box alone is this entry.
**Applies when:** the state toggles in place. A heading that is always bold never toggles.

## In a clickable row, the name opens the item and the rest of the row does the row's action

**Trigger:** a row that controls the list itself, such as a group header that expands to show its members, and names a related entity with its own page. For a list of individual records, use *A row helps people choose the right item* above, even when the list allows selection.
**Pattern:** the name is a real link to the detail; the rest of the row runs the row action. Two targets, one each.
**Default it corrects:** the whole row as one link to the detail, so the row can't also expand — or the whole row expanding, so the only way to the detail is a separate "View" press.
**Why:** a row that does one thing forces the second into an extra control on every row. The name is where the eye already goes for "open this", and a link there keeps middle-click, copy-link and the screen reader's links list.
**Shape:**
```html
<tr aria-expanded="false" onclick="toggle(event)"><td><a href="/people/42">Ana Ruiz</a></td><td>3 guests</td>…</tr>
```
The row handler returns early when the event came from the link.

## A card that opens one place is a link on its title, stretched over the card

**Trigger:** a card or tile whose whole surface should open its item, with no row action of its own (a card that has one takes the clickable-row entry above).
**Pattern:** the title is the `<a>`; its `::after` covers the card. Any other control in the card sits above that layer.
**Default it corrects:** the whole card wrapped in `<a>`, so the screen reader reads every word as one link name and a button inside it is an interactive nested in an interactive — invalid, and its press also follows the link.
**Why:** the stretched title keeps the link name to the title, keeps text selectable outside it, and lets a nested control work alone.
**Shape:**
```css
.card { position: relative }
.card .title a::after { content: ""; position: absolute; inset: 0 }
.card :is(button, a:not(.title a)) { position: relative; z-index: 1 }
.card:has(.title a:focus-visible) { outline: var(--focus-ring) }
```
The focus ring moves to the card, since the link's own box is just the title.

## A column of figures read down keeps one decimal count

**Trigger:** a table column, ledger or stat list of numbers the reader compares down the column.
**Pattern:** format every row with the same fraction digits (`minimumFractionDigits` = `maximumFractionDigits`), right-aligned with `tabular-nums`.
**Default it corrects:** stripping a trailing zero off one row — `12.5` above `12.25` — from `Number(x.toFixed(2))`, `parseFloat`, or an `Intl.NumberFormat` given only a maximum.
**Why:** the reader compares by aligned digit positions; a row with fewer decimals shifts every digit out of its column and reads as a different magnitude, or as less precise, when it's neither.

## A ledger block is one grid with its rows on subgrid

**Trigger:** a label/value block, ledger, or any set of rows whose columns must line up down the block.
**Pattern:** one grid on the block owns the column tracks; each row is `grid-column: 1 / -1; display: grid; grid-template-columns: subgrid`. The rows are one block, so the `row-gap` is small: `composition` → `reference/layout.md` → *The space around a group is larger than the space inside it* has its limit.
**Default it corrects:** a grid per row with `auto` or `max-content` tracks.
**Why:** a per-row grid sizes its tracks from that row's own contents, so the value column starts wherever each row's longest label ends — aligned in the fixture, out on the first long label.
**Shape:**
```css
.ledger { display: grid; grid-template-columns: minmax(0, max-content) 1fr; column-gap: 16px; }
.ledger.figures { grid-template-columns: minmax(0, max-content) max-content; } /* right-aligned amounts stay beside their labels */
.ledger > .row { grid-column: 1 / -1; display: grid; grid-template-columns: subgrid; }
```

## Room above a sentence-and-figure row moves the row, never the figure

**Trigger:** a receipt or ledger row — a sentence that can wrap, with a figure beside it — that needs more space from a control above it.
**Pattern:** the figure sits on the baseline of the sentence's last line; added space goes on the row, so the pair moves down together.
**Default it corrects:** a `margin-top` or padding on the figure alone, which opens the requested gap and drops the figure off the sentence's baseline.
**Why:** the figure closes the sentence it sits beside; off the baseline it floats between that line and the next row, and the offset is a magic number correct at one wrap count.
**Shape:**
```css
.row { display: flex; align-items: last baseline; margin-block-start: var(--space); }
```
**Applies when:** the figure answers the sentence, as on a receipt. `modern-css` owns whether `last baseline` needs a fallback on this stack.

## Each fact about an item gets its own place

A case of `../SKILL.md` → *Different things look different*.

**Trigger:** a row, card subtitle, header, caption or meta line carrying several facts about one item — location, an ID, a type, a status, a date. Or an error message, a notice or help text holding separate facts: what is wrong, what to do, a code, another system's own words. Both count in shipped UI, a mockup, sample data or a usage note's example.
**Pattern:** cut any fact the screen already shows, then give each one left its own element, spaced by a gap, or its own line or column, in a place that says what it is: a column in a table, a label/value pair in a ledger (`<dl>`), a status as bare text in its own ink (`text-and-icons.md`), a secondary fact on its own line. Space separates facts; a character never does. When a block of text holds separate facts, give each its own line, then set it apart by size, color or typeface, the one the reader needs first leading. Facts are separate when the reader would look for, act on or copy one without the other; sentences that make one point together are one fact. Quote marks and parentheses belong inside one ordinary sentence, not between facts: `Exports land in "Reports" (you can change the folder later).` is one fact with its aside, and `Payment failed (402, "do not honor").` is three. A value the reader must match, type or copy inside an ordinary sentence is marked there (`text-and-icons.md` → *A value the reader must match exactly stands out in its sentence*). A word that names a fact (`Status`, `To`) is drawn as a label — above its control, or in its own ink — never inline in the run of its value. Where the facts truly are one phrase, or only plain text fits (an `<option>`, an `aria-label`, a notification, a one-line toast, a short status beside its control), write the phrase in words ("41 supporters, ends 3 Dec").
**Default it corrects:** `Riverside, CA · EIN 12-3456789 · Active` — facts strung into one line of text with middle dots, or with `•`, `|`, `/`, a dash or commas that don't read as a phrase, typed in the string or drawn between elements by CSS — or an error in one paragraph and one style, `The books are closed for this period. Change the closing date in QuickBooks. QuickBooks said "Account Period Closed" (6210).` — or a `To` set in the same ink as the name after it.
**Why:** the dot hides what each fact is: the reader has to recognise an EIN by its shape, a status by its word, and the order differs row to row. A dot-joined string can't align down a list, sort, truncate one fact without cutting another, or carry a label for assistive tech, which reads it as one run-on sentence. Each fact in its own place is scannable in a column and readable by name. A label drawn like its value can't be told from part of it.
**Shape:**
```html
<dl class="ledger"><dt>Location</dt><dd>Riverside, CA</dd><dt>EIN</dt><dd>12-3456789</dd></dl>
<span class="status">Active</span>
<p class="meta"><span>41 supporters</span><span>Ends 3 Dec</span></p> <!-- .meta { display: flex; flex-wrap: wrap; gap: var(--space) } -->
<!-- the error above, in the repo's own type steps: main size and ink, a step quieter, then small, with the quoted words in monospace -->
<p class="text-main">The books are closed for this period.</p>
<p class="text-secondary">Change the closing date in QuickBooks.</p>
<p class="text-small">QuickBooks error 6210</p>
<p class="text-small mono">Account Period Closed</p>
```
**Search:** `grep -niE '·|•|&(middot|centerdot|bull(et)?);|&#(0*(183|8226)|x0*(b7|2022));|\\(u\{?|x)?0*(b7|2022)'` over the UI lines you wrote finds the dots; read each row and meta line for the other separators and for a fact in parentheses, and each message for facts told apart only by quote marks, parentheses or full stops. Leave a masked value (`•••• 4242`) and maths. A typed bullet that starts a list item is no separator, but it is replaced too (`text-and-icons.md` → *An icon is drawn from the icon set, never typed as a character*).
**Applies when:** always, for facts of different kinds. Where a neighbouring screen, the mockup or approved copy joins them, build yours apart and name the divergence in your return. A breadcrumb's separator carries order, so it stays, in the form the typed-icon entry gives it (`text-and-icons.md` → *An icon is drawn from the icon set, never typed as a character*). Like items take commas ("Tags: a, b, c") or an element each. A page's `<title>` holds no elements, so one `|` may set the page apart from the site. A design system that settles label or message styling in writing wins over how a label or a message's facts are set apart.

## A status's explanation is a (!) tooltip beside it, never an extra row

**Trigger:** a table row whose status needs a reason — a failed payment, a held item, a skipped step.
**Pattern:** a (!) icon button with a tooltip sits beside the status and carries the reason; the tooltip opens on focus and press as well as hover. The table keeps one row per record.
**Default it corrects:** an extra row or sub-line under the record that explains the status, so the table doubles in height and the columns lose their rhythm.
**Why:** the mark tells the reader there is a reason, and the tooltip gives it to the one who asks. The status stays in its own ink (`text-and-icons.md`, *A status is bare text in its own ink, never a chip*); the (!) adds the reason without a second row to scan.
**Applies when:** the reason is short and only some rows have one. The icon button is named for its row (*A repeated control names its own row*, above). A (?) tooltip that explains the interface rather than a row's status is cut (`text-and-icons.md`, *Explanatory prose enters on request, and the request is a defect report*). A design system that settles the mark in writing wins.

## A list people work through opens on what needs them

**Trigger:** a list whose rows change state and wait on the reader in some of those states, such as a review queue.
**Pattern:** open with the rows that wait on this reader, then the other states, finished ones last, newest first inside each. Where the waiting rows have an order of their own (a due date, first come first served), it replaces newest first among them. Sorting by a column still works, and reorders the whole list. The server applies the order before it cuts the list into pages (`sql` → `reference/queries.md` → *Pagination: keyset, not OFFSET* has the query).
**Default it corrects:** newest first over every state, so a row that needs a decision sits under ten finished ones; or the right order applied in the browser to the loaded rows only, so "View more" adds urgent rows below old ones.
**Why:** the reader came to act, and the first rows are the ones they act on. Rows that wait below the fold, or on a page nobody opens, look like no work at all.
**Applies when:** some rows wait on this reader. A list read as a record in time order (a ledger, an activity log) keeps time order, and a list people look things up in (a directory) keeps the order they look by, even where the reader can act on a row.

## A missing name says so

**Trigger:** the name a reader knows a row, card or page by, where a record can lack or withhold one.
**Pattern:** put words in the name's place that say it is missing, in the quiet text color: "No name yet". The words do the name's job, so they open the item where a name would. The accessible names of that link and of the row's controls add a fact this reader may see that tells the rows apart, such as an email address (*A repeated control names its own row*, above).
**Default it corrects:** an empty cell, a lone dash or `null` where the name goes, and a link with nothing in it to press.
**Why:** the reader needs something to identify the row by. With the name's place empty, the row looks broken and the gap says nothing about why.
**Applies when:** the field is the one the row is known by. "Yet" fits a name that can still arrive; for one that never will, say what is true ("Anonymous"). An optional field left blank, such as a phone number, isn't a missing name and gets no such line. A design system that settles the look of missing text in writing wins; the words stay.

## A table's filter is a bare icon button in its column header

**Trigger:** filtering a data table by status, date, assignee or type.
**Pattern:** one table. Each filterable column carries its filter as an icon-only button beside the header label, Excel-style: bare, no fill and no border, so it never outranks the rows, and named for its column to assistive tech.
**Default it corrects:** a filter bar above the table, or one table per status, or a filled, bordered filter button that catches the eye before the data does.
**Why:** a filter beside its column says what it filters with no extra label, and one table keeps count, sort and scroll in one place.
**Applies when:** the filter acts on one column. A search across columns sits above the table. A design system that settles the button's look in writing wins; the placement stays.

## A tab strip is one rounded container with square joins

**Trigger:** a strip of tabs that switch between views of one thing.
**Pattern:** the active tab is tinted; the container is rounded on all its outer corners; the joins between tabs are square, a single rule between tabs and nothing else.
**Default it corrects:** every tab its own rounded pill, so the strip reads as separate buttons with notches at each join.
**Why:** one outer shape reads as one control. The tint carries the state; the weight stays put (*A row's active or open state never changes the label's width*).
**Applies when:** the tabs are views. A choice between two outcomes is two buttons (`forms-and-mutations.md`). A design system that settles the strip's look in writing wins.

## A tab set that advances itself stops for good once the reader picks a tab

**Trigger:** feature tabs or a showcase strip that steps to the next tab on a timer.
**Pattern:** the first press, click or arrow key on a tab ends the timer for the rest of the visit; it never resumes on mouse-out or after a delay.
**Default it corrects:** a timer that only pauses on hover and picks up again, so the panel the reader chose moves away mid-sentence.
**Why:** a reader who picked a tab is reading it; taking the panel away punishes the one act that showed interest.
**Applies when:** the strip advances by itself. Its pause control for moving content is `accessibility-review`'s.

## A price switch shows the total that is charged

**Trigger:** a monthly and yearly toggle beside plan prices.
**Pattern:** beside a monthly figure billed yearly, show the yearly sum the card is charged. A stated saving is computed from the two prices on screen. What every plan includes is said once, above or below the plans, not repeated in each. The switcher's box keeps the height of its tallest state, so a toggle moves nothing below it (`modern-css` → `reference/layout-shift.md`, the carousel row).
**Default it corrects:** "$12/mo" on the yearly side with the $144 charge left to small print, a "Save 20%" badge typed by hand that the prices don't bear out, and a plan list that grows or shrinks when the toggle flips.
**Why:** the charge the reader meets at checkout is the figure they decide on; hiding it reads as a trap once found, and a saving the prices don't bear out is a false claim. A toggle that changes height shifts the page under the pointer.

## A total under a filter is the sum of the filtered rows, rounded once

**Trigger:** a total, average or rate shown above or under a list or table the reader can filter.
**Pattern:** recompute every total and rate from the unrounded figures of every row the filter matches, then round the result once, at display. Where the screen holds only some of those rows, the server does the sum (next entry).
**Default it corrects:** the unfiltered total from the API left beside filtered rows, a rate averaged from per-row percentages, or a sum of values already rounded for display.
**Why:** the reader takes the total as the sum of everything the filter matches; one that doesn't add up makes every figure on the screen suspect. Rounding before summing drifts by a unit per row, and an average of rates weights a row of 3 like a row of 3,000.
**Applies when:** the figure describes the filtered rows. A figure scoped to all records says so in its label (`text-and-icons.md`, *A figure's scope rides in its label*). How a summary words its figures is `ux-copy`'s.

## A count or total covers every record, or it isn't shown

**Trigger:** a count or total on a list, its heading, tabs or filters.
**Pattern:** the server counts every record the figure's label claims, under the filters in force. Show the figure once that answer is in; one still loading or that failed to load says so (`ux-principles` → `reference/states-and-feedback.md` → *An empty collection must say so*). Where the server gives no such figure, leave it out.
**Default it corrects:** the length of the loaded rows shown as the count, for good or until the server answers, so 15 loaded rows with more to come read "All 15".
**Why:** the reader takes a count as the whole, and decides from it that the work is done or the money adds up. A figure that grows when they press "View more" was false when they read it.
**Applies when:** the screen can hold fewer records than exist: pages, "View more", a query with a limit. A screen that loads the whole list at once may count it there. A count of the reader's own selection ("3 selected") is already whole, and a cap that says it is one ("99+") is true.

## "Open now" is computed in the business's time zone

**Trigger:** an open or closed status, a countdown to closing, or today marked in a list of opening hours.
**Pattern:** compute the status from the current time in the business's own time zone (`Intl.DateTimeFormat` with `timeZone`), on the client at view time. A page with no client script (an email, a static export) can't compute it, so it shows the hours alone.
**Default it corrects:** `new Date().getHours()` compared to the hours in the visitor's own zone, or a status baked into a static page at build time.
**Why:** a visitor in another zone, or reading a cached page, is told a closed shop is open, and the status is a fact they travel on.

## Days that share hours print as one range

**Trigger:** opening hours, office hours or a delivery schedule listed by day.
**Pattern:** join consecutive days with the same hours into one line (`Mon-Fri 8:00-18:00`), and give each day that differs its own line. Ranges take a hyphen.
**Default it corrects:** seven rows, five of them identical.
**Why:** the reader looks for today and for the exception; seven near-identical rows hide the one that differs.

## A control sits next to what it acts on, and siblings share one gap

**Trigger:** an action for a group of items (Download all, Select all), or a row of sibling controls — an icon button and a link-out beside a number.
**Pattern:** set the control against the group or value it acts on: beneath the group, or inline with the value it opens. Siblings in one row share a single gap token.
**Default it corrects:** the action parked in a card corner far from its target, and a row whose gaps differ by control — one button tight to its neighbour, the next loose.
**Why:** nearness says what acts on what. Unequal gaps read as unequal relationships.
**Applies when:** always. Which step the gap takes is the token file's.

## A rule between neighbours needs a reason spacing can't give

**Trigger:** sections, rows, fields, label and value pairs or the parts of a card that have to read as separate, or a line already drawn between them.
**Pattern:** what belongs together sits close, groups sit further apart, and nothing is drawn between them. Set both gaps by `composition` → `reference/layout.md` → *The space around a group is larger than the space inside it*. In a list of labels and values, a label stacked over its value sits closer to it than to the next pair. With the value beside its label, the columns line up and the rows stay close, inside the limit that entry sets on one group's rows. Where two things would still read as one with those gaps set, take the next step in *Separate with space first, then a background step, then a border* (same file). A line comes last, and only where you can say which two things it parts.
**Default it corrects:** a hairline between every section, row or pair by reflex, so the page reads as boxes inside boxes; or the hairlines taken out with the gaps left as they were, so the groups run together.
**Why:** the gaps already say what belongs together. Each line is another edge to parse, and equal lines flatten a hierarchy the spacing had already ranked.
**Applies when:** always, even beside screens that draw lines: a line already in the repo is no reason to add another. A line in an approved mockup is built as drawn and reported to the designer. The row rules of a table (columns under headings; a list whose parts only line up isn't one) and a tab strip's joins have a reason of their own. An input's border, a focus ring, a selected state and a card's own outline aren't lines between groups. A design system that asks for the line in writing wins; a component that only draws one hasn't asked for it, so take the line off and set the gaps where you use it, leaving a library's own file as it is.

## A page that lists a collection leads with it; adding opens from one action

**Trigger:** a page whose subject is a collection (members, keys, addresses, projects) and which also lets the person add to it.
**Pattern:** the collection is what the page shows first. Adding is one Add action directly beneath the list, ahead of any pager, and it opens the add step in a dialog; the form is on screen only while the person is adding. An empty collection still leads: its empty state is the page's content, and the one Add action moves into it.
**Default it corrects:** the add form drawn open on the page, in front of or beside the list, so the page opens on a task most visits never start.
**Why:** a page shows what it is for, and a secondary task answers a need only some visits have. An open form spends the first screen and the first tab stops on that task, pushes the list down, and gives a short list and a long one two different pages. One action costs the other visits a single control and shows the form at the moment of use.
**Applies when:** the collection is the page's subject, including a step where the person picks one of the saved items (saved addresses at checkout). A page whose only job is the form (sign-up, a payment form) shows it, and so does a step with an empty collection that cannot continue without one: the form is the empty state there. When one field is the whole item (a tag, a domain, an email address), that field and its Add button may stay inline after the list, since the form is no bigger than the action. What the dialog asks is `forms-and-mutations.md` → *An add step asks only what the item can't exist without*.

## A box is a plain panel

**Trigger:** a panel, card, callout or note, and any reading text — terms, policy, a long explanation.
**Pattern:** a panel is a surface with an even edge: no top, left, right or bottom border strip, accent bar or coloured edge on any side. Reading text sits on the page.
**Default it corrects:** a coloured `border-top`, `border-left`, `border-right` or `border-bottom` (or a logical `border-block-*`/`border-inline-*`, one side of a border recoloured or thicker, or a coloured bar hugging an edge) on a card, KPI panel, callout or note — or the terms boxed in a card because they run long.
**Why:** one coloured edge ranks nothing; on a rounded container its ends also break inside the corner curve, and as a visual move it is decoration that reads as a template. A card around reading text turns a document into a widget.
**Applies when:** always. A state a panel carries goes in its text (`text-and-icons.md` → *A status is bare text in its own ink, never a chip*). On a rounded container (`border-radius > 0`), no design system, neighbouring screen or mockup overrides this (`ui-polish` → *Shadows for elevation, borders for structure*): drop the coloured or one-sided edge, or keep one uniform four-sided border, and name the divergence in your return. A design system that settles a coloured edge in writing wins only on square-cornered (`border-radius: 0`) panels.
