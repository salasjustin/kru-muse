<!-- the *one input focuses it on desktop only* and *idempotency key* entries are technique adapted from `vercel-labs/web-interface-guidelines` (main, sha 434b7f91364665f2f733b310ec54809bf8f37937) → `README.md`, MIT © 2025 Vercel Labs. -->
<!-- the stacked labels that hold the control's width are technique adapted from `jakubkrehel/make-interfaces-feel-better` (main, sha 2a1d3affe5ba207b68e084feef52b3254e9f7485) → `feedback.md`, MIT © 2026 Jakub Krehel. -->
<!-- *A count the person knows is a number field* and *A sticky action bar on a phone* are technique adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/interactions.md`, `sections.md` and `system.md`, MIT © 2026 Leonxlnx. -->
# Forms and mutations

Every entry here is the behavior the stack has to produce; the API that produces it lives in the framework seat's own prompt.

## A form's first validation pass is its submit; the correction pass is on change

**Trigger:** any form with validation — sign-up, settings, an inline edit with more than one field.
**Pattern:** three steps in order. An untouched form marks nothing. **Submit** runs the first pass and marks what failed. A field already marked invalid then re-checks **on change**, clearing the moment its value is good.
**Default it corrects:** wiring the whole form to change- or blur-time validation, so a field goes red while the user is still typing it, or the instant they tab out of one they meant to come back to.
**Why:** before submit the interface has no evidence the user is finished — an email is invalid for every keystroke but the last, and a blur fires on a field they intended to return to, so the error is a complaint about an unfinished thought. After submit that inverts: they've been told what's wrong and are now fixing it, and making them press the button again to learn whether the fix took is asking them to re-ask a question they can already see the answer to. Errors that fire early get tuned out; errors that clear late feel unresponsive.
**Shape:** track validity per field rather than one form-wide flag — a field renders its error once it has been submitted-and-failed, and re-runs its check on every change from then on.
**Applies when:** the field's rule is invisible until the value is complete. A field that teaches its rule as you type — password strength, live username availability — validates on change by design. A validation library's submit-then-revalidate mode is the usual mechanism; this is the ladder it has to produce.

## A failed submit moves focus to the first invalid field

**Trigger:** the failure branch of a submit — client-side or after a server round trip.
**Pattern:** on failure, move focus to the first control the pass marked invalid — the control on screen for that decision, so where a tray of shortcuts gave way to a free-entry box, the box.
**Default it corrects:** re-rendering the form with its errors painted in and leaving focus where it was — on the submit button, or reset to the top of the document by the round trip — or moving it to the hidden control behind the one the operator can see.
**Why:** the first invalid field is often several screens above the button that was just pressed, so from where the user is standing the page looks unchanged and the submit looks broken. One focus move does three jobs at once: it scrolls the field into view, it announces the error to a screen reader, and it puts the caret in the control that has to be edited. A summary at the top of the form supplements this; it doesn't replace it, because a summary still leaves the user to find the field.
**Applies when:** every validated form, unless the first error is reported at the button (*An error sits closer to what caused it than to anything else*, below), where focus stays. On a server round trip the error map comes back with the render, and the focus move is the component's to make.

## A screen whose job is one input focuses it on desktop only

**Trigger:** a screen built around a single field — search, a one-field create, a command palette.
**Pattern:** autofocus that field when the pointer is fine (`matchMedia('(pointer: fine)')`); on touch, leave focus alone. A form that is one part of a larger page never autofocuses.
**Default it corrects:** `autofocus` everywhere, which on a phone opens the keyboard and shifts the layout before the reader has seen the screen; or no focus on desktop, where the reader must click into the only thing the screen is for.
**Why:** on desktop the focused field saves a click and costs nothing; on touch the keyboard covers half the screen the reader came to look at.
**Applies when:** the screen has one obvious first input. A dialog's initial focus is `accessibility-review`'s (*Focus trapping and restoration*).

## A create or pay submit carries an idempotency key

**Trigger:** a form whose submit creates something or moves money.
**Pattern:** generate one idempotency key when the form instance mounts, send it with the submit, and reuse it on every retry of that instance; the server answers a repeat with the first result.
**Default it corrects:** relying on the held button alone, so a double press before the hold lands, a "Try again" after a timeout that had in fact succeeded, or a resent request writes twice.
**Why:** the client can't know whether a timed-out request reached the server; only a key the server recognises makes the retry safe.
**Applies when:** the write is not naturally idempotent. The server side is `api-design` → `reference/writes.md`.

## The control that caused the mutation reports its outcome

**Trigger:** a submit button, a per-row Save, a toggle that writes, a load-more button, an inline action — anything the user presses that then succeeds or fails, including one that only adds rows to the page.
**Pattern:** the control carries its own state in place — `Save` → `Saving…` → `Saved` — and settles back after the moment passes. A failure is reported the same way: in the control's own spot and at its size, in a few quiet words (`You're offline`). After a short pause the spot turns back into the control, now labelled `Try again`.
**Default it corrects:** firing a toast for something the user is already looking at, so the confirmation appears in a corner while their eye is on the button they just pressed — and holding the press back with `disabled`, which drops focus off the button the operator is standing on. Also a banner or an alert icon added for any failure, and a second line added for one that the same press may fix and whose words fit the control, so one failed press draws a panel larger than the control.
**Why:** the eye is already on the control; feedback anywhere else is a second thing to find, and a corner toast is the one region reliably tuned out. Reporting at the origin also makes the outcome unambiguous when several rows each have their own Save.
**Shape:**
```html
<button aria-disabled={pending} aria-busy={pending} onClick={e => { if (pending) e.preventDefault(); }}>
  {pending ? 'Saving…' : saved ? 'Saved' : 'Save'}
</button>
```
The held state is `aria-disabled` and the handler ignores the press. `disabled` blurs the button, so focus lands on `<body>` and the label change the button just made is announced to nobody.

