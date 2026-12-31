# Design playbook

Work the way a painter does: **prepare, sketch, paint, detail.** Each stage has its own tools, and a tool stays in its box until its stage. Twelve steps. Each makes one kind of decision and leaves its note in the **design notes**.

`${CLAUDE_PLUGIN_ROOT}` below is the plugin's install dir: the directory above `references/`, when you `Read` this file rather than have it injected.

- **Start a step when the one before it is done.** From step 6 on, *Done when* is read off a picture of the frame, taken at that step; what no still can show, as in step 12, is read off its line in the build spec. A step planned in the notes and drawn later isn't done.
- **Open a step's rules when you reach that step, never a later stage's early.** Colors and corners pull the eye while the groups are still wrong. Read each entry the step names, from its `##` heading to the next one, and skip a "With a …" entry when the screen has no such thing. The rules hold the values; this file holds none.
- **Carry the notes forward, not the rules.** The next step needs what was decided.
- **Going back is normal.** When a later step shows an earlier one is wrong, change it there, then run every step after it again on that frame.

| Short name | File |
|---|---|
| layout, hierarchy, text, media, color, depth, directions | `${CLAUDE_PLUGIN_ROOT}/skills/composition/reference/<name>.md` |
| forms, lists, words, ai | `${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/`: `forms-and-mutations.md`, `lists-and-rows.md`, `text-and-icons.md`, `ai-surfaces.md` |
| flow, choice, errors, labels, states, signifiers | `${CLAUDE_PLUGIN_ROOT}/skills/ux-principles/reference/`: `flow-and-navigation.md`, `choice-and-load.md`, `errors-and-recovery.md`, `language-and-labels.md`, `states-and-feedback.md`, `signifiers-and-affordances.md` |
| handoff, tells | `${CLAUDE_PLUGIN_ROOT}/references/`: `designer-handoff.md`, `ai-tells-design.md` |
| any other name | `${CLAUDE_PLUGIN_ROOT}/skills/<name>/SKILL.md` |

## Prepare: words only

### 1. Purpose

Who is here, what they came for, and what they must see first, second and third on each screen, at each moment: on arriving, partway through, right after the main press, during a wait and at an error. Write each question they come with as they'd ask it, with its answer in one short sentence, today's and the one they want to read when they're done. Write each job in the words they'd use for it ("Saturday's class is off"), not as the rows it changes, and the ones an answer leads to as well, each with the press that starts it. List the real content at its emptiest and its fullest.

- **Note:** the why list, the questions with their answers, the jobs with their first press, and the data range.
- **Done when** each moment on each screen has its first three things in order, and every list and field has its shortest and longest real value.
- **Open:** `designer` → *What and why, before anything*; layout → *The primary audience's frame is drawn first*; `user-research` when nobody knows who the person is.

### 2. Path

Follow the person through the whole task: where they arrive from, each screen, what happens after the last one, how they get back, and what a mistake costs. A job they'd say in one breath gets one way through, from its first press to a screen that shows it is all done, even when it touches many rows; doing it row by row is for changing one row. Before they press, the screen or the confirm says what will happen, to what and until when. Every action that is hard to reverse gets its undo or its confirm here.

- **Note:** the path in one line, `from → screens → what's next`, with the way back, then each job from step 1 with its presses and what it ends on, then each action that changes something and how it is taken back, or its confirm.
- **Done when** people can tell similar records apart in the list or table and follow View to the right item page for details and actions, every screen has a way in, a way out and a next step, every job ends on words on the screen, or, after a confirmed destructive act, on the state it leaves (forms → *A confirmed destructive act reports itself by the state it leaves*), and every action that is hard to reverse has an undo or a confirm.
- **Open:** With a list or table of records, lists → *A row helps people choose the right item*. Then flow → *Every screen states its place in the hierarchy*, *Every screen has a marked way out*, *Terminal screens hand off the next action*, *Back reflects a real, restorable state*; errors → *An irreversible action is confirmed or undoable, never neither*; `ux-copy` → *Undo beats confirmation*. With several steps in one job: states → *A multi-step flow shows the step count and current position*.

