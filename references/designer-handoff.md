# Designer handoff — mockups, build spec, PM approval

For the **designer** (standalone bot or human) using kru's design skills — the bundled Claude Code `design` skill (designer loads), `composition`, `design-system`, `design-gallery`, `landing-page`, `ux-principles`, `user-research`, `research-synthesis`, `ux-copy`, `ui-patterns`, `brand-marks`, `algorithmic-art`, gen-asset tooling (`scripts/asset/`), motion skills, and related references. The engineering lead does not run this workflow or dispatch design seats.

<!-- *References are looked at, never remembered* is adapted from `emilkowalski/skills` (main, sha 82d613b) → `skills/ui-research/SKILL.md`, MIT © 2026 Emil Kowalski. -->

`${CLAUDE_PLUGIN_ROOT}` below is the plugin's install dir: the directory above `references/`, when you `Read` this file rather than have it injected.

## Your output to the PM

When the design is ready for build, hand the PM a single package they can attach to an engineering brief (`${CLAUDE_PLUGIN_ROOT}/references/design-spec.md`):

1. **Mockups** — on a doop canvas, the canvas link, or a frame link for one screen; the reviewer opens and comments on the canvas itself, so the frames are not exported or attached as images. Off a canvas, a link or export path. Either way at the viewports engineering will check (**1440** and **375** minimum).
2. **Build spec** — everything a builder needs without guessing: **flows and IA** (screen inventory, journeys, conventions corpus / `design/conventions.md` when the repo uses it), tokens (or explicit mapping into the repo's token file), components and variants, states per screen, **the decisions no frame shows** (`${CLAUDE_PLUGIN_ROOT}/skills/designer/SKILL.md` → *What and why, before anything*), each with the why-list line it serves and the frames it belongs to, motion notes, final in-product copy on the design, breakpoints, and **asset paths** (marks, icons, imagery, video or generative art exports).
3. **Part map** (`${CLAUDE_PLUGIN_ROOT}/skills/designer/SKILL.md`, step 3) — the why list first, then each element drawn on the picked screens tied to the why-list line it serves and its ledger row or class, each icon to a glyph on the repo's list, additions listed with reasons; then the **reflect-design list** (`${CLAUDE_PLUGIN_ROOT}/skills/reflect-design/SKILL.md` step 6) of what the designer's own look-back measured, fixed and left open, opening with the pass line that says whether it covered every frame, then the **data range**: one line per record shape, naming the frame that shows it, or the build-spec line that carries it where the spec marks it no mockup.
4. **Approval line** — left for the PM to add once the PM (or owner) signs off; from then on engineering treats the spec as authoritative.

Working files (artboards, `canvas.json`, images) stay **local and uncommitted** beside `.design-work/` in the repo or in the designer's store — they are inputs to the mockups, not something the lead serves or commits. Only the package above and the rest of the final message (`${CLAUDE_PLUGIN_ROOT}/skills/designer/SKILL.md`, step 5) cross to the PM.

## Match the existing app

On any canvas, in a brownfield repo, draw with the repo's design system: its token values, closed lists and closest screens. Its components and ledger come in at the part map, after the drawing. Say in one line what you matched.

## Draw it right

Sweep every frame for these before the final message:

- **Slop** — a label that repeats what the control or picture already says, duplicated information, decoration that carries nothing, a span drawn as a control, a stray or empty element, invented placeholder wording.
- **The generic AI look** — the visual, type, layout and content defaults a model draws to "look designed", and a canvas that could be any product's: `${CLAUDE_PLUGIN_ROOT}/references/ai-tells-design.md`.
- **The parts people notice** — stats, footers, graphics — get the best reference you can find and the real thing built: grouped, complete, illustrated. For a new screen, look before the first frame at how two or three strong products show the same job (on doop, `search_inspiration`; when it is not set up or finds nothing, open two or three named products' public pages with `view_website`) and note what each puts first; they inform the layout comparison below, and nothing is copied.
- **References are looked at, never remembered** — a value or behaviour recalled from memory ("their menu opens in 150ms") is where to look, not a finding. For an interaction question, cover four kinds: two or three products known for this job, one from elsewhere with the same problem (the OS, a native app, a physical object), one open-source implementation for exact values and edge cases, and the WAI-ARIA APG pattern for keyboard and focus. Note each one's states, keys, motion and words, and how you know (measured with `getComputedStyle` or `document.getAnimations()`, read in source, documented, or seen). What everyone does is a convention to keep; where they split, follow the side whose constraint you share; take a detail's reason, not its look. End on one recommendation.
- **Real data** — the main frames are drawn on the product's real records, and a list's rows together show every shape in the why list's data range, each designed to read as what it is (`${CLAUDE_PLUGIN_ROOT}/skills/designer/SKILL.md` → *What and why, before anything*).
- **First read** — run `${CLAUDE_PLUGIN_ROOT}/skills/reflect-design/SKILL.md` step 1's structure measure and its first-read test on every frame, state frames (empty, error, loading, a sign-in step) included, before you call it drawn, not only in the final pass.
- **Composition on every artboard** — run `composition` on every artboard before publish, on any canvas; load its values files only when choosing a palette, type or depth (bootstrap or system change).
- **Only what the product renders** — a frame shows an element only in the state where the product renders it; each element's condition and the per-state tests go in the build spec (`${CLAUDE_PLUGIN_ROOT}/references/design-spec.md`).
- **A frame is one screen** — the product as it renders at that width, in one state, theme and mode. A component is drawn in use on a realistic page of the product, never on its own: a badge in a campaigns list, a "Saved" button in a settings form. Nothing on the frame explains the design: no title block, lede, caption, class name, state label or annotation outline. A state the screen can't show alongside another gets its own frame of the same page, named for the state ("Settings, saving"). Notes go on a notes page, or a notes frame beside the screens, naming the screen frames by id, and the build spec keeps them.
- **UI over prose** — a label or line that says what the UI could show (what an item is, its order, its role, a rule) is cut for the mark, position, tag or control (`${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/text-and-icons.md` → *A fact the interface can show is shown, not written*). Every line left, an error, confirm, empty or success state's included, says only what the rest of its frame doesn't (same file → *A line earns its place against the rest of its screen*).
- **Official brand marks** — a third-party brand is its owner's published mark in its own colours, never redrawn, a lookalike or greyed (same file → *A third-party brand appears as its owner's published mark*).
- **Status on the first line** — a status, badge, count or icon beside text that can wrap sits on that text's first line (`${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/text-and-icons.md` → *A mark beside a label aligns to the label's first line*). At least one 375 frame shows a wrapped title with its badge on the first line.