Swapping the text changes the button's width, which pulls a neighbour such as Cancel out from under the pointer. Stack every label in one grid cell so the widest one, at its longest translation, sets the width, and hide the inactive ones:
```html
<button class="stack">            <!-- display: inline-grid; place-items: center -->
  <span>Save</span>               <!-- every span: grid-area: 1 / 1 -->
  <span class="off">Saving…</span> <!-- an inactive label: visibility: hidden -->
  <span class="off">Saved</span>
  <span class="off">Try again</span>
</button>
```
`visibility: hidden` takes the inactive labels out of the accessible name, so only the current one is read. Let the label wrap only in a button with a row to itself. A failure message too long for the control's spot goes on a line of its own against the button (*An error sits closer to what caused it than to anything else*, below).
**Applies when:** the outcome lands on the screen the control is on. Cross-screen outcomes are the next entry. A failure that needs the person to do something else (fix a field, sign in again) goes where *An error sits closer to what caused it than to anything else* (below) puts it, not in the button's label; the in-place failure above is for a retry of the same press that the person has a reason to make, such as after going offline. A failure the person didn't cause and can't fix, such as a page of results that fails because pagination is broken, gets no UI: the control goes away, what already loaded stays, and the failure goes to the repo's error reporting. Neither this failure nor the in-place retry gets a mockup: the build spec carries a build note that hides the control for the first, and lists the control's state for the second. Where the repo's design system settles error appearance in writing, it wins on looks; this entry decides behavior, and the one on where an error sits decides placement.

## A toast is for an outcome that lands on a different screen

**Trigger:** a mutation that redirects — create-then-go-to-detail, delete-then-return-to-list.
**Pattern:** carry the outcome as a **one-shot flash** — set server-side on the redirect, consumed by the first render that reads it — and show it as a toast on arrival, put where assistive tech will meet it: focus moves to the outcome, or the text is written into a live region that was mounted empty.
**Default it corrects:** a persistent banner on the destination that stays until dismissed, or the message stuffed into a query parameter so the URL carries it — and a `role="status"` region that mounts on the destination already holding the message.
**Why:** on the destination there is no originating control left to report at, so a toast is the only thing that ties the message to the action. It has to be one-shot because the message describes a moment: a query param survives a refresh, a bookmark, a share and a back-navigation, and reappears long after the thing it described is gone. A banner has the same problem in a shape that also takes layout space. A live region announces what changes inside it after it mounts; one that arrives with the text already in it is announced by nobody, and the scroll reset the navigation performs is not a focus move.
**Shape:** set the flash server-side on the redirect, read and clear it on the next render — a cookie cleared on read, or the framework's session flash. Render the status region on every screen, empty, and write the flash into it — or move focus to the outcome itself.
**Applies when:** the outcome genuinely lands elsewhere. Same-screen is the previous entry. An error that blocks the operation is neither: it goes where *An error sits closer to what caused it than to anything else* (below) puts it.

## A live region stays rendered while it is empty

**Trigger:** a `role="status"` / `role="alert"` region kept mounted so a later message is announced — a save result, a flash, a count that updates.
**Pattern:** mounted **and rendered**: the empty region takes no visual room of its own, but nothing hides it.
**Default it corrects:** `empty:hidden`, `hidden`, or a conditional `display:none` on the region — mounted, so "keep it mounted" reads as satisfied.
**Why:** a hidden node is out of the accessibility tree, so the first message arrives as a node appearing rather than a region changing, and a screen reader may announce nothing. The comment above such a region usually says "stays mounted", which is how the half-applied rule spreads to the next component.
**Shape:** `<p role="status">{message}</p>` — the same element empty and full; no class or attribute that hides it when empty.

## A save that returns to the same screen doesn't move the scroll position

**Trigger:** a mutation that re-renders the current screen — a settings save, an inline edit, a row action on a long list.
**Pattern:** re-render in place rather than navigating; where a navigation is unavoidable, opt out of the scroll reset explicitly.
**Default it corrects:** navigating to the same URL to refresh the data, which most routers treat as a fresh navigation and scroll to the top.
**Why:** the operator is looking at the control they pressed, usually somewhere down a long form. Jumping to the top loses their place and reads as a failure — they can't see the thing they just changed, so they check it again. Only an outcome landing on a *different* screen earns the trip to the top.
**Applies when:** the current screen persists — this is the rule the component's callbacks have to leave room for.

