# Designer handoff — mockups, build spec, PM approval

For the **designer** (standalone bot or human) using kru's design skills — the bundled Claude Code `design` skill (designer loads), `composition`, `design-system`, `design-gallery`, `landing-page`, `ux-principles`, `user-research`, `research-synthesis`, `ux-copy`, `ui-patterns`, `brand-marks`, `algorithmic-art`, gen-asset tooling (`scripts/asset/`), motion skills, and related references. The engineering lead does not run this workflow or dispatch design seats.

<!-- *References are looked at, never remembered* is adapted from `emilkowalski/skills` (main, sha 82d613b) → `skills/ui-research/SKILL.md`, MIT © 2026 Emil Kowalski. -->

`${CLAUDE_PLUGIN_ROOT}` below is the plugin's install dir: the directory above `references/`, when you `Read` this file rather than have it injected.

## Your output to the PM

When the design is ready for build, hand the PM a single package they can attach to an engineering brief (`${CLAUDE_PLUGIN_ROOT}/references/design-spec.md`):

1. **Mockups** — on a doop canvas, the canvas link, or a frame link for one screen (`${CLAUDE_PLUGIN_ROOT}/skills/doop/SKILL.md` → *Seeing a frame* has both forms); the reviewer opens and comments on the canvas itself, so the frames are not exported or attached as images. Off a canvas, a link or export path. Either way at the viewports engineering will check (**1440** and **375** minimum). A picture that plays is handed over playing (`${CLAUDE_PLUGIN_ROOT}/skills/landing-page/reference/drawing-the-deck.md` → *Draw the show*).
2. **Build spec** — everything a builder needs without guessing: **flows and IA** (screen inventory, journeys, conventions corpus / `design/conventions.md` when the repo uses it), tokens (or explicit mapping into the repo's token file), components and variants, states per screen, **the decisions no frame shows** (`${CLAUDE_PLUGIN_ROOT}/skills/designer/SKILL.md` → *What and why, before anything*), each with the why-list line it serves and the frames it belongs to, motion notes, final in-product copy on the design, breakpoints, and **asset paths** (marks, icons, imagery, video or generative art exports).
3. **Part map** (`${CLAUDE_PLUGIN_ROOT}/skills/designer/SKILL.md`, step 3) — the design notes first (the note each step of `${CLAUDE_PLUGIN_ROOT}/references/design-playbook.md` asks for, the why list opening step 1's), then each element drawn on the picked screens tied to the why-list line it serves and its ledger row or class, each icon to a glyph on the repo's list, additions listed with reasons; then the **reflect-design list** (`${CLAUDE_PLUGIN_ROOT}/skills/reflect-design/SKILL.md` step 6) of what the designer's own look-back measured, fixed and left open, opening with the pass line that says whether it covered every frame, then the **data range**: one line per record shape and per layout the page can take, naming the frame that shows it, or the build-spec line that carries it where the spec marks it no mockup.
4. **Approval line** — left for the PM to add once the PM (or owner) signs off; from then on engineering treats the spec as authoritative. It settles what was chosen, not whether a frame passes: a miss a later check finds is still reported, and the canvas is revised first.

Working files (artboards, `canvas.json`, images) stay **local and uncommitted** beside `.design-work/` in the repo or in the designer's store — they are inputs to the mockups, not something the lead serves or commits. Only the package above and the rest of the final message (`${CLAUDE_PLUGIN_ROOT}/skills/designer/SKILL.md`, step 5) cross to the PM.

## Match the existing app

On any canvas, in a brownfield repo, draw with the repo's design system: its token values, closed lists and closest screens. Its components and ledger come in at the part map, after the drawing (a library finish run places components once a layout is picked: *Doop component library*). Say in one line what you matched.

## Draw it right

Sweep every frame for these before the final message, layouts that weren't picked aside:

- **Slop** — a label that repeats what the control or picture already says, duplicated information, decoration that carries nothing, a span drawn as a control, a stray or empty element, invented placeholder wording.
- **The generic AI look** — the visual, type, layout and content defaults a model draws to "look designed", and a canvas that could be any product's: `${CLAUDE_PLUGIN_ROOT}/references/ai-tells-design.md`.
- **The parts people notice** — stats, footers, graphics — get the best reference you can find and the real thing built: grouped, complete, illustrated. For a new screen, look before the first frame at how two or three strong products show the same job (on doop, `search_inspiration`; when it is not set up or finds nothing, open two or three named products' public pages in your own browser) and note what each puts first; they inform the layout comparison below, and nothing is copied. For a marketing page, which pages to open and what to take from them: `${CLAUDE_PLUGIN_ROOT}/skills/landing-page/reference/drawing-the-deck.md` → *Start from strong pages of the same kind*.
- **References are looked at, never remembered** — a value or behaviour recalled from memory ("their menu opens in 150ms") is where to look, not a finding. For an interaction question, cover four kinds: two or three products known for this job, one from elsewhere with the same problem (the OS, a native app, a physical object), one open-source implementation for exact values and edge cases, and the WAI-ARIA APG pattern for keyboard and focus. Note each one's states, keys, motion and words, and how you know (measured with `getComputedStyle` or `document.getAnimations()`, read in source, documented, or seen). What everyone does is a convention to keep; where they split, follow the side whose constraint you share; take a detail's reason, not its look. End on one recommendation.
- **Real data** — the main frames are drawn on the product's real records, and a list's rows together show every shape in the why list's data range, each designed to read as what it is (`${CLAUDE_PLUGIN_ROOT}/skills/designer/SKILL.md` → *What and why, before anything*).
- **First read** — run `${CLAUDE_PLUGIN_ROOT}/skills/reflect-design/SKILL.md` step 1's structure measure and its first-read test on every frame, state frames (empty, error, loading, a sign-in step) included, before you call it drawn, not only in the final pass.
- **The whole page after a part changes** — adding, removing or enlarging a part of a finished page changes the room around it. Draw the whole page in every layout the change reaches, and run the bare-space measure (`${CLAUDE_PLUGIN_ROOT}/skills/reflect-design/SKILL.md` step 1) on each of those frames.
- **Composition on every artboard** — run `composition` → *The pass* on every artboard before publish, on any canvas; steps 6 to 8 of `${CLAUDE_PLUGIN_ROOT}/references/design-playbook.md` do its grouping, ranking and fit, and its last check reads the entries they don't open; past the entries the playbook names, load its values files only when choosing a palette, type or depth (bootstrap or system change).
- **Only what the product renders** — a frame shows an element only in the state where the product renders it; each element's condition and the per-state tests go in the build spec (`${CLAUDE_PLUGIN_ROOT}/references/design-spec.md`).
- **A frame is one screen** — the product as it renders at that width, in one state, theme and mode. A component is drawn in use on a realistic page of the product (a badge in a campaigns list, a "Saved" button in a settings form), never on its own unless the brief asks. Nothing on the frame explains the design: no title block, lede, caption, class name, state label or annotation outline. A state the screen can't show alongside another gets its own frame of the same page, named for the state ("Settings, saving"). Notes go on a notes page, or a notes frame beside the screens, naming the screen frames by id, and the build spec keeps them.
- **UI over prose** — a label or line that says what the UI could show (what an item is, its order, its role, a rule) is cut for the mark, position, tag or control (`${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/text-and-icons.md` → *A fact the interface can show is shown, not written*). Every line left, an error, confirm, empty or success state's included, says only what the rest of its frame doesn't (same file → *A line earns its place against the rest of its screen*).
- **Official brand marks** — a third-party brand is its owner's published mark in its own colours, never redrawn, a lookalike or greyed (same file → *A third-party brand appears as its owner's published mark*).
- **Status on the first line** — a status, badge, count or icon beside text that can wrap sits on that text's first line (`${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/text-and-icons.md` → *A mark beside a label aligns to the label's first line*). At least one 375 frame shows a wrapped title with its badge on the first line.

## Compare layouts before finishing one

A single layout, refined, is never compared with anything, so its first weakness ships. A new screen, a redesign, or a screen whose main layout the brief doesn't settle gets this; a revision round, and a change the brief settles (copy, a control), skip it.

- Before any detail, in gray at the end of the playbook's step 5, draw 2 or 3 genuinely different layouts of the screen's main state at the width its primary audience uses (`${CLAUDE_PLUGIN_ROOT}/skills/composition/reference/layout.md` → *The primary audience's frame is drawn first*), on the real data. Different means a different structure (table against cards against a split view), not a different spacing. On a marketing page that is already live, the layouts differ in how each section shows its point: its sections and their order hold unless the owner chose otherwise (`${CLAUDE_PLUGIN_ROOT}/skills/landing-page/SKILL.md` → *The method*).
- Compare them as the playbook's step 5 says: read each one cold, then walk the path through it as the person. Pick one with a reason from the why list, and finish only that one.
- The others stay on a `Directions` page, one line each on why not, until the PM approves the screen. Where the brief itself asks for a quick comparison in local files, they stay as files beside the pick, and the return gives the same line for each. A pick that turns on a product call goes to the open questions with a recommendation.

## Compare looks before drawing a whole marketing page

A page can pass every check and still be one its owner dislikes, and after a full page that costs the most. For a new marketing page, or a redesign whose look the owner hasn't settled, the first run ends at two looks:

- Draw the hero and two or three sections in each, at 1440 and at 375. Both fit how the page should feel (playbook step 4), and they differ in how the pictures are drawn, the type, the density and the layout, as far as the brand's system leaves them open, not only in color; the sections, their order and their words are the same. Both are finished frames, art that somebody else is making aside, and until the owner chooses, both count as picked: the look-back walks and fixes both, the outside readers judge both, and neither goes on the `Directions` page.
- Say which one you recommend and why. Outside readers tell you what a picture says and what is broken (`${CLAUDE_PLUGIN_ROOT}/skills/landing-page/reference/drawing-the-deck.md` → *Draw the show*); which look they like better decides nothing. What they called the company goes to the owner word for word, with the two looks: "a children's savings app" is a warning about a page that should feel like a bank. The PM takes the choice to the owner.
- The rest is drawn in the look the owner picks, with what they said about it applied to every section.
- **When the owner dislikes the whole look, start again** from the brief and the owner's words, with a designer who didn't draw it. Fixing only the parts they pointed at keeps the look they turned down.

## What a canvas holds

Whoever opens the canvas takes the frames on its pages for the design, so each frame off the notes pages has one of these reasons to be where it is:

- **It is the current design:** a screen in one of its states, widths, themes or data shapes, or for one of its audiences, or a part or board the brief asks to see on its own. Its notes, and a mark or picture the package hands over, belong with it. A screen, part or board the design leaves alone, or a screen that has shipped from this canvas, is the current design too, until this design replaces it.
- **It is waiting for a choice.** Layouts and directions that were never picked sit on the `Directions` page until the PM approves the screen they were drawn for, and the first run after that approval begins by moving them as below, and removes the page once it is empty. A marketing page's two looks stand beside each other until the owner picks one, then the other joins the `Directions` page.
- **The brief or the owner asks for a before and after.** Today's screen then sits on the `Directions` page, named as today's, until that approval. When a comment on it asks to change the screen, the change goes on the design. It is a picture of the running product, in the same state and at the same width as the frame it is compared with, never put together from the code's class names; with no way to open the product, ask the PM for the picture. Without that request, a screen this design changes isn't also shown as it is today, since the product shows that.

**Any other frame moves to a page named `Notes · old designs`, the last on the canvas:** one the current design replaces, a changed screen as it is today, a second copy, a leftover draft. Never delete it, since a deleted frame can be gone for good. Where there are no pages, a section or folder of that name does the same. Where you can, change a frame in place instead, a person's sketch aside, so that its comments and links stay on the current design.

- The move changes nothing on the frame, so a sign-off, somebody else's hand in it, or a brief that forbids deleting doesn't stop it. The final message names each frame you moved, with why it no longer belongs.
- Nothing on that page is built, checked or changed again. What a comment there asks for goes on the frame that replaced it.
- When the owner turns the new design down, it trades places with the old frames.
- A frame with none of those reasons that a person drew and this design doesn't replace, such as a sketch of something it doesn't draw, stays where it is, and so does one whose purpose you can't tell. Name each to the PM.

## Canvas and the bundled Claude Code `design` skill (designer loads)

**No `design` skill and no doop tools:** the bundled skill needs Claude Code v2.1.265 or later and a session where artifacts are available (the conditions: [artifacts → Availability](https://code.claude.com/docs/en/artifacts#availability)), and `disableBundledSkills` turns it off. A session with neither it nor doop tools to draw on (a canvas the brief names, or one this run creates) stops before the first frame and tells the PM in the final message that the design needs one of the two; it does not substitute loose HTML or PNGs for mockups.

Invoke the bundled Claude Code `design` skill (designer loads) for artboards and publish:

- **Directions at bootstrap, screen mockups after** — 2–4 genuinely different directions when the look is unsettled, on one real screen that has passed the playbook's step 9; draw in the system's values once a system exists. Directions compare the look (a marketing page's as *Compare looks before drawing a whole marketing page* says); *Compare layouts before finishing one* compares how one screen is laid out, in the system's grays. Once one is picked or recommended, the others go on the `Directions` page as well.
- The **screen inventory** drives the artboard list — every screen and state gets a frame at the viewports the brief names, except states the build spec marks no mockup.
- Marketing pages: draw around the **SECTION deck** from engineering's `conversion-copywriter` (via the PM) at real length, not placeholder copy. Its `show` says what is seen in each section and its `rank` how loud the section is; both are spent and checked as `${CLAUDE_PLUGIN_ROOT}/skills/landing-page/reference/drawing-the-deck.md` says.
- **Research and IA:** load `user-research` / `research-synthesis` when the brief needs discovery; the playbook opens `ux-principles` and `ux-copy` at the steps they belong to.
- **Marks and imagery:** settle first who makes the team's graphics; where someone does, you order them and draw no final art (`${CLAUDE_PLUGIN_ROOT}/skills/landing-page/reference/drawing-the-deck.md` → *Who makes the graphics*). What is yours to make: `brand-marks` for SVG marks and rasters; `scripts/asset/run.sh gen-asset` for generated or cutout assets; `algorithmic-art` for parametric art when that fits the brief; on a page with a deck, only where a `show` names it.
- **Motion:** decide it from *Motion* (below).
- **Coverage ledger** (`design-system.md` beside the token file): run `design-system` `audit` first, then element × state rows; report gaps as the builder's next slices, never as values you invent in the repo.

Mockups on a doop canvas (a `/c/<id>` link): `${CLAUDE_PLUGIN_ROOT}/skills/doop/SKILL.md`.

## Motion

<!-- a short reading of `skills/motion/`, whose values these are; change a value there first. -->

**The product's own design system wins over this section**: its times, its curves, and whether things close faster than they open. What it settles for one thing in a row holds for the rest of that row. Where it settles nothing in a row, take the table's time, moved to the nearest of the product's own (the shorter on a tie), on the curve the product uses for that kind of movement. With no motion of its own, the product takes the table as it is.

| What moves | Opens or changes | Closes or changes back | Curve | Reduced motion |
|---|---|---|---|---|
| Color, fill or edge: hover, chosen | 150ms | 150ms | `ease` | The same |
| Tooltip, popover, menu, select | 200ms | 150ms | `ease-out` | Fades in place |
| Dialog or panel, with the dimmed layer behind it | 250ms | 150ms | `ease-out` | Fades in place |
| Sheet or drawer from the screen's edge, with its layer | 300ms; 500ms across a phone's full width | 200ms | `ease-drawer` | Fades in place |
| Toast | 400ms | 150ms | `ease` | Fades in place |
| Small part that slides or turns: switch thumb, chevron, tab indicator, a row moved by a sort | 250ms | 250ms | `ease-in-out` | Lands at once; its color still fades |
| Accordion, or anything that changes size in the page | 250ms | 150ms | `ease-out` | Takes its new size at once; the content fades in |
| Icon that swaps for another on a rare change, such as copy to copied | 200ms | 200ms | `ease-out` | Fades, with no scale or blur |

`ease-out` is `cubic-bezier(0.23, 1, 0.32, 1)`, `ease-in-out` is `cubic-bezier(0.77, 0, 0.175, 1)`, `ease-drawer` is `cubic-bezier(0.32, 0.72, 0, 1)`, and `ease` is the browser's own.

- **Direction:** a popup fades in and grows from `0.97` out of what opened it, a dialog does the same at its own center, and a sheet or toast slides in from its edge. An icon that swaps cross-fades, from scale `0.9` and `4px` of blur.
- **Moving together:** a part that moves with another takes that one's times and curve, as an accordion's chevron does. A fade under reduced motion takes its row's times.
- **Never animates**, unless the product's system names that case: anything started from the keyboard (a tab's indicator may still travel), a menu or palette opened many times a day, the rows and height of a list after a filter, a search, a page change or a sort that brings in other rows, the focus ring, a theme change, and a control's state as the page first loads.
- **A press looks the way the product already does it.** Where it has no press yet, the button scales to `0.97` over 160ms on `ease-out`, and a change of color does the same job under reduced motion.
- **What changed still shows with the motion gone**, as a color, an icon or a word.
- **The build spec** gets one line per thing that moves, with its row's values and the why-list line it serves. Motion that serves no line is cut.

Anything else that moves, such as a spinner, a number that changes, a tab's content, a drag, a staged entrance or a card that grows into its dialog: read the one section of `${CLAUDE_PLUGIN_ROOT}/skills/motion/SKILL.md` that covers it, and the reference file it links. Motion tied to scrolling: `${CLAUDE_PLUGIN_ROOT}/skills/motion/reference/scroll.md`.

## Doop component library

Where the repo names a library, the workflow above runs with these changes; the steps are in `${CLAUDE_PLUGIN_ROOT}/skills/doop/reference/component-library.md`.

- Screens are drawn in layers, and the part map ties each drawn element to a published component or lists it as an addition. A published component the repo has moved past is an addition with the reason "library out of date".
- The final message of a screen run adds a drift note naming each such component and what differs.
- The build spec's component rows name the repo's code: the library is a copy, and the builder reads the repo.
- A brief with the library finish line (`${CLAUDE_PLUGIN_ROOT}/skills/designer/SKILL.md` step 1) also has the picked layout's standard pieces placed from the library, as `${CLAUDE_PLUGIN_ROOT}/skills/doop/reference/library-finish.md` says. That run can end at the layouts, for the PM to pick one.

## A change reaches every frame it is about

For each change asked for, in the brief, a message or a comment:

1. **Say what it is for,** in one line that keeps the thing it is about (orders, a guest's time) and leaves out the screen it was asked on, which is only where somebody noticed, unless the ask is for that screen only. "Show the guest's own time", asked on a booking page, is for every time a guest reads, so the reminder email takes it too.
2. **List every frame that line is true of,** from what each frame shows and not from its name: every tab and state, both widths, each audience's view, and shared parts such as headers, cards and borders. A frame on the `Directions` page stays as drawn, unless the change was asked on it since the last pick. A picture of today's screen, or a frame you only name to the PM, always stays as drawn.
3. **Change all of them in this round.** A frame a person has signed off takes only what this round asks for; an earlier change it missed is named to the PM. Any other frame on that list that keeps the old form has its reason in the design notes.

The same holds with nothing asked: one kind of fact or part takes the same form and the same detail on every frame of the current design that shows it (each of a marketing page's two looks by itself), unless what the person needs on that frame differs, as a list needs less than the page behind it, or the width has no room for it. Where a frame you draw differs from a screen the design leaves alone, or from a frame a person has signed off, yours changes, unless the repo's system or a change asked for has moved past that one. Any difference such a frame is left with is named to the PM.

## Revising from comments

A run briefed to revise from a doop canvas's comments leaves `resolve_comment` to the PM, who checks the round on the server.

- Read every comment on the canvas with `get_comments`, open and resolved. A resolved comment is a standing rule for this canvas.
- Each comment that asks for a change goes to every frame it is about (*A change reaches every frame it is about*), not only the one the pin sits on.
- A comment that changes what a screen shows (a layout, an element, a state, a change of meaning) is drawn in this round, never left as a note for the build: a design that exists only in the build was never designed or reviewed as one. A comment that is no design change (a bug, a build question) is answered in the `comments` list.
- The final message gets a `comments` list: one line per comment, with the frames it changed, or why it applies to only one.

## Questions and approval

You talk to the **PM**, not the engineering lead. Decide what you can answer yourself, and say the choice in the spec. Only a question the PM alone can answer (a direction pick between real options, a copy gap nobody has the facts for), or a finding the look-back sends to the open questions (`${CLAUDE_PLUGIN_ROOT}/skills/reflect-design/SKILL.md`), goes in your return's open questions; the PM approves before the spec ships to engineering.

## Sync lane (optional)

Where a React repo maintains `.design-sync/`, the designer keeps the bundle current when designing out of real components — read `${CLAUDE_PLUGIN_ROOT}/references/design-sync.md`. UI builders maintain repo code; they do not run the sync for you.

## Owned elsewhere

- **Implementing** the spec — engineering seats only.
- **Proving the build matches** — PM acceptance against the approved mockups, with `visual-reviewer` at 1440 and 375 when the PM names it.
- **Token conformance in source** — the repo's gate at every commit.