### 3. Cut

List what each screen could show or ask for, and keep what steps 1 and 2 need. Rare options wait behind a press. A value the system can work out is never asked for. Step 1's answers and the presses that start its jobs are never cut; past three secondary ones, the rest go in the menu, save the one that ends the thing (step 7).

- **Note:** what was cut, moved behind a press or moved to its own step, and the reason for each thing shown or mentioned that the person can't have or unlock.
- **Done when** taking away any item left would cost the person something on step 1's list, everything steps 1 and 2 need is still there, everything shown is something this person can have or unlock or has its reason in the notes, every line matters to this person at this step, what they must fetch for a later one included, and, the title of a page, dialog, sheet or email aside, no heading, line or card around a single button repeats the button or its confirm.
- **Open:** words → *A line earns its place against the rest of its screen*, *A figure the reader would not act on is not stated*, *Explanatory prose enters on request, and the request is a defect report*, *What this person can't have is left off their screen*; choice → *Advanced and rare options stay hidden until asked for*, *Irreducible complexity is absorbed by the system, not pushed onto the user*; layout → *More than three secondary actions go into a menu*. With a form: forms → *An add step asks only what the item can't exist without*, *A choice of one is not a choice, and draws no chooser*. With a confirm: forms → *A confirm dialog itemises only what the press will touch*. With a list people add to: lists → *A page that lists a collection leads with it; adding opens from one action*.

### 4. Look

Write down how it should feel in two or three words: the owner's own, else the brand's written ones. With neither, a product people trust with money, health or legal matters is serious, and for any other you choose the words from who uses it and what for; either way, say in your return that they are yours and not the owner's. Every later step is held to them.

Then, before the first frame, look at what is already there: the product's own closest screens and parts, how strong products do this same job when the screen is new (for a marketing page, `${CLAUDE_PLUGIN_ROOT}/skills/landing-page/reference/drawing-the-deck.md` → *Start from strong pages of the same kind*), and the look anyone would guess for this kind of product.

- **Note:** the words and whose they are, with what they set for the typeface, corners, section shapes, pictures and wording; what stays from the product, what each reference puts first, and the one thing only this product can show.
- **Done when** the words settle each of those five, every screen named was opened in this run, and the note wouldn't fit a competitor.
- **Open:** `designer` step 1, the product's design system; directions → *A direction is a personality, held consistently*; handoff → *Match the existing app*, *Draw it right* (its entries on references); tells → *Before the first frame*.

## Sketch: in gray, with the real text

Use the system's grays, real words and real data. Color waits for the paint, icons and finish for the detail; a gray box holds an icon's place.

### 5. Show, then say

Pick the form of each item that is left: a picture, a figure, a list, a field, a button. Begin with step 1's first thing at each moment, and find the form a person takes in at a glance; the menu and the frame around it come later. Show what can be shown, with the control people already know for that job. A mark that somebody has to learn first, such as a number, a strike or a color that stands for something, is a code, not a picture: use the word. An old value struck through beside its new one needs no learning. Then write the words that remain, in the person's own terms.