## A form seeded from stored values shows the saved values after a same-screen save

**Trigger:** a settings or edit form whose fields start from server data and whose submit re-renders the same screen.
**Pattern:** leave the form alone when the answer lands; the fresh read re-seeds it.
**Default it corrects:** `form.reset()` in the submit-complete effect, to "clear the dirty state" once the save is acknowledged.
**Why:** reset restores each uncontrolled input to its mount-time default, the value from *before* the write. The answer arrives before the fresh read does, so the operator watches their edit disappear and the boxes hold the old data until something remounts them.
**Shape:** key the form on the stored record's version (or the loader's data) so a fresh read remounts it seeded with what was saved; the dirty comparison runs against that seed.
**Applies when:** inputs are seeded rather than blank. A create form that submits and stays is the opposite case — there the reset is the point.

## A confirmation step held in the URL keeps the operator where the trigger was

**Trigger:** a destructive action that confirms through URL state — `?confirm=<id>`, a `/confirm` child route — rather than a dialog.
**Pattern:** the confirm state appears without moving the operator: the page keeps its scroll position and focus stays on the trigger where it survives the change. Where the confirm panel replaces the trigger's element in place, focus moves to the panel as a named group — `role="group"`, `aria-label`, `tabIndex={-1}` — keyed to the state *changing* rather than to the URL, so a pasted link renders the panel without stealing focus; the link in and the link out both opt out of the scroll reset.
**Default it corrects:** reaching the confirm state through an ordinary navigation, so whatever the stack does on a route change happens — scroll to the top, focus reset to the document — while the control the operator now has to press is back down where they were. Or the panel swapped in over the trigger with nothing done, so focus falls to `<body>` because the element that held it is gone.
**Why:** the confirm step exists to make the operator look before they act, and it just moved the thing to look at off screen. They pressed a control at the foot of a long list and the page appears to have jumped somewhere unrelated; the confirm becomes something to hunt for, which is the opposite of a deliberate second press.
**Applies when:** the confirm state renders on the same screen. One that genuinely lands on a different screen is a navigation and resets normally — and where the stack resets nothing on a same-route change, there is nothing to do: the rule is the operator's position, not the opt-out.

## A confirm dialog itemises only what the press will touch

**Trigger:** a save that commits several fields at once, at least one of them destructive or irreversible.
**Pattern:** list one ledger row per *changed* field — the field as its label, the act against the operator's own values as its value (`Password` → `Removed`, `Mail host` → `Replaced`; `lists-and-rows.md` → *Each fact about an item gets its own place*). Focus lands on the dismiss control.
**Default it corrects:** a generic "Are you sure?" over a paragraph of consequences written above the form in the abstract, and a dialog that opens with focus on the control that commits.
**Why:** this is the trade that lets the page carry no prose — the explanation is relocated to the one moment it changes a decision, stated against real values rather than in general. An untouched field listed anyway dilutes the three lines that matter. And focus on the committing control hands the operator the answer before the question, which is worse than no dialog.
**Applies when:** the press is hard to walk back. A save with no destructive branch reports at its control instead — and inside a dialog that has earned its place, a change with no way to hurt is still left off the list: the itemisation is what the press will **cost**, so a safe act padded in spends the read on a line to ignore and makes the destructive ones harder to count.

## A confirmed destructive act reports itself by the state it leaves

**Trigger:** the success branch of an act that passed a confirm — delete an account, revoke a key, purge a workspace.
**Pattern:** land the operator in the state the act produced — the list without the row, the signed-out door, the blank page a browser leaves where the last step asks to close a tab it isn't allowed to — and let that be the report.
**Default it corrects:** a success screen or a toast after the confirm — *Your account has been deleted* — on the rule that every mutation reports its outcome.
**Why:** the confirm itemised the consequence against real values and the operator pressed through it, so the restatement is a second read with no decision under it and a dismiss press where nothing is left to do. It also competes with the evidence: a sentence asserting success gets read instead of the state, so a partial failure — session ended, rows still there — reads as done because the page said so. A state can't be wrong about itself.
**Applies when:** the act leaves a state the operator lands in. One that leaves no trace — a queued deletion, a revoke whose effect is elsewhere — has something to report, and reports it at the control.

## An explanation goes on screen; `aria-describedby` points the control at it

**Trigger:** a control whose effect isn't obvious from its label — a toggle that changes what other people can see, a checkbox with a consequence, a destructive action with no confirm and no undo.
**Pattern:** render the consequence as visible text near the control, give it an `id`, and point the control at it with `aria-describedby`.
**Default it corrects:** writing the explanation into the control's `aria-label` (or `title`), so the only person who gets it is the one using a screen reader.
**Why:** an accessible name is a name, not a place to put content — nothing paints it, so the sighted user infers the consequence from a bare toggle. Worse, it *replaces* the visible label rather than adding to it, so the string that was supposed to explain more explains less.
**Shape:**
```html
<input id="vis" type="checkbox" aria-describedby="vis-note">
<p id="vis-note">Anyone with the link can view this.</p>
```
**Applies when:** the string is a description. A genuinely icon-only control still needs `aria-label` for its *name*.

