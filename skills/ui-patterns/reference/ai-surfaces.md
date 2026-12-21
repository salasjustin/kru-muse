<!-- entries technique adapted from `flohoeller/affectui` (main, sha 336e91ebf6b80fe86eb132ae7c6fd8efc9f49068) → `skills/affectui/` (`SKILL.md` *Decision rules*, *Design rules*; `INSTRUCTIONS.md`; `checklist.md`), MIT © 2026 Florian Höller. The component catalog, its look and its install steps are left out. Re-sync: diff those three files at a newer sha and adapt only new behaviour rules. -->
<!-- *A reply says when it is a near match or a script* is technique adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/writing.md`, MIT © 2026 Leonxlnx. -->
# AI surfaces

What a screen shows while a model or an agent works, and what it keeps after. In a repo with shadcn's chat primitives, `shadcn` → `rules/chat.md` names the components; these entries decide behaviour under any library.

## The wait shows the least indicator that is true

**Trigger:** a model reply, an agent run, a generation — anything the UI waits on a model for.
**Pattern:** pick by what is known. Under about a second, or an optimistic update: nothing. A reply on its way with no detail yet: one short label (`Thinking`). Content loading into a layout the screen already knows: a skeleton of that layout. Steps the run actually reports: those steps, by name.
**Default it corrects:** a skeleton for a chat reply whose shape nobody knows, or a spinner, a skeleton and typing dots on the same reply.
**Why:** every indicator claims something: a skeleton claims a shape, a step list claims steps. One that claims more than the run knows is read, then caught out.
**Applies when:** the wait's length isn't stated, so estimate it from the code: model calls, runs, uploads and generation are long; local reads and toggles are short. Timing thresholds are `ux-principles` → `reference/states-and-feedback.md`.

## An activity label names what the run is doing

**Trigger:** a status line, a step list or a thinking label for a model or agent.
**Pattern:** the words come from the run's own events: the tool it called, the file it read, the step it reports. With no event, the label stays generic (`Thinking`) and stays put.
**Default it corrects:** canned phrases cycling on a timer (`Searching the web…`, `Analyzing…`, `Almost there…`) whether or not the run does any of it, or demo labels copied from a component's docs.
**Why:** the reader takes the label as a report and acts on it: waits longer for a search that never ran, or trusts an answer as researched. It is the activity version of a progress bar that moves because time passed (`reference/forms-and-mutations.md` → *A long-running job reports the step it is on*).

## One moving thing per area

**Trigger:** a message, a card, a panel or a composer that shows a live state.
**Pattern:** at most one animated item in each area at a time; a thread may hold several areas, but only the newest is usually live. A status row keeps its size across states, and a finished step swaps its text in place.
**Default it corrects:** a shimmer label beside a spinning icon beside a pulsing dot on one reply, or a step that adds a line when it finishes, so the rows below it jump.
**Why:** motion says *here, now*; two moving things in one area split that signal, and a row that grows moves the text the reader is on. Nested runs follow `reference/forms-and-mutations.md` → *The busy indicator sits on the innermost running node*.

## A decision stays on screen after it is made

**Trigger:** an approval, a permission prompt, a choice the agent paused for.
**Pattern:** once answered, the prompt turns into a line stating what was decided (`Approved: send 3 emails`, `Denied`, `Edited`), by whom where that matters, in the place the prompt was. A decision still on its way to the server shows as decided at once; a later poll that still says pending doesn't reopen it, and a failed save reopens it with a line saying so.
**Default it corrects:** the approval card vanishing on press, so the transcript keeps no record of what the person allowed, or a pending poll result reopening the card they just answered.
**Why:** the person reads the run back to learn what they agreed to, and an answered prompt that reopens reads as a press that didn't work, so they press again.

## Tool output folds for an end user

**Trigger:** a tool call shown inside a thread or run that end users read.
**Pattern:** one line naming the call and its state, folded; the input and output, as text, open on request.
**Default it corrects:** raw JSON arguments and results dumped inline, so one tool call pushes the answer off screen.
**Why:** a payload the reader can't parse pushes the answer they came for off screen, and they stop reading the thread.
**Applies when:** the readers are end users. A developer console or trace viewer shows the payload by default.

## A reply says when it is a near match or a script

**Trigger:** an answer, search result or assistant reply that may be a fallback (the closest match, not a match), or a demo whose replies are canned.
**Pattern:** carry what kind of result it is from the code that produced it (exact, related, scripted) and render a label from that flag: `Closest match`, `Scripted demo`. A question the system couldn't parse gets an example of wording that works. The wording is `ux-copy`'s.
**Default it corrects:** the nearest match rendered in the same frame as a real answer, or a scripted demo that looks like a live model answering the visitor.
**Why:** the reader takes whatever sits in the answer slot as the answer to their question; a guess or a script dressed as one is trusted, then caught out.

## A control on an AI reply does its real job or isn't drawn

**Trigger:** the row under a reply (copy, regenerate, rate), an approve or reject pair, a model picker.
**Pattern:** every control is wired to the real action: regenerate regenerates, approve calls the backend and resumes the run. A control the app has no action for is left out.
**Default it corrects:** a component's full action row pasted in with thumbs and regenerate buttons wired to nothing.
**Why:** a press that does nothing teaches the reader that this row is decoration, and the one wired control in it goes unpressed.
