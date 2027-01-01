<!-- the entries from *Order on the page is order in the source* to *Room for translated text* are technique adapted from `jakubkrehel/skills` (main, sha 0a657eaee0c43cbc6ec32ccb92abe9a946c972a6) → `skills/better-layout/`, MIT © 2026 Jakub Krehel.
     Left out: the adaptivity half (`modern-css` → `reference/defensive.md` has it), and the grouping, shared-edge and logical-property recipes this file already holds.
     The container inner-padding and viewport-edge values are adapted from `pbakaus/impeccable` (main, sha ba1ff6f68a9f5ac8b0ef3275214765a0ec41a83f) → its anti-pattern registry, Apache-2.0.
     *The first screen ends on a clean cut* is technique adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → `references/layout-v4.md` and `CHANGELOG.md`, MIT © 2026 Leonxlnx. -->

# Layout

The entries here yield to `composition/SKILL.md` → *A relation the repo's system sets in writing wins*.

## The space around a group is larger than the space inside it

**Default it corrects:** one gap for everything — a `gap` or `space-y` on a parent whose children are themselves groups, so the label sits as close to the previous field as to its own box, and the list reads as a flat run of equals.
**Instances that recur:** a section heading equidistant from the section above and the content below (it belongs to what follows, so more space above than below); list items spaced at the text's own line-height, so a wrapped item reads as two; a meta row where the date sits as close to the next card's title as to its own; a button cluster the same distance from the field above as the buttons are from each other. The compact form case is `ui-patterns` → `reference/forms-and-mutations.md`.
**The inside gap has a limit of its own.** A group whose gaps have all grown still passes a comparison of the gap around it with the gap inside it, yet each of its rows reads alone. The rows of one thing (its facts, its totals, its short notes) are read as one block, so they sit as close as they can while each still reads as a row.
- **The limit:** the distance from the last baseline of one row to the first baseline of the next is at most twice the size of the rows' main text, or of the larger text where the two rows differ. The largest gap is then twice the text size less the line height: 8px for 14px text on 20px lines, 4px on 24px lines. Start at 4px. Padding counts as gap. A total set apart from its lines on purpose is a group of its own.
- **A label stacked over its value** has its own limit, since pairs need twice the gap that is inside one: the space between two pairs is less than one line of the value's text (under 20px on those 20px lines).
- **A row that wraps** still reads apart, because the gap comes on top of its line height and the label or bullet marks where each row starts. With neither, use the whole limit, or set the wrapped lines closer together.
- **The fix** is to close the rows up. Pushing the next group further away leaves this one as spread out as it was.
- **Not measured by it:** rows a person presses or fills in, whose height comes from the press target, so the extra room is inside the row; the rows of a table with column headings (a receipt built from `<table>` tags without them is still measured); paragraphs; and items that each stand alone, such as cards, people, orders in a list or products with a picture. The comparison still holds for all of them, save between two neighbours of one set that each have an edge of their own; where rows without one touch, their padding counts as the gap between them. A row that only holds a small control, such as a copy button beside an ID, is measured: the control's hit area grows as an overlay, not as row height.
**Check:** name the groups first, from what the parts say rather than from the gaps drawn, so a stack of near-even gaps isn't passed as one group; a heading is part of the group it names, so the gap under it counts as inside, never as the gap around what it heads. Then, for each node, measure the smallest gap to a sibling and the largest gap inside it. Sibling gap ≤ internal gap is the defect, horizontal and vertical alike, and under twice it still reads as one run: 8px inside a group wants 16px or more between groups. Two neighbours of one set that each have an edge of their own aren't compared this way: *Groups with an edge of their own sit close together* measures the gap between them. No gap inside a card, panel or other box with an edge of its own, in a set or alone, is compared with one outside it, and its padding counts as inside; the groups inside a card still need twice, unless they are boxes with edges of their own. Write each comparison out with its verdict (`8 inside, 12 around, 1.5×, finding`); gaps listed without one are measured, not checked. Then measure the rows inside each group against the limit, whatever surrounds the group. Three gaps inside a row are never compared with the gap between rows or the gap around the group, and *A row's parts sit within a reading width* measures them: between table cells, between the columns of a ledger or a receipt, and between the side-by-side parts of any other row that is held to the limit or pressed.