## A stateful control sits inside its own `<label>`

**Trigger:** a checkbox, radio or switch with visible text beside it.
**Pattern:** wrap the control and its text in one `<label>`, so the visible string *is* the accessible name.
**Default it corrects:** an `aria-label` on the input plus a separate `<span>` of visible text — two strings kept in step by hand, which drift the first time one is reworded.
**Why:** label-in-name (WCAG 2.5.3) requires the accessible name to contain the visible text, so a voice user can say what they can see. Wrapping makes that structural rather than a promise: there is only one string, so it can't drift.
**Shape:**
```html
<label><input type="checkbox" name="public"> Make this public</label>
```
**Applies when:** the text sits beside the control. A label placed elsewhere in the layout uses `<label for>` — same one-string rule, different mechanism.

## A field's own content states whether a value is stored

**Trigger:** a settings field holding a secret or a connection value — a key, a host, a sender address — that may or may not already be set.
**Pattern:** one label, one box. Empty means nothing is stored; seeded with a mask means something is, and focusing it clears it to retype. Semantics stay blunt — change it and it changes, empty it and it is deleted.
**Default it corrects:** a status row above the input ("Not set" / "Configured"), a second label, or a Remove checkbox beside the field — plus a snap-back on blur that refills an emptied box.
**Why:** the status row is a second representation of one fact, and the day it disagrees with the box the operator has no way to tell which is right. The snap-back is the costlier half: it makes deletion the one intent the form cannot express, so the operator retypes a value they meant to remove.
**Applies when:** the stored value is a scalar the field can seed. A list, or a value the server declines to echo, carries its own state; this is the single-slot case.

## A value the user can change is the control that changes it

**Trigger:** a displayed value the person can change: one on its own, such as a date, a plan or an assignee, or a group, such as a profile, an address or details read from a document they uploaded.
**Pattern:** render the value as the control itself, already holding it: the date opens the picker, the assignee opens the menu, the name sits in its text field. A group the person comes to check or change is a form of prefilled controls from the start, with one save. A lone value and any controls it carries stay on one line, and its empty state is the same control reading as a prompt ("Pick a date").
**Default it corrects:** the value as static text with a *Change date* button beside it, or wrapping the button onto its own line, with the empty state drawn as a different element. In a group, a pencil on every line of text, or one *Edit* that swaps the lines for fields.
**Why:** a value and a button that edits it are two things to scan for one fact, and the reader has to work out that they're linked; the button's label restates the value's name. A separate empty-state element means the control moves or changes shape the moment a value lands.
**Applies when:** what the person comes to the screen for decides it. Where they come to check or change the values, the values are controls. Where they mostly read, a group stays text with one press that opens its form: *Edit* on an item's own page behind a list (`lists-and-rows.md` → *A row helps people choose the right item*), or the link back to its step in a last review of answers they gave on earlier steps. A lone value they change often there, such as a status, is still its control. A value whose change needs a confirm or a check of its own, such as a sign-in email that has to be verified, stays text with a trigger. A value this person can't change is plain text with no trigger.

## A decoration inside a control is contained by the control, not by its own position

**Trigger:** a control carrying a painted layer behind its text — a fill that tracks progress, a hover wash, a pressed ground.
**Pattern:** give the label its own `position: relative` so it stacks above the decoration, and `overflow: hidden` to the control so the decoration is clipped to its shape.
**Default it corrects:** absolutely positioning the decoration inside the control and leaving the text static — which paints the decoration over the words, and runs it past the control's rounded corners.
**Why:** a positioned element outranks static siblings in paint order whatever the source order, so the text loses without a stacking claim of its own; and a `border-radius` clips only what its element owns an overflow rule for. Both read correct at rest and surface only once the decoration has extent, which is the state a screenshot of the default rarely catches.
**Shape:**
```css
.control { position: relative; overflow: hidden; border-radius: var(--radius-2); }
.control > .fill  { position: absolute; inset: 0 auto 0 0; }
.control > .label { position: relative; }
```

## A control that repairs one of a rung's reasons needs its own condition

**Trigger:** one derived state — `disabled`, `locked`, `pending` — closing both a submit button and the field beside it.
**Pattern:** before a control reads a shared rung, ask whether *this* control is where one of that rung's reasons gets fixed. Where it is, give it the subset of reasons it cannot repair.
**Default it corrects:** deriving the text box's `disabled` from the same expression as its button's, once a second reason — nothing entered yet — joins the first on that rung.
**Why:** the box is closed in exactly the state the operator would type their way out of, so the one input that clears the condition is the one the condition removed. Nothing throws and both controls are correct read alone; the deadlock exists only in the empty state, which is the state nobody opens twice.
**Applies when:** a rung gains a reason. A rung shared by controls that all merely observe it stays shared.

## A control closes over its own request and reopens over its own answer

