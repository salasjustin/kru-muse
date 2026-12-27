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
- **The hero's picture is whole on the first screen**, its result included, at 1440 by 900 with whatever a first visit adds in place (an announcement bar, a cookie notice). When it doesn't fit, the headline steps down a size and the picture drops rows before anything is pushed off the bottom: the result is what the visitor came to see. A form or a list the visitor works may run past the edge.
- **On a phone the first screen shows the picture started**: at 375 by 812, under the headline and the action, enough of it to tell what it is. Tighten what stands above it, or move the supporting line below it, before it drops off the screen.
- **The first screen shows the edge of the next section**, at 1440 and at 375. With a hero that filled the screen, six of eight people in one test never found the page below it (<https://www.nngroup.com/articles/illusion-of-completeness/>). A hero taller than the screen because of what it holds (plans, a form, on a phone its picture) shows that running past the edge instead.

**Check:** shrink a screenshot of the whole page to a quarter of its size and list the sections in the order they catch the eye. The hero comes first, and a smaller `rank` comes before a larger one; sections of one rank may come in any order. When one jumps ahead, quiet it. When it jumps ahead because it matters more, its place is wrong, and that goes back to the deck. For part of a page, check it in a screenshot of the whole live page with the new sections in place.

## Draw the show

1. **Draw the still first**, at 1440 and at 375, and finish the page with stills only. This version, or a scroll stage's stacked steps (item 4), is what a reader gets with motion off or no script, so every claim has to read from it.
2. **The phone page is composed for the phone.** Start a blank 375 frame from the deck, not from the wide page: one column, one idea to a screenful, each heading above its picture. Things share a row only when each is short (a figure and its label, two buttons). Draw each picture again for the narrow slot: the product's own phone screen where it has one, otherwise the part that proves the claim, with no name or figure cut through. Several similar things in one picture stay one picture, never a stack of near-repeats. Code keeps its lines and a table its columns, each scrolling in its own box.
3. **A real screen may be redrawn to be read, never to say something else.** Where its text is too small in the slot, draw that part again at a readable size from the product's own components. Rows and fields may go and the rest close up, while what is left could still stand on that screen. A cost, a limit or a condition the visitor would want to know stays, or goes back to the deck, where `SKILL.md` step 4 settles whether it is a visible line. The build spec carries each picture's `alt` from the deck, since no frame shows it; when your drawing leaves out something the `alt` names, that string goes back to the deck too.
4. **Then the section marked `plays: true` plays.** It runs from the start to the result, each step caused by the one before, and rests on the still. Nothing else on the page plays. Do item 6, on the stills, before you make this motion.
   - Draw its first frame too, as a state the product really has. The page holds that frame from the first paint until the motion starts, so the result never shows and then vanishes. Where the motion can't run, the page shows the still, and a stage tied to scrolling shows its steps stacked, on every phone too (`motion/reference/scroll.md`): draw those at 1440 and at 375.
   - It starts once most of it is in view, and is over within five seconds. A longer one gets a visible pause control (`accessibility-review/SKILL.md`). A stage tied to scrolling moves with the reader instead, and `motion/reference/scroll.md` sets its length.
   - The build spec's motion notes carry the start, each step and the result. A canvas that can play also gets a second frame on a notes page, named as the review copy: it may repeat there, while the built page plays it once. The still stays the design.
5. **`show: null` stays type.** Give it a list, a figure, a table or a plain statement, sized to its words. A bare-looking section gets shorter or joins its neighbour; it never gets a picture. A logo or portrait that its `proof` names isn't one: it is evidence, and sits beside the claim.
6. **Two outside readers, who haven't seen the deck or the task, judge the page before the PM does.** You know what every picture means. Give two fresh agents, or people, nothing but screenshots. Each reader works alone, as the page's visitor, and writes every answer before the next screenshot opens:
   - **One look.** Each picture once, small, with the page's words covered, and its phone version too where that shows something else: what does it tell you, in one short line? A list of what is there, a guess or a long explanation is a miss. (An agent can't be timed, so one short answer stands in for a glance.) Then with its heading in sight (under a plain label, the claim line too): do the picture and those words say the same thing? "Partly" is a miss, except for a range, whose picture shows one of the items it names. A working form skips this.
   - **The look.** The whole page at 1440, then at 375, close enough to read. Which part is the most crowded, which is the ugliest, and for each: leave it, or draw it again? A reader asked only for faults stays polite. Does any other part look empty, broken or unfinished? "None" is an answer. Then beside the live page at that width, or a strong page from your references: which looks better made, and what lets the other down?
   - **The words.** Which sentences, headings aside, only say what a picture already shows? Those go back to the deck to be cut, since the strings aren't yours to edit.

   **What a miss changes.** Every remark is in your return with what you did about it. A picture both readers missed starts again from another idea that shows the same fact, never a patch, and a part both would draw again is drawn again. One reader's remark is fixed, or answered with the reason the part stays. When both find the page worse made than the one beside it, the parts they named are drawn again too. After a redraw, a new reader does all of this on the new page. After two rounds, what is left goes in your open questions. A reader's wish for more words is no reason to add any (`SKILL.md` step 4). With no such readers to ask, your return says the test hasn't run.