- **Note:** each item and its form, each moment's first thing on top.
- **Done when** a stranger could say each of step 1's answers and point at each job's first press, or at the menu that holds it, from the picture alone (at this step, a quick gray drawing), no sentence repeats what they'd read there anyway, every control matches what it does, every value the person can change is drawn as forms → *A value the user can change is the control that changes it* says, and every label, button and error is its final text.
- **Open:** directions → *Start from a feature, never the shell*; words → *A fact the interface can show is shown, not written*, *A figure's scope rides in its label*; hierarchy → *Displayed data is labelled only where format and context can't label it*; signifiers → *The element must match the behaviour it carries*, *Match the convention rather than inventing one*; labels → *Speak the user's language, not the system's*, *The same concept keeps the same word everywhere*; `ux-copy` → *Labels name what is needed*, *Verb-first buttons*, *Errors say how to fix, next to where it broke*. With a field, a choice or a value people can change: forms → *A value the user can change is the control that changes it*, *A choice of real options is a select whose options carry their own mark*, *A count the person knows is a number field or a select, never a slider*, *Two actions are two buttons, and the done one goes*, and errors → *Make the invalid input unreachable, don't just validate it afterwards*. With rows people press: lists → *In a clickable row, the name opens the item and the rest of the row does the row's action*. With a picture, a product shot or a diagram: media → *A picture shows what its section claims*, *A product mock shows this product, readably*, *A diagram is for connections*, and on a marketing page *The kind of product sets the kind of picture*, *The system behind a screen*, *A symbol comes last*.

**Pick the layout here.** On a new screen, a redesign or an unsettled layout, draw two or three different structures in gray, quickly, on the real data (handoff → *Compare layouts before finishing one*; tells → *Layout*, and for a marketing page *Marketing and showcase pages*). First read each one cold, as somebody who has never seen it: say step 1's answers from the picture, point at where each job starts, and name the parts of the screen and what each holds. One where that has to be worked out isn't the pick, however much it fits on one screen. Then walk step 2's path through each one as step 1's person, in their situation: what they do with their hands and eyes, how many places a whole job sends them to, what moves when they press, what they have to remember. Take the one that fits how they work, and add the best idea from the others. A hole, an empty moment or a crowded row in a quick drawing is work for steps 6 to 9, not a reason to drop a structure.

- **Note:** why the picked one fits the person better, and what it took from the others.

Steps 6 to 9 happen on one gray drawing of the main screen, in the picked layout: draw it, take its picture, and read the picture once per step, in order. Fix what a step finds and take a new picture before the next one. The other screens and states follow the same way, and nothing is painted until they pass.

### 6. Group

Work from the outside in: first the parts of the screen, named by what the person does with each (still to do, done, what it adds up to), then the items in a part, then the facts in an item. Put what belongs together close together, as one block, and leave clearly more space around the block than inside it. Blocks that each have a border or fill of their own need only a small gap between them. A control, its result and its error sit with the thing they act on, and a total sits with the lines it adds up. A loose group is closed up; pushing the groups further apart doesn't fix it.

- **Note:** the groups by name, the screen's parts first, each with the gap inside it, the gap around it and how many times the first goes into the second (between bordered or filled blocks, the gap beside their padding), measured on the picture.
- **Done when** each heading, read alone, is true of every item under it at every moment (an item that a press has finished isn't still under what's left to do), nothing else on the screen sorts the same items a second way, and on the frame, small and gray, you can trace one box around each group, each box matches one group on the list, the cards pass layout → *A screen's only card goes*, and the gaps pass *The space around a group is larger than the space inside it* and *Groups with an edge of their own sit close together* there.
- **Open:** layout → *The space around a group is larger than the space inside it*, *Groups with an edge of their own sit close together*, *Separate with space first, then a background step, then a border*, *A screen's only card goes*, *A group keeps an edge when its lines go*, *Indent only for a nested level*, *A container matches the group it contains*; lists → *A control sits next to what it acts on, and siblings share one gap*, *Each fact about an item gets its own place*. With a field: forms → *A field reads label, hint, control, error*. With anything that can be refused: forms → *An error sits closer to what caused it than to anything else*.

### 7. Rank

Order the groups by step 1, at the moment this frame shows. The action that ends the thing a page is about comes after all of them. Give each group one main item, and the screen at most one main action. The lead stands out because the rest is quieter.

