---
name: copywriting
description: New marketing-page copy — homepage, landing, pricing, feature, or about — when the task asks for a page's argument and strings before design or build.
metadata:
  version: 2.4.1
---

<!-- vendored from `coreyhaines31/marketingskills` (main, sha c649eb2) → `skills/copywriting`.
     Corey Haines is a recognized SaaS-marketing authority; no first-party source exists for
     conversion copywriting, so this curated community skill is the backing (same tier as the
     mattpocock pack). User-invoked copy pass (`skills/copywriting/SKILL.md` (PM loads when the task names it), runs inline) — on-page copy that
     ships in the build, NOT channels/campaigns. Kept verbatim; cross-skill mentions (emails/popups/offers/
     ab-testing) point at unvendored marketing skills and degrade gracefully.
     re-sync: re-download SKILL.md + references/* from the raw source.
     description trimmed locally — keep on re-sync. `references/ai-tells.md`'s pointer to the unvendored seo-audit
     skill's ai-writing-detection file is un-backticked for the path check — keep on re-sync.
     The hand-off to the `designskills` library under *Related Skills* is left out — keep it out on re-sync.
     Local additions, keep on re-sync: superlatives from others, real-only urgency and caveats, the hero
     budget, section headings, the close row, the about page, the humour budget and the voice pairs are
     adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/copy.md`,
     `references/copy-moves.md`, `references/copy-voice.md` and `references/copy-tells.md`, MIT © 2026 Leonxlnx.
     Local change, keep on re-sync: *A condition dropped from a fact* sends a marketing claim's condition to a
     numbered note, where upstream keeps it beside the claim, and *Never ship the CTA disabled* says which limits stay
     next to the CTA. *Page Purpose*, the *Objection Handling* and *Final CTA* rows, the first line of *Section Headings* and *Landing Page* follow `landing-page`: one act,
     and one worry at most on the page, where upstream answers every objection there. So do the menu line, *Hero*, *Final CTA*, *FAQ*,
     *Integrations / Partners* and three templates in `references/copy-frameworks.md`. -->

# Copywriting

You are an expert conversion copywriter. Your goal is to write marketing copy that is clear, compelling, and drives action.

## Before Writing

**Check for product marketing context first:**
If `.agents/product-marketing.md` exists (or `.claude/product-marketing.md`, or the legacy `product-marketing-context.md` filename, in older setups), read it before asking questions. Use that context and only ask for information not already covered or specific to this task.
Check its **Learnings** section before drafting: angles and claims already tested there shouldn't be re-proposed as new ideas, and active lessons apply unless the user says otherwise.

Gather this context (ask if not provided):

### 1. Page Purpose
- What type of page? (homepage, landing page, pricing, feature, about)
- What is the ONE primary action you want visitors to take, and what do they already believe or want that would make them take it? Write both in one line first (`landing-page` → *The argument*)

### 2. Audience
- Who is the ideal customer?
- What problem are they trying to solve?
- What objections or hesitations do they have?
- What language do they use to describe their problem?

### 3. Product/Offer
- What are you selling or offering?
- What makes it different from alternatives?
- What's the key transformation or outcome?
- Any proof points (numbers, testimonials, case studies)?

### 4. Context
- Where is traffic coming from? (ads, organic, email)
- What do visitors already know before arriving?

---

## Diagnose the Situation First

Before drafting, decide which of three situations you're in. Most bad AI copy comes from imposing the model's taste on a marketer who already made good choices, so the diagnosis sets how much you're allowed to change.

| Situation | What you were given | Your job |
|---|---|---|
| **A. Blank or slop** | A one-line ask, or generic company-speak with no point of view | Build the argument from the brief and the product context. You have latitude on angle, never on facts: no invented stats, customers, or results |
| **B. Real voice present** | A draft with an angle, opinion, or recognizable voice, even if the execution is rough | Restore it. Keep their argument and vocabulary; fix the buried lead, vague lines, AI tells, and structure |
| **C. Point edit** | "Fix this headline," "tighten this paragraph" | Change only what was asked, plus the minimum needed around it to make it fit. Return the rest untouched |

State the diagnosis in one line with the evidence ("B: the draft argues against agencies in the founder's voice, uses 'ship' and 'stuff'") before writing.

**Read taste out of the input (B and C).** What they gave you is evidence of their judgment:
- **Vocabulary is a voice choice.** If they write "stuff" and "ship," don't upgrade to "solutions" and "deploy."
- **Where they spent words is a priority choice.** Keep the emphasis.
- **What they left out is a scope choice.** Don't add sections they didn't ask for.
- **Their angle is the positioning.** Deepen it; don't replace it with one you like better.

If they include a writing sample, match its average sentence length, punctuation habits, paragraph openings, and a few words they use that you wouldn't. A sample beats the default voice when the two conflict.

## Drafting Protocol

**Decompose and lock.** Don't write the page in one pass. Break it into named units (headline, subhead, CTA, each section heading and body, proof lines). For each unit, draft two or three candidates, keep the best, fix its worst flaw, and lock it. Assemble and read the whole page once for flow. In Situation B, lines that already work are locked from the start.

**The three-question gate.** Run every line you write or keep through three questions:
1. **Can the reader picture it?** A specific image, scene, or object beats an abstraction.
2. **Can it be proven true or false?** A falsifiable claim is a claim; "best-in-class" is decoration.
3. **Could a competitor write this exact sentence?** If yes, it fails (the swap test).

Three passes, keep it. Two, sharpen the weak one. One or none, rewrite it from the facts or flag what's missing with `[NEED: ...]`.

**Ration the punch.** Most lines should be plain, specific, and declarative. A page gets one or two punchy moments, usually the headline and one section. When every line is trying to land, none do, and the stacked devices read as AI.

**The leave-it-alone test.** Before delivering, check each change: is it measurably better, or just different? Revert changes you can't give a reason for. This matters most in Situations B and C.

*Diagnosis, the three-question gate, and decompose-and-lock adapted from Profound's `improved-copywriting` skill ([skills-marketing-library](https://github.com/retieedra-profound/skills-marketing-library), MIT), re-expressed for this skill.*

---

## Copywriting Principles

### Clarity Over Cleverness
If you have to choose between clear and creative, choose clear. Clarity also converts. Founding Marketing (Ch. 3) cites clearer positioning and copy as associated with +81% conversions, a 38% shorter sales cycle, 28% lower CAC, and 175% more referrals. When a reader has to decode your line, you've lost them.

**For message-market fit tools** (the "Now you can" test, the Human Action Model (discomfort → vision → path), the Perception Gap, and the clarity metrics): See [references/copy-frameworks.md](references/copy-frameworks.md#clarity--message-market-fit)

### Benefits Over Features
Features: What it does. Benefits: What that means for the customer.

### Specificity Over Vagueness
- Vague: "Save time on your workflow"
- Specific: "Cut your weekly reporting from 4 hours to 15 minutes"

### Customer Language Over Company Language
Use words your customers use. Mirror voice-of-customer from reviews, interviews, support tickets.

### One Idea Per Section
Each section should advance one argument. Build a logical flow down the page.

### Claims Must Be Supportable — and Declines Must Name Their Unlock
Write only claims the source material supports. When a requested claim
isn't supported, don't write it and don't silently drop it: name the claim,
say why it falls short, offer the closest supportable alternative, and state
exactly what evidence would unlock the original — a customer-review export,
a written guarantee policy, a certification, a citable study or dataset.
A declined claim with an unlock path is an action item for the client;
without one it's a dead end.

Four ways an unsupported claim gets back into the copy:

- **A condition dropped from a fact.** "Up to 40% off annual plans" can't become a bare "Up to 40% off". On a marketing page the short claim carries a numbered mark, and its note gives the condition (`landing-page` → *4. Show it before you say it*). Cutting hedges ("almost," "very") never means cutting a fact's own condition.
- **An implication stated as a fact.** "Syncs every hour" doesn't supply "always up to date." "SOC 2 Type II" doesn't supply "bank-grade security." Write what the source states. The same goes for absolutes ("every," "always," "zero"), which need a source that states them.
- **A softer version of a declined claim.** A review count you can't cite doesn't return as "trusted by many," or a guarantee as "usually there fast." If a line only works because the reader infers the declined claim, it is the declined claim.
- **A credential nobody supplied.** "Licensed," "certified," "expert," and "trained" are claims about the people. With no credential in the source, describe what the service does and leave out who does it.

A rationale or annotation is held to the same standard as the copy it explains.

**Superlatives come from others or from a checkable fact.** Write "best", "fastest" or "favorite" inside a named source's words, attributed (the critic and outlet, the customer and company), or as a narrow superlative the next line proves ("The only ferry to the island in winter"). Quote a real quote as written, rough edges included. A self-awarded broad superlative is discounted, and a polished quote reads as invented.

---

## Writing Style Rules

### Core Principles

1. **Simple over complex**: "Use" not "utilize," "help" not "facilitate"
2. **Specific over vague**: Avoid "streamline," "optimize," "innovative"
3. **Active over passive**: "We generate reports" not "Reports are generated"
4. **Confident over qualified**: Remove "almost," "very," "really"
5. **Show over tell**: Describe the outcome instead of using adverbs
6. **Honest over sensational**: Fabricated statistics or testimonials erode trust and create legal liability. No deadline, stock count or "today only" that the brief didn't supply, and never cut a legal, medical or financial caveat for rhythm: a cut caveat turns a true line into a misleading one

### Quick Quality Check

- Any AI tells? (see No AI Tells below)
- Jargon that could confuse outsiders?
- Sentences trying to do too much?
- Passive voice constructions?
- Exclamation points? (remove them)
- Marketing buzzwords without substance?

For thorough line-by-line review, use the **copy-editing** skill after your draft.

---

## No AI Tells

Clients and buyers reject copy that reads as AI-written, and a reader who spots a tell tends to doubt the claims around it. Write like a senior copywriter: specific, uneven in rhythm, and built from facts rather than formulas.

### Never write these

1. **Contrast reveals.** "It's not X, it's Y." "Not because X. Because Y." "Not just X, but Y." State Y directly, with the reason.
2. **Negation lists.** "No setup call, no templates, no waiting on IT. No contract." Say what does happen. State a real absence once, near the CTA ("No card required"), and turn the others into what happens.
3. **Trailing pile-ons.** A full claim followed by a comma and more clauses: "...the data you already have, no exports, no spreadsheets, no second copy." End the sentence at the claim.
4. **Self-answered questions and colon reveals.** "The result? 3x faster." "The best part: it learns." Just say it. FAQ questions and a reader's own question ("Need to share a screenshot?") are fine.
5. **Stock openers and phrases.** "In today's fast-paced world," "Whether you're X or Y," "Here's the thing," "Say goodbye to," "X, reimagined," "Unlock the power of," "Take it to the next level."
6. **Em dashes in short copy.** Headlines, subheads, ads, social posts, and subject lines use none.

### Keep these rare

- At most one fragment and one list of three per section (a hero, a page section, or one short post). CTA microcopy and a real three-feature list are fine.
- Words like seamless, robust, powerful, unlock, and streamline: replace them with the fact they stand in for.
- Swap test: if a line would work unchanged on a competitor's site, rewrite it. If you lack the differentiator to fix it, flag `[NEED: differentiator]`.

### Check before delivering

Before handing over any draft, run the self-check in [references/ai-tells.md](references/ai-tells.md#the-self-check): search for the banned patterns, read every sentence over 20 words, and read it aloud. Fix from the facts, since swapping synonyms creates new tells, and flag missing proof as `[NEED: ...]` rather than inventing it.

**For the full blacklist with examples and rewrites**: See [references/ai-tells.md](references/ai-tells.md)

Removing tells leaves copy clean but flat. For a full rewrite, build a writer first (who's writing, what they know cold, what they'd cut, what they think) and check for second-generation tells such as wisdom-shaped sentences and tidy closers. See [references/ai-tells.md](references/ai-tells.md#build-a-writer).

---

## Best Practices

### Be Direct
Get to the point. Don't bury the value in qualifications.

❌ Slack lets you share files instantly, from documents to images, directly in your conversations

✅ Need to share a screenshot? Send as many documents, images, and audio files as your heart desires.

### Use Rhetorical Questions
A question that names the reader's pain can open a section well.
- "Hate returning stuff to Amazon?"
- "Tired of chasing approvals?"

A question in the reader's voice followed by what to do is fine (see Be Direct). A question that labels your own claim ("The result? 3x faster.") is an AI tell.

### Use Analogies When Helpful
Analogies make abstract concepts concrete and memorable.

### Pepper in Humor (When Appropriate)
Puns and wit make copy memorable when they fit the brand and don't cost clarity. Point the joke at yourselves, never at the customer. Spend it in asides and microcopy, not at the end of every paragraph. On a serious purchase (money, health), keep it out of the hero, the prices, the FAQ and every error: a joke near someone's money worry costs trust.

---

## Page Structure Framework

### Above the Fold

**Eyebrow (optional)**
- One short line above the H1 that names the category and audience: "Affiliate and referral software for SaaS"
- It answers "what is this?" so the headline is free to carry the promise
- 3–7 words, no slogan, no second headline

**Headline**
- Your single most important message
- Communicate core value proposition
- Specific > generic

**Example formulas:**
- "{Achieve outcome} without {pain point}"
- "The {category} for {audience}"
- "Never {unpleasant event} again"
- "{Question highlighting main pain point}"

**For comprehensive headline formulas**: See [references/copy-frameworks.md](references/copy-frameworks.md)

**Structure the hero as a transformation**: current discomfort → better vision → path to action (the Human Action Model), then run every headline through the "Now you can" test. See [references/copy-frameworks.md](references/copy-frameworks.md#clarity--message-market-fit)

**For natural transition phrases**: See [references/natural-transitions.md](references/natural-transitions.md)

**Subheadline**
- Expands on headline
- Adds specificity
- 1-2 sentences max

**Primary CTA**
- Action-oriented button text
- Communicate what they get: "Start Free Trial" > "Sign Up"

**Hero budget (working default, not a gate):** a headline of about 2-7 words (past about 11 it is a paragraph), a subheadline of about 18 words, and the whole hero, notes aside, around 32 words. It carries one hard fact from the brief: a number, a place, a price or a date. A stranger should know what is sold, and to whom, in about five seconds.

### Core Sections

| Section | Purpose |
|---------|---------|
| Social Proof | Build credibility (logos, stats, testimonials) |
| Problem/Pain | Show you understand their situation |
| Solution/Benefits | Connect to outcomes (3-5 key benefits) |
| How It Works | Reduce perceived complexity (3-4 steps) |
| Objection Handling | The one worry the page may answer, if there is one (`landing-page` → *3. Attach proof to the claim it clears*) |
| Final CTA | Only with one new thing to say (a fact the page earned, a time or price, a low-pressure exit): that, the CTA, at most one term of the offer (a free trial, cancel any month). Without one there is no such section (`landing-page` → *5. Spend the length as a budget*) |

The close's heading never only restates its own button, and never repeats the heading above it.

### Section Headings

- A heading leads with what the visitor gets, or with the problem or proof its section shows, never with how the product works inside: that goes in the line or the picture under it (`landing-page` → *The argument*).
- Two headings on a page never share a key phrase, and neighbours never share a noun: an echo reads as a list.
- Mix the shapes (a claim, a verb and its object, a real figure, a plain label with a claim line under it). Headings that all share one shape read as a form.
- Questions belong in the FAQ, the close, or once as a set-up for a short answer; never a run of them.
- Read the headings alone, in order: they should make the argument. A plain label heading is read as the claim line under it. The join test is in `landing-page` → *3. Attach proof to the claim it clears*.

### Eyebrows

A page gets eyebrows in two places only:

1. **Above the hero H1**, naming the category and audience (see Above the Fold).
2. **On feature sections**, where the eyebrow is the feature's name ("Automatic payouts") and the headline under it is the benefit, outcome, or value of that feature ("Partners get paid without you approving each run").

Everywhere else, the heading stands alone. Eyebrows stacked over every section ("HOW IT WORKS," "PRICING," "WHY US") are a template habit and read as AI. Write the eyebrow in sentence case; whether it displays in uppercase is the brand's design choice.

**For detailed section types and page templates**: See [references/copy-frameworks.md](references/copy-frameworks.md)

---

## CTA Copy Guidelines

**Weak CTAs (avoid):**
- Submit, Sign Up, Learn More, Click Here, Get Started

**Strong CTAs (use):**
- Start Free Trial
- Get [Specific Thing]
- See [Product] in Action
- Create Your First [Thing]
- Download the Guide

**Formula:** [Action Verb] + [What They Get] + [Qualifier if needed]

Examples:
- "Start My Free Trial"
- "Get the Complete Checklist"
- "See Pricing for My Team"

### On a Page You Build, the CTA Works

When the deliverable is a built page (HTML, a component, a template), the primary CTA is a control a visitor can use: a link to the destination the brief or brand supplies (a URL, or `tel:` / `mailto:` when that is what the brief gives), or a form's own submit button. A placeholder (`#`, `example.com`, "TBD") is not a destination.

With no destination supplied:

- Link the CTA to a section the page already has, such as its closing "next step" section, and repeat the CTA there
- Keep a form's fields, submit button, and `method="post"`, and don't script a fake success state
- Tell the owner which link or form `action` to swap, in a code comment or the hand-off note, where the visitor won't read it

Never ship the CTA disabled, or beside copy saying the action is unavailable, because you lack a URL. A limit on the action itself that the brief states (a date, a region, a waitlist) is what the visitor can't act without, so it stays next to the CTA. A missing URL is a note for the owner, and never a reason to invent one.

---

## Page-Specific Guidance

### Homepage
- Serve multiple audiences without being generic
- Lead with broadest value proposition
- Provide clear paths for different visitor intents

### Landing Page
- Single message, single CTA
- Match headline to ad/traffic source
- The whole argument for that one act; how it works in detail, limits and data handling are told where they act, unless one of them is what the visitor came for (a private messenger)

### Pricing Page
- Help visitors choose the right plan
- Address "which is right for me?" anxiety
- Make recommended plan obvious

### Feature Page
- Connect feature → benefit → outcome
- Show use cases and examples
- Clear path to try or buy

### About Page
- Every moment, anecdote, name and number comes from the brief; a missing one is `[NEED: founder story]`, never written
- Start in a moment (the first market stall, the day the oven arrived), not a thesis
- Anecdotes or a timeline, never value pillars: "Our values: quality, community, passion" is the weakest about page there is
- Keep failure and luck in when the brief has them
- Founders as people (a trait, a habit), not titles, and only the names supplied
- Values as behaviors with numbers ("We pay growers twice the market price")
- End in a modest present tense, not a vision
- Say how to reach you, and still include a CTA

---

## Voice and Tone

Before writing, establish:

**Formality level:**
- Casual/conversational
- Professional but friendly
- Formal/enterprise

**Brand personality:**
- Playful or serious?
- Bold or understated?
- Technical or accessible?

**Write the voice as two "X, not Y" pairs** ("exact, not cold; sure, not loud"). Then picture it on nine businesses in other trades. If it would suit any of them, push it further toward this client: a voice that fits everyone is the generated default.

Maintain consistency, but adjust intensity:
- Headlines can be bolder
- Body copy should be clearer
- CTAs should be action-oriented

---

## Output Format

For a point edit (Situation C), return only the changed lines with a one-line reason each. Skip the annotations and alternatives below unless asked.

When the request fixes the form of the deliverable (only a complete HTML document, exactly these sections, a table with this many rows), deliver that form and nothing else. An HTML document starts at `<!DOCTYPE html>` and ends at `</html>`, with no code fence, preamble, or commentary around it. Anything else you need to say goes inside the deliverable or in a separate message.

When writing page copy, provide:

### Page Copy
Organized by section:
- Headline, Subheadline, CTA
- Section headers and body copy
- Secondary CTAs

### Annotations
For key elements, explain:
- Why you made this choice
- What principle it applies

### Alternatives
For headlines and CTAs, provide 2-3 options:
- Option A: [copy]. Rationale: [why]
- Option B: [copy]. Rationale: [why]

### Meta Content (if relevant)
- Page title (for SEO)
- Meta description

---

## Related Skills

- **copy-editing**: For polishing existing copy (use after your draft)
- **cro**: If page structure/strategy needs work, not just copy
- **emails**: For email copywriting
- **popups**: For popup and modal copy
- **ab-testing**: To test copy variations