## Groups with an edge of their own sit close together

**Default it corrects:** bordered cards set as far apart as groups that only space separates, so every edge is marked twice, by its line and by a wide gap, and the set falls apart into single boxes.
**Rule:** an edge a reader can see already says where a group ends, so the gap between two such groups only shows that they are two boxes. One separator does it, never both, so the wide gap this screen gives groups without an edge isn't carried over to them. Start at 12px, stacked or side by side, or at 16 to 24px once the padding is 24px or more; the **Check** has the limits. The gap can be smaller than any gap inside the cards.
- **What counts as an edge:** a border, a fill one step off the ground or a shadow that can be traced at a glance on the ground it sits on, in dark mode too. One you have to look for, as under about 1.1:1 against that ground, counts as none.
- **Both neighbours have it.** A card beside a loose heading, paragraph or list keeps *The space around a group is larger than the space inside it*, save a side panel beside a headed column of cards (next line). So does a set of cards beside the next set or section: each edge bounds one card, not the set, and the gap between the cards is a gap inside the set.
- **What one set is:** cards and panels next to each other, whatever each one shows, even when one of them is open, current or different in tint. A dashboard's figures and the charts under them are one set. So are a side panel and the cards beside it, such as a filter panel and its results, with or without a heading over those cards. Going down the page, the next set starts at a loose heading, or at a marketing page's next section, such as a closing call-to-action panel with its heading inside. Side by side, columns are a set each where every one has a loose heading, as on a board, unless the columns are panels with an edge of their own.
- **It is no reason to add an edge.** Space stays the first separator (next entry).
- **Not measured by it:** buttons, chips and other controls (*Clearance grows as the controls lose their edges*), though a card that is picked or opened as a whole is still a card; the bubbles of a chat and the events on a calendar; and the parts of one thing, which may touch: joined segments, bare photos in one gallery or mosaic, the panes of an app's window (its sidebar is one), a page's full-width bands.
**Check:** for each kind of card, panel or tile, write the gap to the next one of its set beside the padding (the larger padding, where sides or neighbours differ) with its verdict: `32 between, 16 padding, 16 over, finding`. It passes from 8px, so two borders don't read as one thick line, up to 8px more than the padding: 24px around cards with 16px passes, 32px around cards with 20px doesn't. A tile with no padding, such as a picture with its name laid over it, is measured as if it had 16px. A picture with its caption under it is no tile: the item has no edge of its own, so the space rule measures it. Cards inside these limits whose edge counts as none are a finding too, however far apart their words are: draw the edge clearer, or take it away and space them as groups without one. For a gap too wide or too narrow, change the gap, not the padding.

## Separate with space first, then a background step, then a border

