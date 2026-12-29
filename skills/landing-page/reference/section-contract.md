<!-- the zig-zag line in *Who reads it* is adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/gate.md` and `references/layouts.md`, MIT © 2026 Leonxlnx. -->
# section-contract — the deck two agents mount

The output shape of `SKILL.md` → *7. Return the deck*.

## Who reads it

- **the designer** (standalone session, not the engineering lead) draws mockups around these strings. It needs the real copy, at real length, in final order — a wireframe drawn around lorem sizes to a different page.
- **the UI builder** mounts the strings verbatim into components, save a character typed as an icon (`ui-patterns` → `reference/text-and-icons.md`).

The deck's order is not a layout. Three or more sections in a row drawn as text beside a picture, swapping sides, is the template zig-zag; the designer changes a section's form before the third (a full-width picture, a list, a quote, a change in width) and keeps its rank. How the designer spends `rank` and `show`: `drawing-the-deck.md`.

The deck is machine input, so it carries no rationale, no annotations and no alternatives: those are for a person, and belong in the return's prose. Two headline options in a deck is a decision handed to an agent that has no basis to make it.

## Two load-bearing properties

**The deck is a closed set.** It is the whole page: what is in it ships, what is not in it does not exist. A slot with no string comes back as a **named gap**, so that the builder mounts it empty rather than writing text to fill the hole. Asked for part of a page, the deck holds those sections, and each section next to them marked `context: true`.

**It is a contract, not annotated prose.** Every field is there because a downstream agent consumes it (the last column below). A field nothing downstream reads is prose and belongs in the return instead.

## Shape

```yaml
page: <slug>
path: <url path>
argument: <one line: who should do what, because of what they already believe or want (SKILL.md, The argument)>
placement:                      # SKILL.md step 1
  awareness: <one stage; on a mixed page, the widest it serves>
  sophistication: <1-5>
  evidence: <what placed it, or the gap>
position:                       # reference/positioning.md
  category: <the frame>
  alternative: <what they do instead>
  differentiator: <what this has that it doesn't>
  core: <the whole job, first step to last, then the parts it can't be done without, each by what it does; none on an about page>
  connections: <the products visitors already use that it links to, or none>
  platforms: <the platforms `positioning.md` says to name; left out when there are none>
tone: <how the page should feel, in the owner's words, else the brand's, and whose they are; with neither, `serious` where people trust it with money, health or legal matters, else `gap`>
budget: <section count and the price/risk/temperature that set it, or `the live page's` with each structure change the owner accepted; visible words, beside the live page's where there is one>
gaps: [...]
sections:
  - id: <stable slug>
    rank: <1 for the hero only; then 2 to 4, never smaller than the section above, the close aside>
    context: true               # only on a neighbour, when the deck is part of a page
    job: <what this section does for the reader>
    claim: <the one assertion it asserts>
    proof: <the evidence attached to that claim, with its source — or `show`, or `gap`; a list when the copy states other facts>
    show:                       # or null
      seen: <the subject, how it starts, what changes, what it ends as; in software, the screen first, then each part of the system behind it; for a symbol, the thing and the idea it stands for>
      still: <the one frame that proves the claim alone; left out when nothing changes>
      plays: true               # at most one on the page (SKILL.md step 4); left out elsewhere
      source: <the screen, file, photo or stated fact it is made from — or `symbol`, or `gap`>
      alt: <what the picture tells someone who can't see it, or "" when the copy beside it says the same>
    copy:
      <slot>: <verbatim string>
    cta:
      label: <verbatim button text>
      href: <destination>
    secondary_cta:              # same two fields; left out on most sections
notes:                          # SKILL.md step 4; left out when no claim has a condition
  - n: <the number its mark carries, in reading order>
    text: <verbatim, one or two plain sentences>
    source: <where the condition is written>