**Trigger:** a box or button whose `disabled` reads a page-wide pending flag — "the app is writing".
**Pattern:** close a control while its own request is in flight and while another press writes; reopen it on the render its answer lands in. Derive `disabled` from the control's own request phase, never the page's.
**Default it corrects:** `disabled={isSubmitting}` on every control from one global flag, plus an effect that focuses the field a refusal named.
**Why:** the page-wide flag is still up on the render the refusal arrives in, and `element.focus()` on a disabled control is a silent no-op — the effect fires once, moves nothing, never re-runs once the flag drops. The operator reads a refusal on a box they can't type into. The fix is the disabled reading, not the effect.
**Applies when:** the answer lands while the page is still revalidating; the framework seat's prompt names the mechanism.

## A field's error is the predicate its label completes

**Trigger:** the message under an invalid field — required, out of range, malformed, a cross-field bound.
**Pattern:** the column reads as one sentence — label, box, predicate. The predicate stands alone, as an instruction, in the operator's own figures, lowercase with no full stop: `required`, `between $5 and $50,000`, `enter a note`. It says what is missing and never tells the person to untick or skip something. It is plain text apart from a marked value (`text-and-icons.md` → *A value the reader must match exactly stands out in its sentence*), in the error colour, directly under its own control, with no icon (*An error message on a form takes no icon*, below).
**Default it corrects:** `Email is required` / `Required.` / `The email you entered is invalid` / `above the largest gift of $20.00` — the label restated, the value echoed under the box still showing it, a report of what went wrong where an instruction was owed, a clause capitalised and stopped as a sentence of its own, and `$20.00` from an operator who typed `20`.
**Why:** the label and the box are already on screen; a message repeating either is read twice and trusted less. An instruction is the fix; a report leaves the operator to derive it. A figure in a form they never typed is a second value to reconcile. Consequence prose belongs to the confirm dialog, on the one press where it changes a decision.
**Applies when:** the message sits under its own field. A summary that folds fields into one string has left the box, so it names the field — and that is where a secret gets masked, because the control showing it is out of view. Folded into one live-region line, the predicates join on commas: each is a clause, and the line reads as one. Repair before you refuse: what the parse can normalise — surrounding whitespace, a missing scheme — it accepts, and only what survives that earns a predicate. A refusal the system could have repaired itself sends the operator back to retype a value it already understood.

## An error message on a form takes no icon

**Trigger:** any message saying that something the person entered, chose or attached was refused — under a field, on a group of checkboxes or radios, on a whole block, at the button that was pressed, on a refused upload, or in a summary of those errors.
**Pattern:** the words alone, in the error colour, where *An error sits closer to what caused it than to anything else* (below) puts them. No icon, glyph or badge beside them, above them or in a corner of their box.
**Default it corrects:** a circle-alert or a warning triangle in front of the message, drawn by reflex or carried in by an alert component, most often on a group's or a block's error because it looks bigger than a field's.
**Why:** the words say it is an error and what to do, and the colour and the place already mark it, so an icon says it once more. A colour-blind reader has the words, so nothing rests on colour alone.
**Applies when:** the message refuses what the person put in, whatever its shape on the form: `choose at least one day` in a tinted box is still this message. A form already in the repo that draws an icon is no reason to add another. Toasts keep their icons, and so do banners, notices and warnings that refuse nothing the person put in (a card about to expire, an accepted email that looks mistyped). So do marks that aren't the message's own: a file's remove button or type icon, the tick or cross on each rule of a requirement checklist. A refused file's line is this message, not a status, so it takes no glyph. A press that failed for a reason of its own, such as going offline, follows *The control that caused the mutation reports its outcome*, which draws none either. An icon in an approved mockup is built as drawn and reported to the designer. A design system that settles error marks in writing wins; a component that only draws one hasn't settled it, so leave the icon out where you use it.

## A money field formats as it is typed

**Trigger:** an input for an amount of money — a gift, a price, a limit.
**Pattern:** the field carries an input mask that adds the thousands separators while the person types, so `50000` reads `50,000` at once. The submitted value is the plain number.
**Default it corrects:** a bare text or number input that shows `50000` until a blur or a submit, or one that rejects the typed commas.
**Why:** a long run of digits is hard to check against the figure the person meant, and a mask answers that at the keystroke. A hint or an error line explaining the format is the prose the mask replaces (`text-and-icons.md`, *Explanatory prose*).
**Applies when:** the field takes a currency amount. A count, a year or an ID is not money.

## A field reads label, hint, control, error

**Trigger:** a field with a hint, an instruction or a sub-label, or any field that can show an error.
**Pattern:** in order: the label, its hint directly under it, the control, then the error line. The space under the control belongs to the error.
**Default it corrects:** the hint under the control, where it shares the strip the error needs, or a hint set midway between its own label and the field above.
**Why:** one strip with two occupants swaps hint for error and shifts the layout. The hint is tied to the control with `aria-describedby` (entry above).
**Applies when:** the field has a hint. A field with none is label, control, error.

## An error sits closer to what caused it than to anything else

