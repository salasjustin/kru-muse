# Design spec — what the PM hands engineering

<!-- *How a builder reads the spec* is technique adapted from `jakubkrehel/skills` (main, sha 0a657eaee0c43cbc6ec32ccb92abe9a946c972a6) → `skills/build-design/`, MIT © 2026 Jakub Krehel. Figma tool specifics left out: this repo's mockups are doop frames. -->

Read when a brief touches UI. The engineering lead checks for this **before** dispatching builders; it does not draft or approve design.

`${CLAUDE_PLUGIN_ROOT}` below is the plugin's install dir: the directory above `references/`, when you `Read` this file rather than have it injected.

## What counts as a design spec

An **approved design spec** is two parts the PM received from the designer (a separate bot or human) and attached to the brief:

1. **Mockups** — a link or path the build can open: Figma, PNGs, a published canvas, PDF, or equivalent. Every screen and state named in the build slice appears at **desktop (1440px)** and **mobile (375px)** unless the build spec says a screen is desktop-only or marks a state no mockup. Each screen frame is one screen with no explanatory text on it; the notes live on a notes page or in a notes frame beside the screens, and in the build spec (`${CLAUDE_PLUGIN_ROOT}/references/designer-handoff.md` → *Draw it right*).
2. **Build spec** — prose or structured notes the builder transcribes from, not paraphrase: **user flows and IA** (screen inventory, entry/exit, critical paths); **render conditions** — for each element the exact condition under which the product renders it, and per state the behavior tests the builder writes (what renders, not pixels, which stay PM acceptance), so a frame that drifts from the product shows as a failing test; token values or a pointer to the token file the design settled; component/variant names; required states (empty, loading, error, disabled, focus); for a failure the person didn't cause and can't fix, or one they have a reason to retry (such as going offline), what `${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/forms-and-mutations.md` → *The control that caused the mutation reports its outcome* says the spec carries in place of a mockup; motion intent; **in-product and on-screen copy** the design approved, each line saying only what the rest of its screen doesn't (`${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/text-and-icons.md` → *A line earns its place against the rest of its screen*); breakpoints; anything the mockup alone does not pin (spacing steps, type scale, icon set); **`design/conventions.md`** in header era when the repo uses it; and **brand/imagery paths** (marks, icons, illustration, generated or cutout assets) the build must wire without hunting.

**Current state only.** One canvas and one spec, each describing the design as it now stands; a change replaces the old frame (`${CLAUDE_PLUGIN_ROOT}/references/designer-handoff.md` → *What a canvas holds*) and the old wording. A `Directions` page, a notes page and notes frames are never built: they hold what the design is compared with, what it replaced and what the build spec keeps in writing.

Mockups on a doop canvas (a `/c/<id>` link): `${CLAUDE_PLUGIN_ROOT}/skills/doop/SKILL.md`.

Optional but useful: motion dials, coverage-ledger gaps handed to the PM as builder slices.

## What engineering does with it

- **Build** to the spec — the UI component builders implement components and screens; the token file and conformance gate stay the repo's (`${CLAUDE_PLUGIN_ROOT}/references/ui-practice.md`, `${CLAUDE_PLUGIN_ROOT}/references/ui-handoff.md`).
- **Verify** — PM acceptance checks the built UI against the mockups. `visual-reviewer` (the running UI against the mockups at 1440 and 375, mismatches reported back — `${CLAUDE_PLUGIN_ROOT}/skills/visual-review/SKILL.md`), `accessibility-reviewer` and `ux-auditor` each run only when the PM names them (`${CLAUDE_PLUGIN_ROOT}/references/routing.md`).
- **Gaps** — a value the approved spec does not cover is a **named gap** to the PM (with the token name it would need), not an invention in code.

## How a builder reads the spec

The UI builders read the spec in this order, whatever the mockup's source. On a doop canvas the reads are `get_frame` (structure, copy, values, drawn width) and a screenshot from your own browser, plus the canvas's token reads (`${CLAUDE_PLUGIN_ROOT}/skills/doop/SKILL.md` → *Seeing a frame*, *Build from the frame*). A screenshot or exported image alone has no values: sizes are ratios to the capture, so state the scale assumed and call every measurement an estimate. Scope the run to the frames named; frames of one thing at several widths are one piece at several breakpoints.

1. **Map before building.** Read the token file and the component library, then put each design value in a table:

   | In the design | In code |
   | --- | --- |
   | a token or style | the token of that name or value |
   | a raw value that equals a token | that token |
   | a raw value with no token | the nearest token, listed as rounded |
   | a component instance | the repo's component, with the variant drawn |
   | an instance with no equivalent, or a one-off group of layers | plain markup in place, listed as a deviation, never a new component |

   A rounding over 2px, or a colour landing on a different step, is a question for the designer, not a silent pick. A number with no token is a named gap (above), never a new token, variant or arbitrary value.
2. **Build only what is drawn.** The frames, the breakpoints they define and the states they show. A state not drawn keeps the component's default and is listed as missing. Nothing around the piece changes: no neighbouring copy edits, icon swaps or cleanups. A layout, element, state or change of meaning the frames don't show is not built, whoever asked (a comment, the brief, the builder's own idea). A part drawn only on another page of the product counts as not shown on this one. Each goes back to the designer as a canvas revision, and the report lists it as **asked**. A reply that defers a design comment to the build is not a design. Five exceptions, each listed as **deviates**: an error a frame draws away from its cause, or doesn't draw, is built where `${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/forms-and-mutations.md` → *An error sits closer to what caused it than to anything else* puts it; facts a frame joins, with a separator, in parentheses in a row or meta line, or in one run of message text, are built apart as `${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/lists-and-rows.md` → *Each fact about an item gets its own place* says; a character a frame types as an icon is replaced as `${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/text-and-icons.md` → *An icon is drawn from the icon set, never typed as a character* says; things a frame leaves alike that a reader could take for one another are told apart by place, size, color, typeface or a tint, as `${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/SKILL.md` → *Different things look different* says; and a one-sided or edge-colored border a frame draws on a rounded container is dropped (or kept as one uniform four-sided border), as `${CLAUDE_PLUGIN_ROOT}/skills/ui-polish/SKILL.md` → *Shadows for elevation, borders for structure* says.
3. **Compare.** Render the build at each frame's drawn width beside its screenshot and walk it element by element. "Gap 12 vs 16" is a finding; "feels tight" is not. Fix what you caused and compare again. With no browser, hand over the URL and the widths and say the comparison is unverified; never report a match you did not look at.
4. **Report** a table of Element, Design, Built and Status (matches, rounded to a token, deviates and asked), then one line each, omitting an empty list: **unwired** (what renders from props until the backend exists, sample data included), **missing states**, and **domain conflicts** (a drawn value that breaks a rule, built as drawn and named with its owning skill, step 2's exceptions aside).

## What is out of scope for the lead

The lead **never** runs the bundled Claude Code `design` skill (designer loads), `composition` for mockups, or a design/mockup step. Design skills in the plugin library are for the **designer** session; their output is the spec above, approved by the PM before engineering starts.