**Default it corrects:** a border on every card, a divider under every row and an outline on the panel holding them — separation drawn three times, so the lines out-shout the content. Or a background change *and* a border on the same edge, when either alone separates.
**Rule:** more space is the cheapest separator and adds no UI. Next, a background one step apart. Next, a shadow on a surface that already differs from the page. A border comes last.
**Check:** every border on the artboard does a job neither spacing nor a background step already does, and no line between neighbours does one that spacing could (`ui-patterns` → `reference/lists-and-rows.md` → *A rule between neighbours needs a reason spacing can't give*, which names the lines that stay). Where two separators stack on one edge, cut one.

## A screen's only card goes

**Default it corrects:** a page's one list, form or sign-in put in a bordered box under its heading out of habit, with no other box on the screen for the edge to set it apart from.
**Rule:** a card's edge tells one group from another. When a screen has one card, the edge tells nothing apart, so it goes, and its content sits straight on the page, held together by its heading, its spacing and a width its content needs. That holds beside content with no box of its own too: a heading or space separates the two (*The space around a group is larger than the space inside it*). Never add a second box to keep the first.
- **A card** is any border, fill or shadow drawn round a group in the page's content or round all of it, the outline of a whole table, list, chart, or group of radios or checkboxes included. Of cards inside cards, only the outer one counts; when it goes, count again.
- **A screen** is what the person has in front of them, for its whole length and at its widest: a page, a tab or step with what stays around it, an email. A surface laid over other content (a dialog, a sheet, a popover, a panel on a map or a photo) is not a card but a screen of its own: a single card inside one goes.
- **Not a card:** the ground of a whole part of the window or page (a sidebar, a top bar, a pane, a full-width band, a column that runs from top to bottom, a marketing page's closing panel), and an edge with a job other than telling groups apart. That edge bounds a control (a button, a field, a drop area, though a card that opens or is picked as a whole is still a card), marks one of several like things where the others have no box (the chosen row, the recommended plan), holds a message to the reader (an error, a warning, a tip, a question a run waits on), or is the shape of a thing shown (a picture, a product mock, a document as it prints, a code block, a widget made to sit on other people's pages). These stay, and don't count as the second card.
- **Judge it at its usual content.** A list drawn as cards keeps them on the day it holds one item, and a dashboard on the day it has one figure to show. With no item yet, the message in their place takes no box.
- **Taking it away** takes the border, fill, shadow and padding together, so the content starts on the same edge as the heading over it. Its width stays (*An element takes the width its content needs*), and its rows are now measured as rows with no edge of their own (*A row's parts sit within a reading width*).
**Check:** write the number of cards on each screen, and name the card where there is one: `1 card, the list of ways to pay, finding`. None passes, and so do two or more.

## A group keeps an edge when its lines go

**Default it corrects:** dividers removed for being too many, with nothing in their place, so the groups lose their edges and the screen reads as lines of text scattered on one ground.
**Rule:** a reader can draw a box around every group by eye. When a line goes, the group's edge comes from a gap around it at least twice the gaps inside it, or from a surface or tint one step off the page, unless that would be the screen's only card (entry above). A heading alone does not bound a group. A group found without an edge gets one of these, not its line back.
**Check:** on the grayscale screenshot, trace each group on the frame; every group's edge is visible, and each traced box matches one group.

## A row's parts sit within a reading width

**Default it corrects:** a list row stretched to the frame, with its name at the left edge and its status, time or account pushed to the right edge, so a part sits closer to the next row's or column's item than to its own.
**Rule:** a row's parts stay together inside a reading width set by their content, whatever the frame's width. A wide frame takes the extra room as a margin, a second column or a side panel, never as gaps inside the row, unless the item is a card with an edge of its own (**Check**). A grid of items with no edge of their own, such as pictures with captions, keeps each item's parts nearer each other than the next item.
**Check:** at the widest artboard, the largest gap inside each row is at most half the gap between rows, and every part sits nearer its own item than any other. Rows held to the limit in *The space around a group is larger than the space inside it*, and rows a person presses, sit too close for either test, so their side-by-side parts have a measure of their own: at most 16px apart, and about 8px from an icon to its words (a ledger or a receipt: below). An item that is itself a card or panel with an edge of its own, on one line or several, pressed or not, takes none of these three, and neither does its title line, with a status, a date, a link or a menu at the far end: the edge holds the parts together, and *An element takes the width its content needs* says what may sit at its far side. The rows of a list, a ledger or a receipt inside a card still take them.
**In a table**, cells in aligned columns under headings are measured by their column instead: the edges line up down the table, and no column is so much wider than its longest value or heading that a value floats alone. A short value in a column sized to a long one is fine, and a column of checkboxes or row actions needs no heading. A list with no headings keeps the rule above, even when its parts line up; in a ledger of labels and values, or a receipt's lines of item, quantity and price (`ui-patterns` → `reference/lists-and-rows.md` → *A ledger block is one grid with its rows on subgrid*), the gap inside a row is measured from the longest label to where the widest value starts, and is no wider than that label (16px is a place to start).

## Indent only for a nested level

**Default it corrects:** a second line set under the text beside an icon or status glyph, a body set in from its heading, a notice's text set in under its warning icon, so the group has two left edges and reads as a level it isn't.
**Rule:** every part of a group starts at the group's left edge. An indent marks a real nested level (a child item, a reply, a subtask) and nothing else. Under an icon, the second line returns to the icon's edge.
**Check:** list each indent on the artboard with the nested level it marks; one with none is the defect.

## A container matches the group it contains

**Default it corrects:** a card drawn around a layout slot rather than a unit of meaning — related items split across two cards, or unrelated ones sharing one because they happened to sit side by side.
**Check:** each surface on the artboard maps to one node of the pass's tree. Text inside a bordered or filled container keeps at least one step of the space ladder from its edge (where the system sets none, 8px minimum, 12–16px as the norm), or the edge collides with the glyphs.

## An element takes the width its content needs

**Default it corrects:** a sign-in form at six grid columns, a settings form stretched across a 1400px canvas, a sidebar sized as a percentage that grows on wide screens and cramps on narrow ones.
**Rule:** give a component a `max-width` and let it shrink only once the viewport is narrower than that; fixed-width sidebars sized to their contents, a fluid main area with its own inner layout. A narrow thing that looks lost in a wide layout is split into columns (the supporting text beside the form), never stretched. Each section sizes to its own content between the page's two side edges (*The page sits on the header's side edges*).
A box with a visible edge ends where its content does, or fills a column no wider than a reading width (a card on a phone, a field in a form). One that runs wider holds part of its content at its far side (its button, a figure, a second column) or, while it is empty, the line that says what goes there. The rows of a list, a ledger or a receipt inside it still keep their parts together. A strip one line tall, such as a notice, can span the page, and so can a marketing page's panel with its text centred, such as a closing call to action, when it is as tall as that text needs. Boxes of one kind, such as plans to compare or a stack of settings panels, share the size the fullest of them needs.
One narrow column on a wide screen suits one thing taken from top to bottom: an article, a sign-in, a form, a feed, a page of settings. Separate groups that don't need each other, a settings page's panels aside, stacked in it past the first screen while the ground beside it is bare, go side by side instead, because the reader scrolls for what the screen had room to show.
**Check:** at the widest artboard, no form, card or text block is wider than its content needs, no narrow column makes the reader scroll past bare ground beside it to reach a separate group, and no element sized in percentages gets *narrower* as the viewport widens past a breakpoint.

## The primary audience's frame is drawn first

**Default it corrects:** a wide layout drawn on a 1440 canvas and squeezed afterwards, so every narrow compromise is a patch.
**Rule:** draw the frame the primary audience uses first — the ~400px frame for a public or consumer surface, the wide one for a desktop-first internal tool or a dense ops dashboard — then move to the other end and change only what felt compromised, before the canvas publishes.

## Density is a decision, and roomy is the default

**Default it corrects:** space added only until nothing looks broken, which leaves every gap at the minimum.
**Rule:** start a step roomier than feels right and take space away — what looks generous on one element reads as enough in a full screen. The room goes around groups that only space keeps apart; cards with an edge of their own stay close (*Groups with an edge of their own sit close together*), and the rows inside a group keep to the limit in *The space around a group is larger than the space inside it*. Pack tight only where the job is seeing many things at once (a dashboard, a table), and say so in the artboard notes.
**Check:** a dense artboard names its reason; any other artboard has room to lose a step before it looks cramped.

## Narrow viewports compress large things faster than small ones

**Default it corrects:** a heading-to-body ratio carried unchanged from desktop, so the phone headline is enormous; or padding defined relative to font size, so a small button looks zoomed out rather than small.
**Rule:** sizes scale independently. Display type steps down further than body type does on a narrow frame; a large control gets disproportionately more padding and a small one disproportionately less.
**Check:** the narrow artboard's display sizes step down further than its body size does.

## A fixed length inside a height-capped container is checked at its shortest height

**Default it corrects:** a floor or band authored against a tall region and spent in a short one — a `min-height` on a flex child in a sheet capped at `80svh`, an edge fade whose depth is a fixed token.
**Rule:** state each fixed length against what it must not swallow, and say what happens when the room isn't there. A floor on a flex child beats `flex: 1`, so the column overflows its cap and the child paints outside the clip, under whatever follows it: gate the floor behind a `min-height` query, or let the child shrink. A fade sized as a constant can cover the whole first row past the fold in a short scrollport, so the row reads unreachable while one drag away: size it against the row, narrow it where a media query already admits the cap, and buy room back before dropping the fade — it's the only cue that more lies past the edge.
**Check:** phone landscape and 200% zoom, where the cap is shortest — 200% zoom makes this a reflow failure, not a landscape edge case.

## The page sits on the header's side edges

**Default it corrects:** a header across the whole window over a page in a narrower container, so the logo sits 16px from the window and the title under it 97px; a header on one side padding and the page on another; a section nudged to one side.
**Rule:** the header, the sections and the footer share two side edges, a left and a right one, equally far from the window's sides. They come from one shared container, with the same side padding and the same maximum width at every width, phone included. The header's background and bottom line can run across the whole window while what is in it stays in the container.
- **What is measured:** the first and the last thing seen in the header, such as the logo and the last button, against the first and the last thing seen in each section. A header with nothing on the right has its right edge as far in as its left one. A card, a floating header or anything else with a drawn box is measured at the box. An icon button, a menu row or a table passes when either its box or what shows in it is on the edge.
- **The widest section between the header and the footer takes all the space between the edges.** Two things don't count: what runs out to the window's side, and a text, a picture or a video alone in its row, which sets its own width. A page stays narrower only when at 1440 nothing that counts is wider than about 800px, such as an article, a sign-in, a receipt, a page of settings or two plans.
- **Every other section, the footer among them, and a page that stays narrower** starts on the left edge or on a line where another section's content starts, or is centred between the edges. One column of text, fields or cards that has less room than its own width, as an article has on a phone, fills the space between the edges. A set of different columns, such as the content beside a form or the columns of a footer, starts on the left edge and is never centred as a whole.
- **Short of an edge on purpose:** text ends where its lines end, centred text also starts where they start, and a grid or a board may end on free places.
- **Out to the window's side on purpose:** a picture or a wall of them, a band of colour, a map, a wide table, a row that scrolls sideways. A title laid over it is placed as if it were a section, and a control may sit anywhere between the two edges. A caption on one picture goes with that picture. A row that scrolls off the right starts on the left edge.
- **Beside a sidebar, or in a window split in two,** each part is measured against the header over it. Where one header runs over all of them, the first part starts on its left edge, the last part ends on its right one, and between two parts each part's own padding is its edge. The points above hold inside each part.
- **No header, only a centred logo, or a short floating bar in the middle:** the sections and the footer still share two edges.
**Check:** at 375, at 1440 and in a window wider than the page's maximum width, write where the header's content and each section's start and end. They are within 3px of each other, or one of the points above covers the difference. Body text keeps the page margin token from the window's side (with none, at least 16px; 12px at 480px and under).

## The first screen ends on a clean cut

**Default it corrects:** a hero sized without checking where the viewport ends, so the next section's heading or button shows half-cut, or the fold slices through a card or a control; a half-cut heading reads as broken.
**Rule:** the first screen's bottom edge falls in a gap, through a picture, or through a peek the design chose; never through a heading, a line of text, a control or a card by accident. On a short phone, the hero's main action is on the first screen, since that action is what the screen is for.
**Check:** at every artboard width, and on a short phone such as 375×667, look at what the bottom edge crosses.

## Empty space is closed by something, or it is a hole

**Default it corrects:** the blank stretches readers name first when a page looks wrong — text in one half of a section and plain ground in the other, a gap between sections stretched to most of a screen, a footer or a lone heading padded to `100vh`, a row of pictures of different heights top-aligned over a hole, a column that starts well below its neighbour or ends well above it, a padded band for one short line, a screen of bare ground while a reveal waits to fire.
**Rule:** bare ground has one of two causes. The first is roominess: the ground sets things apart. All of these count:
- a gap, a page margin or the sides of a reading width
- the ground under a page that has said all it has to
- the rest of a navigation or list pane that runs the window's height
- the places after the last card of an open grid
- the ground under the shorter columns in a set of like ones, such as a board's lanes or a footer's lists of links

The second is a hole: the layout kept a place, such as a column, a band, a box or a picture's height, and too little came to fill it. It happens most often on a page with little content.
Every kept place names what closes it: a picture with the type docked at its edge, a picture at the far side of the band, type large enough to span it, a step in ground tone that holds something, a panel that stays in view while the longer column beside it scrolls, or a line that says what the person can add or open there. A picture counts only while a reader can say what it shows; one dimmed past that is plain ground (`media.md` → *Text over a photo gets its contrast from the image, not the text*). If nothing closes it, move something the page already has into it, make the main element larger, join the band to its neighbour, or drop the place and let the rest take the width. When text takes one half, the other holds the section's picture, a second column, a list or a figure; on 97 recent Awwwards Sites of the Day, about one text section in a hundred leaves half the width empty (taste-skill v2.1's study). A section is sized to its content, and full-screen height belongs only to one that fills the screen. Content is in place on the first paint; an entrance moves what is already there.
**Check:** at the least content each layout can hold and at the most, find the largest bare areas on the screen. Each one sets things apart or has a closer you can point to; one that does neither, and is taller and wider than the page's own gap between sections, is a hole. No gap between sections is taller than about half a screen, and the first frame of every screen shows its words. No section leaves half its width to plain ground on one side of its content, except on a page that is one narrow column (*An element takes the width its content needs*), after the last card of an open grid, or beside a line that says what the person can add or open there.

