---
name: landing-page
description: Landing page structure — which sections a marketing page gets, in what order, what each shows and how loud it is, as a SECTION deck mounted verbatim. Use when a landing, home, pricing, feature or about page needs structure and copy, or is about to be designed or built. Post-ship audit is `cro`.
user-invocable: false
---

<!-- the working-form hero action is technique adapted from `pbakaus/impeccable` (main, sha ba1ff6f68a9f5ac8b0ef3275214765a0ec41a83f), Apache-2.0. The join test in step 3 is adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/story.md`, MIT © 2026 Leonxlnx. The kinds of claim in step 4 and the word budget in step 5 are adapted from the same repo (main, sha 033b4aa) → upstream `references/story.md` and `references/picture-idea.md`; its size jump partway down the page is left out, because step 6 says the opposite. -->
# landing-page — which structure the page gets, and what earns a place on it

`${CLAUDE_PLUGIN_ROOT}/skills/copywriting/references/copy-frameworks.md` holds eighteen section types and five page templates. It is a menu. Nothing in it says which template this page takes, which sections earn a place, or what order they go in — so a deck assembled off a template is complete and arbitrary: every section renders, and none of them had to be there.

This skill is the decision in front of that menu and the handoff behind it. The sentences are `copywriting`'s.

## The method

Seven steps in order; each one's output is the next one's input.

### 1. Place the visitor

Two axes, both Eugene Schwartz, *Breakthrough Advertising* (1966):

- **awareness** — what the reader already grants: unaware → problem-aware → solution-aware → product-aware → most-aware. Sets where the page starts and how far it has to travel.
- **sophistication** — how many times this market has already heard a claim like this one, on a five-level ladder. Sets what the headline has to do to still be read.

They are independent, and the pair is what turns five templates into one choice. Full table, and the template each row maps to: `reference/selector.md`.

**A stage is diagnosed from the traffic, never asserted.** What places it:

| evidence | what it settles |
|---|---|
| the ad creative or email the click came from | the visitor arrives already holding that claim — the page starts *after* it, and the hero repeats its words. Check it: put the ad's line beside the headline; a visitor who can't see the same promise in both thinks they landed on the wrong page |
| search intent — a problem phrase vs. the product's own name | problem-aware vs. product-aware |
| the referring context — a comparison post, the docs, an in-app upgrade banner, a cold list | solution-aware · product-aware · most-aware · unaware, in that order |
| reachable from site navigation | mixed, whatever else places the visitor: the deck takes the widest stage the page serves. See `reference/selector.md` → *The mixed-awareness page* |
| nothing supplied | a **named gap**: write to the widest plausible stage, and return which stage the deck assumes and what would confirm it |

Sophistication is read off the market the same way: how many direct competitors make this same claim, whether the category noun is already in the buyer's vocabulary, whether review sites for the category exist. Unsupplied and underivable, `reference/selector.md` carries the default and the direction to err in.

### 2. Settle the position, then cut the headline

The headline is the last step of positioning, not a separate act of writing — and the flow starts from **competitive alternatives**, what the customer does if this product doesn't exist, never from the product itself. The five components in their required order, why starting elsewhere fails, the phantom-competitor trap, and the mapping from a settled position to the actual headline and subhead: `reference/positioning.md`.

The gate, before a headline leaves: **swap a competitor's name into it.** If it stays true, it carries no position.

### 3. Attach proof to the claim it clears

A page is a chain of assertions, and a claim lands only if the claims it depends on have already been accepted. Build the chain before the sections:

1. List the claims the CTA needs accepted, in dependency order — *this problem costs me something* → *it is solvable* → *solvable this way* → *by this product* → *for someone like me* → *at acceptable risk*. Drop the links this visitor already grants (step 1 told you which).
2. Against each claim, name the objection that blocks it and the **one** piece of evidence that clears it.
3. That ordering is the section order. A claim with no dependants and no objection is not a section.
4. **The join test.** Read the headings alone, in order; a plain label heading is read as the claim line under it. Between each pair one word must fit: *so*, *but*, *then*, *which means*. Where only *and* fits, the two are a list, not an argument: reorder, merge, or give the second a reason to follow the first.

**The proof sits in the section that asserts the claim**, not in a proof block elsewhere on the page. A logo bar at position 2 backs no claim — nothing has been asserted yet — and a testimonial three sections downstream of the benefit it evidences arrives after the reader already decided. `cro` → *5. Trust Signals and Social Proof* carries the types and the one-clause placement rule; this is the rule underneath it.

Evidence ranked by what it can actually clear, strongest first: a demonstration the reader can see work · a named customer's numbered result · a third-party count or rating with its source · a recognizable logo · unattributed praise, which clears nothing. Match the strength to the objection — a price objection is not cleared by a logo.

A claim whose evidence does not exist is cut, or ships with its proof as a **named gap** (step 7).

### 4. Show it before you say it

A visitor believes what they watch or try over what they read. So for each claim, first ask **what could someone see or do on this page that proves it?** Words cover only what that leaves out. Decide it here, with the strings still open: the deck is a closed set, so a demonstration chosen after it can't remove a sentence.

The kind of claim picks the demonstration:

| the claim is about | show |
|---|---|
| a change | the same thing before and after |
| a process | its steps, each in its own state |
| speed or effort | the task itself, done on the page |
| a comparison | both, side by side |
| a range | many, with one opened |
| how things connect | a diagram of the connection |
| what the thing is | the thing itself, whole, in use |
| who is behind it | the people themselves, at their own work |
| terms, a price, a principle, a guarantee | nothing: it stays type, unless the visitor works it in the hero (below) |

- **The hero shows the first of three that fits: a working form, the promise happening, or `null`.** The working form is what the visitor came to use (step 5): the plans, the booking form. The cut test doesn't apply to it. Otherwise the promise happening, and not only what it leaves behind: a finished report on its own is a picture of a report, and the pile it came from beside it says what the product does. `null` is for a hero whose claim nothing can show; a later section's demonstration that proves it too moves up here.
- **The real product comes before a drawing.** First its own screen, place, object or result; then a diagram, for what none of those can hold, such as who meets whom and when. A scene invented to stand for the idea (a landscape, a character, a metaphor) proves nothing about this product, so it is never a `show`: the claim takes one of the first two or stays type. What the visitor uses today may be shown too, as it really looks to them, with no other company's product or brand in it.
- **It shows this product doing what it really does.** A capability the product lacks is a false claim drawn instead of written, and so is a crop that hides a cost or a limit. Sample records are allowed, and an `Example` label goes in the section's `copy`.
- **Name what is seen, never how it looks**: the subject, how it starts, what changes, what it ends as. Crop, angle, layers and timing are the designer's.
- **It works as a still.** Pick the one frame that proves the claim alone, for a reader with motion off, with no script, or scrolling past.
- **One demonstration on the page plays**: the hero's, or the next section's, when its claim is about change over time or cause and effect. Mark it `plays: true`. Everywhere else, and where neither claim is like that, the still is the demonstration. A form or a task the visitor works isn't playing.
- **`show: null` is a finished answer.** A page can have several, or nothing else. Readers skip a picture that adds nothing (<https://www.nngroup.com/articles/photos-as-web-content/>).

**The cut test, both ways.** Cover the picture: a sentence that only describes it goes. Cover the words: someone can still say what the section claims, or the demonstration is the wrong one.

**Then read the page as the visitor about to act.** The questions that would stop them still have a plain answer: what the action sets off, who finds out, what stays their job, whichever apply here. An answer the picture only hints at doesn't count, so a cut that took one goes back in as a line. And one name means one thing across words and pictures: two steps that could be taken for each other get two names. Where a visitor would take a label inside a product screen for something else, the line beside it says what it means, or the demonstration uses a part of the screen without it.

### 5. Spend the length as a budget

> Purchase Rate = Desire − (Labor + Confusion)
> — Julian Shapiro, <https://www.julian.com/guide/growth/landing-pages>

Every section is labor charged to the reader, so it has to return more desire than it costs or remove confusion that was costing more. The per-section test: **which claim from step 3 does this assert, and does that claim have to be accepted before the CTA?** No to either — cut it, whatever the template lists.

What moves the budget:

- **price and commitment** — more money, or a longer lock-in, raises the number of objections that must clear before the CTA, and each one is a section.
- **risk carried by the buyer** — irreversible, public, or touching their customers' data. Raises length *and* moves risk reversal up the page, out of the final CTA section.
- **traffic temperature** — a most-aware visitor on a free, reversible action needs hero, one proof, CTA; every further section is pure labor. Cold traffic pays for the whole chain.

Where the action is something the visitor can start on the page (a route-and-dates search, open appointment slots, an add-to-cart), the hero carries that action in its working form, not a link to a later page that has it. A visitor who arrived to do that thing spends nothing to begin.

**Words are a budget too, one per section.** The hero's is `copywriting` → *Above the Fold*; start the others near 40 running words. Where `show` carries the claim, a heading and one line are usually enough; a claim only words can carry takes what its objection needs. **The condition on a fact outranks the budget**, the hero's included: a fact too long for its place moves down the page whole, or the section runs over. In taste-skill's crawl of strong pages, the whole page ran about 290 words over 7.5 screens.

Where price and risk are unknown, they are given facts that did not arrive: name them as gaps and write to the shortest defensible budget rather than padding against the uncertainty.

### 6. Let importance fall down the page

Attention is highest on the first screen and drops from there: in one eye-tracking study 57% of viewing time went to the first screenful and 17% to the second (<https://www.nngroup.com/articles/scrolling-and-attention/>, which didn't control for page length). So a section's weight comes from its place, and `rank` writes that down: the hero alone is 1, and each section after it has the same number as the one above or a larger one, 4 at most.

- **A claim that matters more than its place moves up.** It is never made louder where it stands. When the chain needs it late, the hero carries its short form as a fact in its copy, not as a second claim.
- **The closing action is the one exception.** It may take a smaller number than the section above it, never 1.
- **Rank is loudness, not length.** A price table or a list of questions is tall because of what it holds, and keeps its rank.
- **The hero is whatever comes first.** On a pricing page that can be the plans.

What the designer spends a rank on, and how the drawn page is checked: `reference/drawing-the-deck.md`.

### 7. Return the deck

The output is a **SECTION deck**: an ordered, closed set of sections, each carrying its id, its rank, its job, the claim it asserts, the proof attached to that claim, what it shows, the verbatim copy, and its CTA where it has one. Shape, field meanings, gap format and a worked example: `reference/section-contract.md`.

**Done when** every claim in the chain has a section, every section has one claim, every claim carries its proof or a named gap, every section has a `show` that passes the cut test, a working form in the hero, or `null`, the visitor's last questions before acting are answered, no rank breaks step 6, the headings pass the join test, and the section count matches the budget the price, risk and temperature set. For part of a page, all of this holds for the sections asked for.

## What the deck leaves out

- **Numbers only the business has.** This seat writes pricing-page prose and never picks a price, a tier count, or what sits in a tier. Those arrive as given facts; absent, each is a named gap and the section ships with its slot empty.
- **Proof that was not supplied.** A customer quote, a metric, a logo, a rating, a customer count, a case-study result — each either arrived with a source or it is a gap. An unsourced proof point is fabrication, and one of them makes every other claim on the page unverifiable too. The sharpest form of this failure is the plausible placeholder: `Join 10,000+ teams` mounts and reads exactly like a fact.
- **Voice-of-customer language.** The reader's own words come from supplied research — reviews, tickets, interview transcripts. Where none arrived, the copy uses plain language and the return says which phrases are the writer's guess.
- **Compliance and legal claims** — certifications, uptime figures, guarantees, regulatory status. Given facts, quoted exactly or named as gaps.
- **The look.** A section names a job, what is seen and how loud it is, and carries strings. Colour, layout, component names, image direction and length-in-pixels belong to the designer downstream (`reference/drawing-the-deck.md`).

**The gap list is the only way a missing fact reaches a human** — the consumer of this skill has no channel to one. What a gap does to the section it sits in: `reference/section-contract.md` → *Naming a gap*.

## Owned elsewhere

All three live under `${CLAUDE_PLUGIN_ROOT}/skills/`.

| | |
|---|---|
| headline formulas, section-type catalogue, CTA formula, page-type guidance | `skills/copywriting/SKILL.md` and `skills/copywriting/references/copy-frameworks.md` |
| the line edit over copy that exists | `copy-editing/SKILL.md` → *The Seven Sweeps Framework* |
| the audit of a page already shipped | `cro/SKILL.md` → *CRO Analysis Framework* |
| mockups drawn around this deck | external **designer** (the bundled Claude Code `design` skill (designer loads), `landing-page`, `composition` — `${CLAUDE_PLUGIN_ROOT}/references/designer-handoff.md`) |
| the price, the tiers, the research | the business |