7. **Count the visible words** as `SKILL.md` step 5 defines them, on the live page before you draw and on yours when it is drawn and after every change to its copy: at 1440, `innerText` of the sections in a browser with every answer closed, less text hidden only by height or opacity, and the words inside pictures apart. Both counts go in your return, and the build spec carries the text of each closed answer.

## Check the drawn page

At 1440 and at 375, with a deck or without one. Each miss goes back to the step that made it.

- **Loudness:** the quarter-size check in *Spend the rank*. With no deck, no section clearly outshouts one above it, the closing action aside unless it outshouts the hero.
- **Picture and heading:** write "the heading says X, the first thing I see is Y" for every section with a picture, the hero first, from the picture alone and not from the deck's claim. X and Y are the same; for a plain label, X is the claim line under it, and for a range, Y is one of the items it names. A working form skips this, though a picture of a form doesn't, and a picture both outside readers read right passes it.
- **Pieces:** loose bits of interface (a swatch, a field, a line of code), alone or in a row with arrows, are a miss even when a reader could work them out. A whole record, two set side by side to compare, or something the visitor works or copies (a search field, an install command) isn't a bit.
- **Symbols:** a picture that stands for an idea is one plain object, not a scene, and stands only where no real thing says the idea. What a product's own screen shows inside it, such as a photo of a room, isn't a symbol. A `show: null` section has no picture.
- **Crowded or bare:** name the one thing each section shows first. Several items of the same weight, each with its own picture, figure or link in sight, are a miss, unless they are the rows of one screen or table, the parts of one picture (a process's steps, a diagram's places), what the visitor picks one of (plans, a link per audience, never features), or the people behind the product. So is a hole (`composition/reference/layout.md` → *Empty space is closed by something, or it is a hole*), a small picture alone in a wide band included; text beside its own larger picture isn't one.
- **The phone:** a table or code scrolling in its own box aside, no section keeps the wide page's columns, shrinks its picture to fit, or cuts through a name or a figure.
- **The outside readers:** both have judged the page, and each miss and remark was handled as *Draw the show*, item 6, says: what both turned down was drawn again, not only answered.
- **Words:** count them (*Draw the show*, item 7). A visible line that only answers a question, and that `SKILL.md` step 4 doesn't keep in sight, is a miss, and so is an open list of answers.
- **Beside the live page, where there is one:** list both section orders. A structure change (`SKILL.md` → *The method*) that neither the task nor the owner asked for is a miss. Where the new page has more visible words, name the lines that added them.

## Ask for a picture nobody has

A `show` whose `source` is `gap`, a picture you can't make from what the product has, or a symbol that plain shapes can't finish (a loaf, a worn glove), becomes one entry in the open questions of your message to the PM, complete enough for someone who never saw the page to make it:

| | |
|---|---|
| section and claim | the deck's `id`, and the one thing the picture has to say |
| what is seen | the deck's `seen`; for a clip, also its first frame and its `still` |
| size | the slot in pixels at 1440 and at 375, and what must stay whole in the narrow crop |
| the words | where the text sits, so that part of the picture stays calm |
| what must not appear | invented customers or figures, other companies' products, anything the claim doesn't say |

Until it arrives the slot holds your sketch of the symbol, or is drawn empty at its size, and is named in your return, not on the frame (`composition/reference/media.md` → *An image the design depends on is real before the design is judged*).