- **Note:** what the picture, small and gray, reads first, second and third, beside step 1's order; the main item of each kind of group and the size or ink step that makes it lead.
- **Done when** the two orders are the same, no main item leads by weight alone, the first screenful shows what still needs the person, and at both widths the action that ends the thing passes layout → *The action that ends a thing comes last on its page*.
- **Open:** hierarchy → *Hierarchy survives grayscale*, *At most one primary action per view; the rest step down*, *Emphasis comes from quieting the competitors*, *A section heading reads as a heading*, *Every group has one main item*; layout → *The action that ends a thing comes last on its page*; forms → *A panel holds one primary press, its secondary beside it*; lists → *A list people work through opens on what needs them*.

### 8. Align and fit

Line the groups up on shared edges, give each part the width its content needs, and close every hole. Do both widths now, 1440 and 375, with targets a thumb can hit.

- **Note:** the shared edges, the widest gap inside a row, and the largest empty area with what closes it, at both widths.
- **Done when** at both widths the page passes layout → *The page sits on the header's side edges*, every other part sits on a shared edge or has a reason not to, and no large empty area is unexplained.
- **Open:** layout → *A row's parts sit within a reading width*, *An element takes the width its content needs*, *Empty space is closed by something, or it is a hole*, *A drawn cell holds an item*, *Narrow viewports compress large things faster than small ones*, *The page sits on the header's side edges*, *Hidden content leaves a cue*; words → *A mark beside a label aligns to the label's first line*; `accessibility-review` → *Minimum hit area*. With a table: lists → *A table wider than the viewport scrolls inside its own frame*. With a dialog or sheet: layout → *A modal's actions sit outside its scrolling body*.

### 9. Stretch

Put the worst real data in while the layout is still cheap to change: empty, one, many, half done, the longest name, zero, missing. Then every state that takes room, beside the thing it is about: loading, saving, saved, failed, right after the main press. Fix the layout, not the data.

- **Note:** each shape in the data range and each state, and the frame that shows it, or "no mockup".
- **Done when** every one is on that list, and steps 6 to 8 pass on each frame's own picture.
- **Open:** states → *An empty collection must say so*, *How much feedback an operation needs scales with how long it takes*; hierarchy → *An empty state is a first screen, drawn as one*; forms → *The control that caused the mutation reports its outcome*, *A toast is for an outcome that lands on a different screen*; lists → *A missing name says so*; layout → *Room for translated text*; `typography` → *Wrap deliberately*, *Truncate with a way back*. With pictures people upload: media → *User-supplied images sit in fixed frames*. With a delete, cancel or remove: forms → *A confirmed destructive act reports itself by the state it leaves*. With an AI answer on the screen: ai → *The wait shows the least indicator that is true*.

## Paint

### 10. Color and type

Set type first, then color, then depth. Values come from the product's own system. Different kinds of things look different, the same kind looks the same everywhere, and color goes where it means something.

- **Note:** each kind of thing and what marks it.
- **Done when** no two kinds could be taken for each other, every use of the accent has a meaning, every other hue, in a drawing too, has a reason you can name, step 7's order still holds on the picture made small and gray, each group's main item still leads by a size or ink step, and the frame couldn't be another product's.
- **Open:** `ui-patterns` → *Different things look different*; hierarchy → *Text emphasis spends a size step and a colour step before weight*, *Colour never carries meaning alone*; color → *A system is ramps, not colors*, *Use a token only in its role*, *One color, one meaning*, *Judge the rendered pair*, and on a marketing page *Section grounds change on purpose*; `typography`, its size, weight and line entries; tells → *Visual*, *Type*. The rest of color, and depth, only where the product has no value yet.

## Detail

### 11. Finish

Now the fine brush: icons, corners, edges, punctuation, optical alignment. Nothing here changes a group, an order or a size set earlier; if it has to, go back to that step.

- **Note:** only what the product's system hadn't already settled.
- **Done when** at full size nothing looks a pixel off, every icon comes from the set, no typed character stands in for an icon or a word, no rounded container carries a one-sided or edge-colored border, and every corner fits the one around it.
- **Open:** `ui-polish`, its entries on what the frame draws (always *Shadows for elevation, borders for structure* on rounded containers); lists → *A box is a plain panel*; `typography` → *Natural case, typographic punctuation*, *Tabular numbers on changing values*; tells → *Labels and marks*; words → *An icon is drawn from the icon set, never typed as a character*, on every frame, its sentences included. With an error in a form: forms → *An error message on a form takes no icon*. With another company's name: words → *A third-party brand appears as its owner's published mark*.