**Trigger:** any error on a screen: an invalid field, a refused group, a press that failed or was refused, on a page or in a dialog.
**Pattern:** the gap from the error to its cause is smaller than its gap to any other text or control. The cause is the field or group the person has to fix, or else the button they pressed:
- **A field, or a group refused as one:** under it, from its start edge, in its own column even when a button shares the row. Where a group is so tall that the line would be off screen after the press, the button counts as the cause: the group is still marked, and the line goes at the button and names the group. When that is the first error, focus stays on the button.
- **A press that failed, or was refused with no field to mark** (*add at least one recipient*, an email and password that don't match): in the button's own spot when the same press is worth trying again, as after going offline, and the words fit (*The control that caused the mutation reports its outcome*, above). Otherwise it goes on a line of its own against the pressed button, and stays until the next press, or until the person has done what it asks:
  - **Read out:** the button points at the line with `aria-describedby`, and `role="alert"` on the line announces it, since focus doesn't move.
  - **Under the button,** lined up with its outer edge: the one away from the button or field beside it or, with neither, the side its row is aligned to. The pressed button keeps its place and width, and a dialog that can grow hangs from a fixed top, so its top edge holds still (`text-and-icons.md` → *Centred content is centred in what the person sees*).
  - **Above the button instead** on a sheet, on a bar fixed to the bottom of the screen, or in a dialog whose text scrolls: lined up the same way, and outside the part that scrolls.
  - **A line wider than its button** may run on past the other button in the row. That is the one tie allowed: as near to the other button as to its own, never nearer.
  - **When the button shares its row with a field,** the line keeps to the button's width. A button too narrow for that, such as an icon button, counts as one cause with its field: the line goes under both and ends at the button's outer edge.
- **Neither is on the screen**, because the menu that held the button closed after the press, or nobody pressed anything, as when a panel fails to load: the row, panel or thing the error is about counts as the cause, and the error goes on it.

After a press, the first error on the screen and its cause are both in view, on a phone with the keyboard open too.
**Default it corrects:** a failed press reported as the last line of a dialog's text, nearer the details than the button. A field's error under the whole row, nearer the button. A refusal filed under a field name the form doesn't have, so it shows nowhere, or where focus never goes.
**Why:** an error is read as being about whatever it is nearest to. Anywhere else, the person looks for the fault in the wrong place, or takes the press for one that did nothing.
**Applies when:** the error lands on the screen the person is already on; an outcome that lands on another one is a toast (above). A summary at the top of a long form is a second aid, and each error still sits at its cause. A design system may settle an error's look and which side of its cause it takes. No design system, mockup or neighbouring screen moves it nearer to something else: build it at its cause and name the difference in your return.

## A choice of real options is a select whose options carry their own mark

**Trigger:** a list of options that each have a logo or icon of their own — payment methods, providers, carriers.
**Pattern:** a select that draws each option's mark beside its name. In a repo on Ark UI that is the Ark UI Select, with the accessibility the primitive ships (`ark-ui`); any other repo uses its own select or combobox component (`ark-ui` → brownfield).
**Default it corrects:** a native `<select>` of bare names, or a plain radio list, for options people recognise by their mark.
**Why:** a mark is read before the word, and a native `<option>` cannot draw one.
**Applies when:** the options have real marks to show. A list of plain words keeps the native select.

## A count the person knows is a number field or a select, never a slider

**Trigger:** asking for a whole count: guests, seats, tickets, nights, people in a party.
**Pattern:** a number field with steppers, or a select of the allowed counts, labelled inside the form it feeds.
**Default it corrects:** a range slider, often beside the story rather than in the form, because it looks interactive.
**Why:** the person already knows the number; a slider makes them hunt for it by drag, hides the value under the thumb, and needs a press per step on a keyboard.
**Applies when:** the value is an exact count. A slider fits a value the person tunes by eye along a range (a price band in a filter, volume).

## A choice of one is not a choice, and draws no chooser

**Trigger:** a picker, select, radio group, accordion or framed box that resolves to exactly one option at the moment it renders — one payment rail offered, one shipping method available, one account to post from.
**Pattern:** draw that option's own contents where the chooser would have stood: no row head naming it, no collapsed state to open, no frame around it. Where the option carries fields of its own, they sit directly under the step's own heading. Where it needs no input of its own, the step is the sentence that states it and nothing else. A chooser returns once a second option can appear.
**Default it corrects:** rendering the chooser component anyway because the data arrives as a list, so a list of one keeps its head, its disclosure and its border, and the option's name prints twice — once in the head and once inside.
**Why:** a chooser is a promise of a decision. One that opens onto a single option spends a press and a scan on a decision that was never available, and the reader looks for the alternative they were implicitly told exists. The doubled name then reads as two different things.
**Applies when:** the count is one at render. A list that can gain options while the person watches keeps the chooser.

## Two actions are two buttons, and the done one goes

**Trigger:** a step that ends in one of two outcomes — Mark paid or Skip payment — drawn as tabs or a segmented control.
**Pattern:** show both as buttons, ranked and laid out as the entry below says: here Mark paid is the primary and Skip payment the secondary. Once one has been done, the button that no longer applies is removed.
**Default it corrects:** tabs that switch a panel, then a third press to confirm the choice made there.
**Why:** a tab says "view", a button says "act", and the person came to act.
**Applies when:** each side is an act. Tabs that show views of one thing are `lists-and-rows.md`.

## A panel holds one primary press, its secondary beside it

**Trigger:** a panel, form, stage, banner or dialog with more than one button.
**Pattern:** one primary per panel, with the secondary beside it. The primary is the answer the panel is there to get; in a confirm, that is the act the person just asked for, destructive or not. The primary comes last in the code, so it ends the row: on the right, or on the left in a right-to-left language. Enter in a field presses a form's first submit button, so make sure Enter still presses the primary. When two buttons with visible labels fill their row, they split it about one third to two thirds, the primary wider; buttons sized to their labels keep those widths. Side by side, labels stay on one line: in a split row a long label may shift the split, as long as the primary stays the wider. When the labels no longer fit that way, or a label-sized pair outgrows its row, the buttons stack full width in the same order, the primary last. A primary drawn as disabled keeps its place, its width and a dimmed fill, so it never passes for the secondary. The primary's name follows `ux-copy`'s errand-button rule.
**Default it corrects:** the wanted answer and the way past it drawn as two equal buttons, or a primary labelled with the state it leads to.
**Why:** the person is finishing one errand; one obvious press answers "what now". Equal widths say both answers weigh the same, whatever their colours.
**Applies when:** the buttons answer one question and one answer is wanted. Where the product wants neither answer more, as in approving or rejecting a claim, both take equal widths and the same secondary style. So do the answers to a choice the person must make unsteered, such as accepting or refusing cookies. Enter in a field presses neither of such a pair: a hidden, disabled submit button placed first in the form stops it. An offer the product hopes they take, such as turning on notifications, still has a primary. A panel with two independent tasks is two panels. A design system that settles button rank, width, side or stacking order in writing wins; a component that only ships another order or equal columns hasn't settled it, and neighbours that draw them are no reason to repeat them.

## A sticky action bar on a phone never doubles or covers what it repeats

**Trigger:** a bar fixed to the bottom of a phone screen carrying the page's main action (book, order, call).
**Pattern:** it shows only once the hero's own button has scrolled out of view, and it is hidden and `inert` while any button for the same action is on screen. It never lies over text, labels or links, it stays put while focus is inside it, and the page's end is padded by its height so the last line clears it.
**Default it corrects:** a bar fixed from the first paint under the hero's identical button, covering the footer's last line, and sliding away on scroll while a keyboard user is on it.
**Why:** a fixed copy beside the button it repeats is a second press competing for the same job; a bar over the last line hides content no scroll reaches; a bar that hides with focus inside drops the keyboard user's place.
**Applies when:** a page repeats its main action in a fixed bar. How many copies one action gets per screen is `composition` → `reference/hierarchy.md`.

## An add step asks only what the item can't exist without

**Trigger:** an add, create or invite step — a dialog or a form — for a new item, with settings the item will carry (access level, notifications, visibility, a toggle).
**Pattern:** for each field, ask whether the item can exist and work without it, and whether it can be edited once the item exists. Leave out every optional attribute that can be edited afterwards; the new item starts at the safe default (least access, off, none), and the person changes it from the item. A value the system generates (a key, a secret) is never asked: it is shown on the item, except a secret stored only as a hash (an API key's secret half), which is shown once, when the item is created.
**Default it corrects:** an add step that carries every attribute of the item, settings included, often pre-set to the permissive value.
**Why:** each extra field is a decision the person makes before they have the item in front of them, and a permissive pre-set grants it to anyone who submits without reading. Left out, the step is short and the item can't be created more open than the person meant. (One illustration: an invite asks for the email only, and the permission switch lives on the person's row once they have joined.)
**Applies when:** a value that can't change after creation stays in the step, and so does one whose safe default would leave the item unusable. Plain data the item is made of (an address's lines) is the item itself, not a setting. Creating an account is a sign-up, not an add. The step's own disclosure of rare fields is `ux-principles` → *Advanced and rare options stay hidden until asked for*; this entry removes settings from the step, that one collapses fields inside it. Where the step opens from is `lists-and-rows.md` → *A page that lists a collection leads with it*.