```

| field | what it is | what downstream does with it |
|---|---|---|
| `argument` | the one act and the visitor's own reason for it | the designer draws for it, the check of the drawn page holds every section to it (`drawing-the-deck.md` → *Check the drawn page*), and a later edit has to stay consistent with it |
| `placement` | the stage and level the deck was built for | the designer knows when the hero is carrying identification instead of the position |
| `position` | the settled position the headline was cut from, with the product's parts sorted (`positioning.md` → *Sort the product's parts*) | nothing mounts it. The hero's picture and what the outside readers say the product does are checked against `core` (`drawing-the-deck.md`), and a later edit has to stay consistent with all of it |
| `tone` | two or three words for how the page should feel, and whose they are | the designer holds the type, corners, section shapes, pictures and wording to it, and the drawn page is checked against it (`drawing-the-deck.md` → *Check the drawn page*) |
| `budget` | the section count and why, and the page's visible words (`SKILL.md` step 5) | a section added later has to displace one, and a line added later shows in the count |
| `id` | stable slug, never renumbered | the anchor, the component name, the gap's address |
| `rank` | how loud the section is against the others, from its place (`SKILL.md` step 6) | the designer spends it by `drawing-the-deck.md` → *Spend the rank* |
| `context` | a section already on the page beside the ones asked for: its `id`, its headline, and a `rank` read from its code (heading size, picture, ground); a guess goes in `gaps` as `assumed` | the designer draws its edge and judges the ranks against it; the builder leaves it as it is |
| `job` | one clause, reader-facing. When the section is the one worry step 3 allows, or the owner ordered it, say so here | the section's form |
| `claim` | the single assertion — the step-3 chain, one link per section. `null` only on a live section that makes no claim, or on a close, whose `proof` is the source of the fact it holds (`SKILL.md` step 5) | a section with two claims is two sections; on a live page that split is a structure change, and until it is accepted `claim` holds both. On a new page the hero's one claim is the job `selector.md` gives it, put as an assertion. Where that job is the mechanism or the differentiator, the claim is the position, and what this is and what sets it apart count as one. At sophistication 5 the claim is the identification `selector.md` asks for instead |
| `proof` | the evidence, **with its source**, or the literal `show` when the picture is the evidence (a symbol never is), or `gap`. A fact in the copy that the claim doesn't rest on, such as a fee, is a further item with its own source | the designer places it inside this section, beside the claim |
| `show` | what the visitor sees happen (`SKILL.md` step 4). In the hero (on a page that opens on the problem, in the section that brings in the product), `seen` names each core part the picture holds where it does its share. `null` when nothing can show the claim: the section stays type. A form or a list the visitor works in the hero has only `seen` and `source`. A real screen nobody has captured yet is named in `source`; `gap` is for a picture the product can't give | the designer draws it or orders it (`drawing-the-deck.md` → *Who makes the graphics*); the builder mounts `alt` |
| `copy` | slot → verbatim string. Slots are whatever the section has: `eyebrow`, `headline`, `subhead`, `body`, `items[]` (in a range each has its `name`, then either `more`, the line it shows when open, and its own `show`, or a `cta`; one has `open: true`, and the section's `show` is left out; a range that is a list has only a `name` and a `line` for each, both in sight), `questions[]` (each a `q` and an `a`; the answer is drawn closed), `example` (the `Example` tag on a picture). Words inside a product screen that is only shown are the product's own and stay in `show`, while the labels and prices of a form or a list the visitor works are slots here; code the reader copies is a `code` slot, taken from the docs or a tested call. `[^1]` after a claim is the mark of note 1. The mark is a link, so it never sits in a string that is pressed itself (a button, a tab, the `name` of an item that unfolds): the claim and its mark go in a line beside it, or in the text it opens | mounted character-for-character, each `[^1]` as its mark (`drawing-the-deck.md` → *Draw the notes*) |
| `notes` | the conditions on the page's claims, by number. A claim that comes back keeps its number. The list is no section: it has no rank, and its words are counted apart | one numbered list right above the footer |
| `cta`, `secondary_cta` | `label` + `href`, only where the section has one. The hero's button that comes back alone at the end (`SKILL.md` step 5) is the last section's. The second is for a visitor not ready for the first. Where each entry in `items[]` has its own action (a button per plan, a link per audience), the entry carries its own `cta` with the same two fields | wired; the second is drawn quieter |

## Worked example

```yaml
page: teams-upgrade
path: /teams
argument: "Someone answering shared mail should add their team, because a customer should get one answer, not two or none."
placement:
  awareness: product-aware
  sophistication: 3
  evidence: "linked only from the in-app 'invite a teammate' banner"
