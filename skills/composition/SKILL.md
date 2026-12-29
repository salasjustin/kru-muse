---
name: composition
description: "Composition — how a screen's parts relate (grouping, hierarchy, alignment, width) and the craft of choosing values (color, type, depth, finish). Load when drafting mockups (designer), laying out a screen in code (UI builders), or checking layout that reads flat or cluttered."
user-invocable: false
---

A token file says which gaps, inks and weights exist. It never says which gap goes *between* two things and which goes *inside* one, so a screen built entirely on-system can still read as one undifferentiated stack. This skill carries that half — the **relations** between values — and, for the turns where values are being chosen at all, the craft of choosing them.

Two kinds of file, and the kind decides who loads it:

- **Relations** hold on any token file, so they bind every screen, every seat that composes one, every turn, except where the repo's system sets a layout or hierarchy relation in writing (below).
- **Values** are craft for the **designer's** work — choosing a palette, a type set or a shadow when drafting mockups or a system-change preview. Where a settled system exists in the repo, its token file answers every value question in engineering and these files stay closed; a value it lacks is a **named gap**, never one picked from here.

## The index

| About to | Load |
|---|---|
| lay out any screen, section or card — draft a mockup, build one, check one | `reference/layout.md` · `reference/hierarchy.md` · `reference/text.md` |
| place a photo, an icon at a new size, a screenshot, a user upload, text over an image | `reference/media.md` |
| draft visual directions from nothing — where to start, personality, what to leave undrawn on a page or an app screen (designer) | `reference/directions.md` |
| choose colours: a palette, a ramp, greys, colour on colour | `reference/color.md` |
| choose depth: shadows, raised and inset surfaces, layering | `reference/depth.md` |
| choose type: faces, a scale, line-height, tracking | `reference/text.md` → *Choosing type*; the exact values are `typography`'s |
| add finish to a plain but correct direction | `reference/directions.md` → *Finish* |

## A relation the repo's system sets in writing wins

The entries in `reference/layout.md` and `reference/hierarchy.md` are for relations nobody has set. Where the repo's design system sets one in writing (a gap, an indent, a group's edge, a width, a type size, which part leads), a screen that draws it as written passes: record the value and where it is written.

- **Counts:** a rule for that part or that relation, in a shared component, a shared stylesheet, the ledger or a written note such as the repo's `## Design system` section.
- **Doesn't count:** a value that only sits on the repo's scale; one screen's own CSS; room left over when a shared row stretches (`justify-content: space-between`) and nothing written says where its parts sit; a line a shared component or stylesheet draws between groups, or an edge it draws round one, with nothing written asking for it; a rule added by the work being checked, or by the mockups, design notes or build spec made for it; any rule of the system itself, when the system or one of its parts is what's being checked. Its written values are then judged like drawn ones, and each miss is a finding against the system.
- **Only one side written:** where an entry compares two gaps, or two texts, and the system sets one, that one alone passes nothing: change the other. A part whose place the system sets, such as a switch at the right edge of its row, has no gap to compare.
- **A written rule that breaks an entry** is reported once to the system's owner, with its source and the entry, not once per screen, so it can be fixed where it is set.

The entries on what a person can reach, read or operate (source order, keyboard, a cue for hidden content, meaning without colour) hold whatever the system says.

## The pass

Run it on every artboard before mockups publish to the PM (designer: `${CLAUDE_PLUGIN_ROOT}/references/designer-handoff.md`), and on any screen or section whose layout a UI builder touches before a build returns — a string fix, a token swap or a handler change skips it.

1. **Outline the groups before placing anything.** Write the screen as a tree: page → section → group → item → part (a label and its box, a title and its meta, an avatar and its name). Every node is something the reader should perceive as one unit.
2. **Give each depth of the tree its own space tier, strictly larger going outward.** Part-internal < item-internal < between items < between groups < between sections. A tier is a step on the repo's space ladder; two adjacent depths never share a step. Two exceptions have measures of their own in `layout.md`: the gap between two neighbours of one set that each have a visible edge, such as bordered cards, which is small (*Groups with an edge of their own sit close together*), and three gaps inside a row (the **Check** of *The space around a group is larger than the space inside it*). That second entry also sets the row limit, how far apart one group's rows may sit.
3. **Rank before styling.** Name the primary action per view (or none) and the reading order of the text; `hierarchy.md` spends that rank.
4. **Pick each step by its neighbours.** Guess a step, then try the one either side; two of the three usually look wrong at once. When an outer one wins, re-centre on it and compare again.
5. **Check the draft against every entry in the files the index mapped.** Measure a page against the header it sits under, also when the header is another file or somebody else's (`layout.md` → *The page sits on the header's side edges*).

**Done when** every node in the tree has a gap to its siblings at least twice any gap inside it (step 2's exceptions pass their own measures instead, and no gap inside a card's visible edge, its padding included, is compared with one outside it), and no rows that the row limit measures sit past it, or the gaps are the ones the repo's system sets in writing; table cells pass the column check in `layout.md`; no view has more than one distinct primary action; and every entry in the loaded files has been checked against the draft.

## Owned elsewhere

- **Whether a ladder has a rule for each step** — `design-system` (`audit`).
- **How a component behaves** — `ui-patterns`.
- **Charts and their colours** — `dataviz`.
- **Words on the screen** — `ux-copy`, and `ui-patterns` → `reference/text-and-icons.md` for which prose earns a place.
- **Whether a rendered state breaks, ambiguous grouping included** — `visual-reviewer`.