## A drawn cell holds an item

**Default it corrects:** five choices in a three-column grid whose lines, fill or outline carry on around the sixth place, so the reader sees a choice that is missing or didn't load.
**Rule:** a grid that draws its cells draws one per item. Fill the last row, let the column count follow the number of items, or draw each item's own box so nothing is drawn where there is no item. Stretching the last item is only for one that differs in kind; choices of equal standing stay equal in width, or the wide one reads as recommended. An empty cell stays where being empty tells the reader something: a free slot, a day outside the month, a square on a board. An open grid of cards, with nothing drawn around the places left over, can end on a short row.
**Check:** at every item count the data allows and at every width, each cell marked off by a line, fill or outline holds an item, or tells the reader something by being empty.

## The action that ends a thing comes last on its page

**Default it corrects:** End, Close, Archive or Delete put where there was room: in a column beside the content, in the header with the everyday actions, or above a list that keeps growing.
**Rule:** a page about one thing follows that thing's life, so what a person does to it last comes last: after all its content and its other actions, on a row of its own, at every width and in the source. Only the site's footer, or a bar that stays in place (a phone's tab bar, a dialog's Save row), sits below it. Alone on a wide row, it is no hole.
- **What counts:** an action that finishes or removes the thing the page is about, undo or not. A panel, a sheet or a dialog that shows the whole thing is its page, and a page in tabs has it at the end of the thing's settings tab, or of the last tab where there is none. One that ends a single row, or one part of a page about more (the plan on a billing page), comes last in that row or part.
- **What doesn't:** finishing the work a page exists for (a task done, a ticket solved) is its next step, and stopping a run while the person watches it (an upload, a job, a call) is its control. Each is placed as such.
- **Several endings** sit together, the easiest to take back first.
- **A list above it** comes whole or a page at a time, with a pager or a "Show more". It never loads more by itself as the person scrolls, or the page's end keeps moving away. A page that can't have an end, such as a feed, a chat or an editor, has the action as the last item in its menu.
- **Where ending the thing is the page's whole job**, as on a page to cancel a plan, it is the main action, after what the person has to read or choose first.
**Check:** at 1440, at 375 and in the source, name what sits below and beside the action, inside the page, tab, row, part or menu where the points above put it last. Any other content or action there is the defect; in a table or list row, or a card in a list, only what comes after it is. The site's navigation and footer, a bar that stays in place, another ending and the action's own line of text aren't, nor is the secondary beside it where it is the main action ("Keep plan" beside "Cancel plan").