position:
  category: "shared inbox"
  alternative: "a forwarded mailbox plus a Slack channel"
  differentiator: "assignment state lives on the message, not in a second tool"
  core: "customers' mail gets one answer each: the list everyone shares, the thread, and an owner on the message"
  connections: none
tone: "calm, exact (the brand's)"
budget: "4 sections — $12/seat/mo, cancel anytime, warm in-app traffic; 61 visible words"
gaps:
  - field: sections[mechanism].proof
    need: "one customer's count of double or missed replies from a forwarded mailbox, with the customer's name"
    effect: "the claim that forwarding loses ownership ships unproven"
sections:
  - id: hero
    rank: 1
    job: "name the thing they already came for, and the mechanism that makes it different"
    claim: "a shared inbox where picking a teammate puts the owner on the message itself"
    proof: show
    show:
      seen: "one customer thread in the shared inbox, unassigned; a teammate is picked in the thread; the thread and its row in the list now carry their name"
      still: "the thread with its teammate menu open and one name ticked, that name already showing on the thread and on its row"
      plays: true
      source: "the inbox at /inbox, with sample conversations"
      alt: "A teammate is picked in a customer thread, and the thread and its row in the list then show their name."
    copy:
      headline: "Give every message an owner."
      subhead: "A shared inbox for the whole team, with no forwarding and no second tool."
      example: "Example conversation"
    cta:
      label: "Add my team"
      href: "/settings/team/new"
  - id: mechanism
    rank: 2
    job: "show the alternative failing, so the differentiator has something to be different from"
    claim: "a forwarded mailbox loses ownership the moment two people open it"
    proof: gap
    show:
      seen: "the same customer email in the forwarded mailbox, with two different replies under it from two teammates"
      source: "drawn from the position's alternative, with sample messages"
      alt: "One customer email, with two different replies from two teammates."
    copy:
      headline: "Forwarding tells everyone. It tells no one whose it is."
      example: "Example conversation"
  - id: objection
    rank: 3
    job: "clear the one worry that stops most upgrades: losing the mail they have"
    claim: "the conversations you have now stay where they are"
    proof: "team setup docs: existing conversations stay in the inbox"
    show: null
    copy:
      headline: "Nothing moves."
      body: "Every conversation you have stays in the inbox."
  - id: close
    rank: 2
    job: "repeat the action, with its price"
    claim: null
    proof: "pricing and billing terms: $12 a seat a month, cancel in settings, the plan runs to the end of the period"
    show: null
    copy:
      headline: "Add your team for $12 a seat a month."
      body: "Cancel any month.[^1]"
    cta:
      label: "Add my team"
      href: "/settings/team/new"
notes:
  - n: 1
    text: "A canceled team plan runs to the end of the period you paid for."
    source: "billing terms"
```

Four sections, because the visitor is product-aware and the price is low and reversible: no problem section — they arrived feeling it — and no social-proof bar, because it would back a claim that hasn't been made yet. The hero loses its explanation of assigning, because the picture does it; the second section loses its whole paragraph for the same reason. The one worry has nothing to show and stays type: a heading and a line. It has a section because the support log shows it is what most people ask before they give up, and the return says so. People also ask who can read the old conversations, but that stops few of them, so the page leaves it out. The return names the screen that says it: the one where teammates are added. The close rises above the worry, and stays below the hero.

## Naming a gap

```yaml
gaps:
  - field: sections[pricing].copy.tiers      # the exact address
    need: "the tier names, their prices, and what's in each"
    effect: "the comparison table has no rows; the section mounts with a heading only"
```

`field` addresses the slot, `need` says what fact would fill it and who has it, `effect` says what ships wrong without it. Where the deck went ahead on a guess, `assumed` holds it.

**A gap blocks its claim, not the deck.** The run finishes: the section ships with the slot empty and the gap named, or — where the claim cannot stand unproven — the claim is cut and the section with it, and the gap records that a section was removed. Both are outcomes on a new page; on a live one the live string stays until the owner answers. The missing fact is never invented.