### 12. Respond

Go through each thing a person can press, open, change or wait for, and decide how it answers: focused, pressed, chosen, busy, and how it moves between the states step 9 drew. Then add a micro-interaction only where it answers one of these: did it hear me, what changed, where did it come from or go? What people do many times a day stays still.

- **Note:** one line for each thing that responds; for each that moves, the question it answers and its values.
- **Done when** every action has a visible answer, it all works from a keyboard, every movement answers a question, and each change still shows with motion off.
- **Open:** signifiers → *A control's state must be visible on the control*; `accessibility-review` → *Visible focus rings*, *Full keyboard support*; handoff → *Motion*. With a form: forms → *A form's first validation pass is its submit; the correction pass is on change*, *A failed submit moves focus to the first invalid field*. With a dialog: `accessibility-review` → *Trap and restore focus*.

## Foul check

Look at each finished frame small and gray, then at full size, as somebody who has never seen it, and answer every row of this table for it. A miss is redone from the step that owns it, never listed as a known issue.

| What you see | Go back to |
|---|---|
| Records you have to open to tell apart, a missing item page, a dead end, a job done row by row or with nothing that shows it's done, or an ask before the person knows why | 2 |
| Too much on the screen, a field nobody needs, something this person can't have or unlock with no reason in the notes, a line that matters only at a later step, or a card or heading that only repeats its one button | 3 |
| Ignores the screens around it, or could be any other product | 4 |
| A lot to read, a mark you have to work out, a job with no obvious start, a value drawn as text where they came to check or change it, or a control that doesn't fit its job | 5 |
| Rows spaced out like separate things, groups almost as close as their own parts, bordered cards set far apart, a card with no other on its screen, items sorted two ways at once, or an error away from its button | 6 |
| Everything equally loud, a title only bolder than what's under it, the wrong thing read first, or the action that ends the thing above or beside its content | 7 |
| Holes, ragged edges, a cramped phone | 8 |
| Breaks on a long name or an empty list, or a message with nowhere to go | 9 |
| Two things that could be confused | 10 |
| An icon, corner or edge that looks slightly off, a one-sided or edge-colored border on a rounded container, or a typed character standing in for an icon or a word | 11 |
| A press with no answer, or movement nobody can explain | 12 |

**Done when** every frame has been through the table and nothing sends you back.

## Other work

- **Redesign of a live marketing page.** Steps 1 to 3 start from the live page: keep its sections and their order unless the task asks for a new structure, and count its words. Any other change of order is a suggestion for the owner, not a change. Unless its look is already settled, its owner picks one before the whole page is drawn (handoff → *Compare looks before drawing a whole marketing page*).
- **Small change.** Enter at the step the change belongs to, then run every step after it on the whole screen. A new field enters at 3; a color enters at 10.
- **Marketing page.** `landing-page` gives steps 1, 3, 5 and 7 their content: the argument and the visitor, the length, the proof and what shows it, and how loud each section is. Before any art is drawn, settle who makes it (`${CLAUDE_PLUGIN_ROOT}/skills/landing-page/reference/drawing-the-deck.md` → *Who makes the graphics*). A question the deck leaves out is not one of step 1's answers here. All twelve steps are still walked, the layout pick in step 5 included, and the first run on a new page ends at two looks (handoff → *Compare looks before drawing a whole marketing page*).
- **No design system yet.** Settle the look before step 10 (directions, color, depth, `design-system`), and the logo with `brand-marks`. Compare looks on one real screen that has passed step 9.
- **Email.** The same steps, read on the rendered picture. Step 12 is mostly links and buttons.