## Compare layouts before finishing one

A single layout, refined, is never compared with anything, so its first weakness ships. A new screen, a redesign, or a screen whose main layout the brief doesn't settle gets this; a revision round, and a change the brief settles (copy, a control), skip it.

- Before any detail, draw 2 or 3 genuinely different layouts of the screen's main state at 1440, on the real data. Different means a different structure (table against cards against a split view), not a different spacing.
- Compare them by first read (`${CLAUDE_PLUGIN_ROOT}/skills/reflect-design/SKILL.md` step 1) and by how each holds the data range. Pick one with a reason from the why list, and finish only that one.
- The others stay on a `Directions` page, one line each on why not, until the PM's approval. A pick that turns on a product call goes to the open questions with a recommendation.

## Canvas and the bundled Claude Code `design` skill (designer loads)

**No `design` skill and no doop tools:** the bundled skill needs Claude Code v2.1.265 or later and a session where artifacts are available (the conditions: [artifacts → Availability](https://code.claude.com/docs/en/artifacts#availability)), and `disableBundledSkills` turns it off. A session with neither it nor doop tools to draw on (a canvas the brief names, or one this run creates) stops before the first frame and tells the PM in the final message that the design needs one of the two; it does not substitute loose HTML or PNGs for mockups.

Invoke the bundled Claude Code `design` skill (designer loads) for artboards and publish:

- **Directions at bootstrap, screen mockups after** — 2–4 genuinely different directions when the look is unsettled; draw in the system's values once a system exists. Directions compare the look; *Compare layouts before finishing one* compares how one screen is laid out, in the system's values. Once one is picked or recommended, the others go on the `Directions` page as well.
- The **screen inventory** drives the artboard list — every screen and state gets a frame at the viewports the brief names, except states the build spec marks no mockup.
- Marketing pages: draw around the **SECTION deck** from engineering's `conversion-copywriter` (via the PM) at real length, not placeholder copy.
- **Research and IA:** load `user-research` / `research-synthesis` when the brief needs discovery; `ux-principles` for flow critique; `ux-copy` for microcopy that ships on product screens.
- **Marks and imagery:** `brand-marks` for SVG marks and rasters; `scripts/asset/run.sh gen-asset` for generated or cutout assets; `algorithmic-art` for parametric hero art when that fits the brief.
- **Motion:** check every row of a motion spec against `${CLAUDE_PLUGIN_ROOT}/skills/motion/SKILL.md` (`Read` it), and name the principle each row follows; reduced motion gets its own version of each row.
- **Coverage ledger** (`design-system.md` beside the token file): run `design-system` `audit` first, then element × state rows; report gaps as the builder's next slices, never as values you invent in the repo.

Mockups on a doop canvas (a `/c/<id>` link): `${CLAUDE_PLUGIN_ROOT}/skills/doop/SKILL.md`.

## Doop component library

Where the repo names a library, the workflow above runs with these changes; the steps are in `${CLAUDE_PLUGIN_ROOT}/skills/doop/SKILL.md` → *A repo's component library*.

- Screens are drawn in layers, and the part map ties each drawn element to a published component or lists it as an addition. A published component the repo has moved past is an addition with the reason "library out of date".
- The final message of a screen run adds a drift note naming each such component and what differs.
- The build spec's component rows name the repo's code: the library is a copy, and the builder reads the repo.

## Revising from comments

A run briefed to revise from a doop canvas's comments leaves `resolve_comment` to the PM, who checks the round on the server.

- Read every comment on the canvas with `get_comments`, open and resolved. A resolved comment is a standing rule for this canvas.
- Apply each comment's intent to every frame where the same part or pattern appears: both widths, every tab and state, and shared parts such as headers, tabs, cards and borders. The frame the pin sits on is only where it was noticed. A layout or direction that wasn't picked stays as drawn unless the comment is on it.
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
