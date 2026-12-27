# drawing-the-deck — what the designer does with `rank` and `show`

The deck says how loud each section is and what is seen in it. The look, crop, layers and timing are yours. The product's own design system wins over this file where it settles the point in writing. On a page that is already live the deck's sections and their order hold too: where this file would join or move one, that goes in your open questions.

The craft is owned elsewhere under `${CLAUDE_PLUGIN_ROOT}/skills/`: pictures and product mocks in `composition/reference/media.md`, order inside one section in `composition/reference/hierarchy.md`, a stage tied to scrolling in `motion/reference/scroll.md`.

## Spend the rank

Loudness is the largest type in the section (a price or a figure counts, not only the heading), picture area, contrast with the page ground (a dark or saturated band counts), empty space around the point, and movement.

- **Judge the whole section, not one device at a time.** The same rank pulls the eye about as hard; a larger number, less. A section with a picture under one that is all type gives the difference back in heading size, contrast or space. Where the system has one size for every section heading, the difference comes from the others.
- **A band of dark or saturated ground outshouts any hero on a plain one**, at the very end of the page too. Under a plain hero, a second ground is a tint close to the page's own, in place of the two that `composition/reference/color.md` → *Section grounds change on purpose* offers.
- **The hero is the loudest thing on the page.** With no picture, it has the largest type.
- **The form changes from section to section, the loudness doesn't rise with it.** A full-width picture partway down is a new form only while the section still passes the check below.
- **A bare area below the hero is closed without getting louder**: bring content beside it, join the section to its neighbour, or take the space out. That narrows the choices in `composition/reference/layout.md` → *Empty space is closed by something, or it is a hole*; making the main element larger is open only up to the section's rank, and so is the display type at full strength that `composition/reference/hierarchy.md` → *A flat section is strengthened by structure, not volume* offers.
- **The hero's demonstration is whole on the first screen**, its result included, at 1440 by 900 with whatever a first visit adds in place (an announcement bar, a cookie notice). When it doesn't fit, the headline steps down a size and the picture drops rows before anything is pushed off the bottom: the result is what the visitor came to see. A form or a list the visitor works may run past the edge.
- **On a phone the first screen shows the demonstration started**: at 375 by 812, under the headline and the action, enough of it to tell what it is. Tighten what stands above it, or move the supporting line below it, before it drops off the screen.
- **The first screen shows the edge of the next section**, at 1440 and at 375. With a hero that filled the screen, six of eight people in one test never found the page below it (<https://www.nngroup.com/articles/illusion-of-completeness/>). A hero taller than the screen because of what it holds (plans, a form, on a phone its demonstration) shows that running past the edge instead.

**Check:** shrink a screenshot of the whole page to a quarter of its size and list the sections in the order they catch the eye. The hero comes first, and a smaller `rank` comes before a larger one; sections of one rank may come in any order. When one jumps ahead, quiet it. When it jumps ahead because it matters more, its place is wrong, and that goes back to the deck. For part of a page, check it in a screenshot of the whole live page with the new sections in place.

## Draw the show

1. **Draw the still first**, at 1440 and at 375, and finish the page with stills only. On a phone, crop to the part that proves the claim rather than shrinking the whole. This version, or a scroll stage's stacked steps (item 3), is what a reader gets with motion off or no script, so every claim has to read from it.
2. **A real screen may be redrawn to be read, never to say something else.** Where its text is too small in the slot, draw that part again at a readable size from the product's own components. Rows and fields may go and the rest close up, while what is left could still stand on that screen. A cost, a limit or a condition the visitor would want to know stays, or goes back to the deck, where `SKILL.md` step 4 settles whether it is a visible line. The build spec carries each picture's `alt` from the deck, since no frame shows it; when your drawing leaves out something the `alt` names, that string goes back to the deck too.
3. **Then the section marked `plays: true` plays.** It runs from the start to the result, each step caused by the one before, and rests on the still. Nothing else on the page plays. Do item 5, on the stills, before you make this motion.
   - Draw its first frame too, as a state the product really has. The page holds that frame from the first paint until the motion starts, so the result never shows and then vanishes. Where the motion can't run, the page shows the still, and a stage tied to scrolling shows its steps stacked, on every phone too (`motion/reference/scroll.md`): draw those at 1440 and at 375.
   - It starts once most of it is in view, and is over within five seconds. A longer one gets a visible pause control (`accessibility-review/SKILL.md`). A stage tied to scrolling moves with the reader instead, and `motion/reference/scroll.md` sets its length.
   - The build spec's motion notes carry the start, each step and the result. A canvas that can play also gets a second frame on a notes page, named as the review copy: it may repeat there, while the built page plays it once. The still stays the design.
4. **`show: null` stays type.** Give it a list, a figure, a table or a plain statement, sized to its words. A bare-looking section gets shorter or joins its neighbour; it never gets a picture. A logo or portrait that its `proof` names isn't one: it is evidence, and sits beside the claim.
5. **Someone who hasn't seen the deck or the task runs the cut test.** Whoever drew a picture knows what it means. A page with no picture skips this. Give a fresh agent, or a person, only pictures of the page, at 1440 and at 375.
   - They read every word because you asked, and will ask for more. They judge the pictures; their wish for more is no reason to add text. `SKILL.md` step 4 says how to fix what they missed, and when it earns a line.
   - First with the words covered, except those inside a picture: what does the page offer, what does each section with a picture claim, and what in a picture did they have to guess? A picture they misread is redrawn. A mark or word they had to guess, where the claim depends on it, is redrawn or goes. A new reader looks at what changed; a guess that was right and costs the claim nothing stays.
   - Then the whole page: which sentences, headings aside, only say what a picture already shows? Those go back to the deck to be cut, since the strings aren't yours to edit.
   - With no such reader to ask, your return says the test hasn't run.
6. **Count the visible words** as `SKILL.md` step 5 defines them, on the live page before you draw and on yours when it is drawn and after every change to its copy: at 1440, `innerText` of the sections in a browser with every answer closed, less text hidden only by height or opacity, and the words inside pictures apart. Both counts go in your return, and the build spec carries the text of each closed answer.

## Ask for a picture nobody has

A `show` whose `source` is `gap`, or a picture you can't make from what the product has, becomes one entry in the open questions of your message to the PM, complete enough for someone who never saw the page to make it:

| | |
|---|---|
| section and claim | the deck's `id`, and the one thing the picture has to prove |
| what is seen | the deck's `seen`; for a clip, also its first frame and its `still` |
| size | the slot in pixels at 1440 and at 375, and what must stay whole in the narrow crop |
| the words | where the text sits, so that part of the picture stays calm |
| what must not appear | invented customers or figures, other companies' products, anything the claim doesn't say |

Until it arrives the slot is drawn empty at its size, and named in your return, not on the frame (`composition/reference/media.md` → *An image the design depends on is real before the design is judged*).