## A control inside a labelled group is named for what it asks

**Trigger:** a select, radio set or input inside a `<fieldset>` or `role="group"` whose legend already names the subject — a *Program* group holding the program picker.
**Pattern:** name the control for the question it asks — *Which program*, *Amount* — so legend and control read as a subject and its question.
**Default it corrects:** giving the control the legend's noun as its label, so a screen reader announces "Program, Program" on entry.
**Why:** the accessible name is read after the group name; a repeated word costs the listener the second one for nothing and hides which of two controls in the group is which. The legend states the subject; the control states what it wants.
**Applies when:** a group with a legend holds one or more controls. A control outside any group carries the subject itself.

## A refused group is marked once, on the group

**Trigger:** validation refusing a set of controls that fail together — a date range, an address, a mode and its box.
**Pattern:** mark the group's outermost box invalid and place the predicate once beneath it, or at the button when the group is too tall (*An error sits closer to what caused it than to anything else*, above), with no icon (*An error message on a form takes no icon*, above); the controls inside stay unmarked.
**Default it corrects:** painting every control in the group invalid and repeating the message under each.
**Why:** the refusal is one decision about one thing; several marks say several things went wrong and send the operator fixing each. One mark on the box that bounds the decision matches what the check tested, and one `aria-describedby` on the group carries the predicate once.
**Applies when:** the check tests the controls together. A control that fails on its own is marked on its own.