## Order on the page is order in the source

**Default it corrects:** content moved out of its source sequence for looks (`order`, `row-reverse` or `column-reverse`, grid placement that seats the last element first), so Tab and a screen reader walk one order while the eye reads another.
**Rule:** the visual order is the DOM order. Reorder the markup, not the paint. Where a mockup puts a later element first, the build spec says so and the source follows. A positive `tabindex` is no fix (`accessibility-review`).
**Check:** tab through the page: focus moves in the order the eye reads, with no jump back up.

## More than three secondary actions go into a menu

**Default it corrects:** a toolbar of six equal buttons, each a decision, with the one that matters lost among them.
**Rule:** one primary per view (`hierarchy.md`; beside its secondary, `ui-patterns` → `reference/forms-and-mutations.md` → *A panel holds one primary press, its secondary beside it*). Past three secondary actions, the rest sit behind one menu control, save the one that ends the thing (*The action that ends a thing comes last on its page*); an action that repeats per row follows `ui-patterns` → `reference/lists-and-rows.md`. A view that links deeper beats one that shows everything at the top level.
**Check:** no row of actions on the artboard carries more than three visible secondaries.

## Clearance grows as the controls lose their edges

**Default it corrects:** three borderless icon buttons packed at 4px, so nothing marks where one target ends and the next begins.
**Rule:** where the system sets no density, start at 12px between adjacent bordered or filled controls, 24px between the visible glyphs of borderless text and icon controls (counting each control's own padding), and 24px or more between unrelated groups. A compact layout may go under, so long as hit areas never overlap and the controls stay distinct (`accessibility-review` → `reference/hit-areas.md`; an icon button is the bare glyph, its hit area an invisible overlay).
**Check:** no two borderless glyphs sit closer than the compact floor the design names, and no two overlays collide.

## Hidden content leaves a cue

**Default it corrects:** a row of cards ending exactly at the container edge, which looks complete and is never scrolled; a collapsed section behind a bare "More".
**Rule:** content off-screen or collapsed shows that it exists. A scroller lets the next item peek 16 to 32px past the edge (item width = `100%` + padding − gap − peek, with `scroll-padding` holding the snapped item on the content edge). A disclosure names what it holds: "Show 12 more results", not "More".
**Check:** at every artboard width, each scroller shows a sliver of its next item and each collapsed region names its contents.

## A truncated value has a way back the keyboard can take

**Default it corrects:** a clamped value whose full text lives only in a `title` attribute, which keyboard and touch users never see.
**Rule:** pair the clamp (`typography` → *Truncate with a way back*) with an expand control, a link to a detail view, or a tooltip that also opens on focus. A `title` does not count.
**Check:** the full value is reachable with the keyboard alone.

<!-- Adapted from jakubkrehel/skills at 46f3c57, better-layout, MIT © 2026 Jakub Krehel. -->
## Compared amounts keep their edge

**Rule:** in a narrow list, align amounts to the end of a shared column within the reading width. Move a long status to a separate line before it shifts a figure. Keep data tables scrollable on small screens.
**Check:** expand one status in the middle of the list. Its amount still lines up with the ones above and below it.

## A modal's actions sit outside its scrolling body

**Default it corrects:** a dialog taller than the viewport whose Save scrolls away with the form, or hides behind the on-screen keyboard.
**Rule:** the dialog caps at `max-height: 100dvh`, the body scrolls, and the action row sits outside the scroll area in stable chrome (a footer with safe-area padding). A primary action never sits where resize, zoom or scrolling can clip it. A menu, select list or nav panel caps at the space left on its side of the trigger: `modern-css` → `reference/defensive.md` → *A popup caps at the space it has, and scrolls*.
**Check:** leave enough scroll space above a sticky footer for the last control and its error to clear the footer and the on-screen keyboard. At 200% zoom and phone landscape, the action row stays visible with the body scrolled to either end. In a dialog that shows the whole thing, the action that ends it is the body's last line (*The action that ends a thing comes last on its page*).

## Room for translated text

**Default it corrects:** a layout drawn and tested only on its English strings, where a one-word button label is the riskiest thing on the screen because short strings grow proportionally most in translation.
**Rule:** size text containers by `max-width` and `min-height`, never a fixed width or height, and let rows wrap. Test with pseudo-localisation (accented, padded strings) and one long-string locale such as German; the overflow and `minmax(0, 1fr)` mechanics are `modern-css` → `reference/defensive.md`.
**Check:** with every string padded by about a third, nothing clips, overlaps or pushes the row past the viewport.