## The dirty comparison covers only what the mode submits

**Trigger:** a form with modes — a radio deciding which of two boxes counts, a *custom* option opening a free-entry field — and a Save gated on whether anything changed.
**Pattern:** on a mode change, clear the box the new mode does not submit, or compare only the fields the current mode submits.
**Default it corrects:** leaving the value the operator typed before switching modes in its box, so the comparison keeps reporting a change after they switch back and Save stays lit over a form that submits nothing new.
**Why:** the operator sees the form they loaded and a button insisting it changed; they save to make it go away and produce a no-op write, or hunt for a change that isn't there. A box mounted in a mode that doesn't submit it is state the form carries without showing.
**Applies when:** any control stays mounted in a mode that does not submit it. A form that unmounts the box on mode change has nothing to clear.

## An optional sub-group opens on a press with no inverse

**Trigger:** an optional pair inside an already-opened disclosure — notify a recipient, add a note, a second address.
**Pattern:** the pair is absent until a press reveals it (*+ Notify recipient*); once open it stays open, and empty fields mean absent on submit.
**Default it corrects:** a checkbox or toggle that shows and hides the pair, so the operator keeps two things in agreement — the toggle and the fields — and can submit a filled pair with the toggle off.
**Why:** a hide control carries state the fields already carry: empty is the *off* the toggle was for. One way means one state to read and nothing to reconcile; the submit reads the fields, never the toggle.
**Applies when:** the pair is optional and empty is a valid absence. A choice that has to be explicit — consent, an opt-in — is a control with a value of its own, not a disclosure.

## A long-running job reports the step it is on, never a fraction it invented

**Trigger:** a job that outlasts a moment — an import, an upload, a batch, a migration — with any progress indicator.
**Pattern:** surface the detail the engine already emits (bytes of total, the file's name, batch N of M); split a silent stretch longer than a few seconds into its own reported step; where a stage has nothing to count, show elapsed time.
**Default it corrects:** a percentage interpolated on a timer, or a bar eased to 90% while one step runs — the number moving because time passed, not because work did.
**Why:** an invented fraction is checkable, and the operator checks it: it reaches 100% with the job still running, or sits still through the step that was actually fastest. One bar that lied is enough — every later bar is read as decoration, and the operator goes looking for the real state in the logs. Elapsed time claims nothing and so can never be wrong.
**Applies when:** the engine reports anything at all. A stage that genuinely emits nothing still gets its name and its elapsed clock, which beats a fabricated fraction.

## The busy indicator sits on the innermost running node

**Trigger:** a progress display with more than one level — stages containing steps, a run tree, a per-file batch inside a phase.
**Pattern:** one indicator, on the deepest node the run is inside. Ancestors carry their state as a mark, a name and an elapsed clock, `aria-busy="false"`.
**Default it corrects:** deriving busy from *contains something running*, so the stage and the step inside it both spin, three deep on a nested batch.
**Why:** motion is the only channel that says *here, now*; repeated up the tree it locates nothing, and the operator counts spinners and reads that many concurrent runs. It also hides the thing the display exists to show — when the frontier moves to the next child, an ancestor's spinner looks identical through the whole step it was meant to report, so the one moving part is the one that never changes.
**Shape:**
```html
<li aria-busy="false">Migrate schema <span>0:12</span>   <!-- ancestor: state and clock, no motion -->
  <ul><li aria-busy="true"><span class="spinner"></span> Copying rows… <span>0:07</span></li></ul>
</li>
```
**Applies when:** more than one level renders at once. A parent doing its own work between children *is* the innermost running node then, and takes the indicator for that stretch.

## An imperatively mounted prompt is cancelled by whoever raised it

**Trigger:** an imperative `ask()` / `confirm()` — call a function, it mounts a dialog and resolves with the answer — served by a host mounted at the root.
**Pattern:** scope each request to its caller. The caller gets back a disposer (or hands in an `AbortSignal`) that settles the promise and unmounts the dialog, and it runs on unmount — the same shape the repo already uses for its timers and subscriptions.
**Default it corrects:** returning the bare promise, with dismissal left to the dialog's own buttons.
**Why:** the promise and its dialog live in the host, not in the caller's tree, so an owner that goes away mid-prompt — a route change, a closed drawer — leaves a dialog nothing can close over a promise nothing will settle. The operator is left holding a prompt whose subject no longer exists.
**Applies when:** the host outlives its callers, which is the point of an imperative API. A dialog rendered inside the component that owns it unmounts with it and needs no disposer.

## In a compact field stack, fields separate more than a label from its box

**Trigger:** a dense form — a sign-in form, a sidebar filter, a modal — where the gap between fields is tightened.
**Pattern:** the gap between one field and the next is at least twice the largest gap inside a field: label to box, or label to hint and hint to box.
**Default it corrects:** one uniform gap for the whole stack, or a field gap tightened below the label-to-box step.
**Why:** proximity is how the reader pairs a label with its box. Once the field-to-field gap is less than or equal to the label-to-box gap, each label reads as belonging to the box above it. Which steps are used is the token file's; their order is this entry.
