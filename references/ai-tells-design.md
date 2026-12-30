# The generic AI look in product screens

The look a model reaches for when it tries to "look designed". One tell proves little; a canvas that carries several, or that could be any product's, reads as templated. A tell is judged against the product it is drawn for: the repo's design system wins where it settles the point in writing, and a brief that asks for the pattern outranks the list, save where an entry's owning rule says no design system overrides it.

`${CLAUDE_PLUGIN_ROOT}` below is the plugin's install dir: the directory above `references/`, when you `Read` this file rather than have it injected.

Adapted from taste-skill v2 (MIT). Cited as `v2 §n`: the `SKILL.md` of taste-skill-v2-experimental, section n. Cited as `copy-tells`: the `copy-tells.md` reference of taste-skill's own skill. Cited as `CHANGELOG 2.5.1`: taste-skill's `CHANGELOG.md`. Cited as `imp <file>`: `plugin/skills/impeccable/reference/<file>.md` in `pbakaus/impeccable` (main, sha ba1ff6f, Apache-2.0), and `imp detector <id>`: that rule in its `crates/foundation/src/registry.rs`. Cited as `uizze`: the `SKILL.md` of the `anti-ui-slop` skill in `uizze/uizze` (sha f313e57, Apache-2.0), itself an Impeccable adaptation. Cited as `taste <file>`: `references/<file>.md` of the taste-skill skill in `Leonxlnx/taste-skill` (main, sha bada7b7, MIT © 2026 Leonxlnx), and `taste CHANGELOG`: that repo's `CHANGELOG.md`. Most tells are for product screens; *Marketing and showcase pages* holds the ones that show only on a page that sells.

## Before the first frame

- **The category's default, and its opposite**: write the audience, the primary task, the page this category usually gets, and its predictable opposite. Picking the opposite is still a rut; name what this product does that neither shows, and draw from that. `uizze` (step 1), `imp new-work`.
- **A look someone could guess from the category alone**: four clusters read as generated when the category explains them: a warm cream ground with a high-contrast serif and a terracotta or signal-red accent; near-black with one neon accent and glowing edges; broadsheet hairlines, an italic display serif and small tracked mono labels; flat saturated ink, black boxes, hard offset shadows and a heavy condensed display. Each is fine when the brief asks for it; otherwise, if the look could be guessed from the product category, rework it. The look is the ground, type and color; what a marketing page's pictures show does follow from the kind of product (`${CLAUDE_PLUGIN_ROOT}/skills/composition/reference/media.md` → *The kind of product sets the kind of picture*). A hue chosen by category association (green for money, blue for health) is the same tell. A hue that carries the personality the direction commits (`${CLAUDE_PLUGIN_ROOT}/skills/composition/reference/directions.md`, its levers) is the direction's call, not this tell. `imp new-work`, `imp colorize`, `imp craft-floor`.
- **Light or dark by category** ("dark, it's a dev tool"): write one sentence on the use scene (who, where, under what light) and let it decide. `imp craft-floor`, `imp new-work`.

`${CLAUDE_PLUGIN_ROOT}/skills/composition/reference/directions.md` → *Ornament that reads as generated* and *A working screen dressed as a template* already cover pill badges, icon-topped feature cards, gradient fills, resting shadows, tracked caps and the template dashboard; where a line below touches one of those, that file's rule governs. The same holds for `${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/lists-and-rows.md` → *Each fact about an item gets its own place* and *A rule between neighbours needs a reason spacing can't give*, and `${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/text-and-icons.md` → *A status is bare text in its own ink, never a chip*: the dot, separator and divider lines below name the tell, and those entries say what to draw.

Each line: the tell, what to draw instead, the source.

## Visual

- **Glows and neon**: an inner border; a shadow only on what floats, tinted to the surface. `v2 §9.A`, `§4.4`.
- **Gradient text** on a large heading: one solid color. `v2 §9.A`.
- **A purple or blue gradient default, or an oversaturated accent**: neutral surfaces and one desaturated accent. `v2 §4.2` (max one accent, the Lila rule), `§9.A`.
- **More than one accent, or an accent that changes between frames**: pick one and use it on every frame of one direction. `v2 §4.2` (color consistency lock).
- **Pure black (`#000`)**: off-black. `v2 §9.A`.
- **A card on everything**: a card only where elevation signals hierarchy; otherwise space. Stricter than `v2 §4.4`, which also allows a divider.
- **Mixed corner radii with no rule**: one radius scale on every frame of one direction. `v2 §4.4` (shape consistency lock).
- **A one-sided or edge-colored border on a rounded container** (a colored top, left, right or bottom border strip, one side of a border recolored or thicker, or a colored bar hugging a rounded edge): an even, uniform border all the way round, or no border, with state carried in text (`${CLAUDE_PLUGIN_ROOT}/skills/ui-polish/SKILL.md` → *Shadows for elevation, borders for structure*; `${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/lists-and-rows.md` → *A box is a plain panel*). No design system overrides this on a rounded container. Kru's own rule.
- **A cream or beige ground by reflex** for anything "warm, bookish or for children": choose the ground from the use scene, not the subject. `imp detector cream-palette`, `imp new-work`.
- **Glass and backdrop blur as decoration**: blur only where real content passes beneath it, such as a sticky bar over a scroller. `imp craft-floor`.
- **A mask faking an organic outline** (a many-point `polygon()` or curved `path()` clip standing in for a torn edge, blob or silhouette): an alpha matte or a cut-out image; `clip-path` is for real geometry. `imp craft-floor`, `imp detector organic-clip-path`.
- **A buried image** under a near-opaque wash (alpha 0.9 or more), or an image at near-zero opacity: let it show, or remove it. `imp detector buried-raster`.
- **A default texture as backdrop** (a hairline graph-paper grid at a fixed cell, repeating diagonal stripes): a grid belongs on a canvas, map, blueprint or measuring surface. A pattern the direction chose on purpose is `composition` → `reference/directions.md`'s call. `imp detector codex-grid-background`, `imp detector repeating-stripes-gradient`.
- **An instrument world as costume** (a terminal, oscilloscope or cockpit dressed onto a working screen): borrow its palette or one signature move, not its chrome. `imp craft-floor`, `imp mode-operate`.
- **A loaded symbol as ornament** (the Rising Sun, the Confederate flag, Nazi-era insignia), even abstracted: leave it out; it reads as endorsement. `imp craft-floor`.

## Type

- **A default font with no reason** (Inter, or a serif because the brief is "creative"): the font the repo's system names; with none, say in the part map why this one. `v2 §4.1`, `§9.B`.
- **A heading that screams**: set hierarchy with a size step and an ink step the scale already has, not a jump off the scale. `v2 §9.B`.
- **A training-data face as the display voice** (Fraunces, Playfair Display, Cormorant, Lora, Crimson, Newsreader, Syne, Space Grotesk, Space Mono, IBM Plex, DM Sans or Serif, Outfit, Plus Jakarta Sans, Instrument Sans, Inter set as display; Impact or Arial Black): it needs a stated reason, and "it feels literary" is not one. `imp new-work`, `imp craft-floor`, `imp detector overused-font`.
- **An italic serif as the hero face**: the current generated "editorial" look; only for a register that is actually editorial. `imp detector italic-serif-display`.
- **Monospace as a "technical" costume**: mono is for code, parameters, data and measurement, never running text or headings by default. A value the reader must match, type or copy inside a sentence is the exception (`${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/text-and-icons.md` → *A value the reader must match exactly stands out in its sentence*). `imp craft-floor`, `imp mode-read`.

## Layout

- **Three identical cards in a row**: size and place them by what each carries. `v2 §9.C`.
- **An empty half-screen**: a place the layout keeps with too little in it reads unfinished. `composition` → `reference/layout.md` → *Empty space is closed by something, or it is a hole* says which bare ground is a hole and how to close it. `CHANGELOG 2.5.1` (`empty-area`, which goes by the share left empty instead).
- **A component kit left in its default state**: radii, colors, shadows and type set from this product's tokens. `v2 §9.E` (shadcn/ui).
- **A card inside a card**: a defect unless the design system draws that nesting in writing; separate the inner group with space or a surface step, in the order `composition` → `reference/layout.md` sets. `imp craft-floor`, `imp distill`, `imp detector nested-cards`.

## Labels and marks

- **Section-number and version-label eyebrows** (`01 · Overview`, `v2.0`, `BETA`): an eyebrow names the topic in plain words, or goes. `v2 §9.F` (section numbering, hero and top-of-page).
- **`01 / 4` micro-pagination**: leave it out when the reader can count. `v2 §9.F`.
- **Step labels** (`Step 1`, `Phase 01`): the verb and its object is the label. `v2 §9.F`.
- **Dots after a label** (`Export…`, `Export...`) on a button, link or menu item that shows no work in progress, whatever the press opens: the words alone (`${CLAUDE_PLUGIN_ROOT}/skills/ux-copy/SKILL.md` → *Verb-first buttons*, which also says where `…` stays). Kru's own rule.
- **A pulsing status dot**: a pulse only for data that is live and changing; otherwise a still, labelled indicator. `imp detector pulsing-dot`.
- **A colored status dot on every row, nav item or badge**: a dot only for a real state, and rarely. `v2 §9.F` (separators and dots).
- **Facts strung on one line with middle dots** (`Ends 3 Dec · 41 supporters`), or with `•`, `|`, `/` or a dash, or a second fact in parentheses in a row or meta line, sample text included: each fact in its own element, line or column, or one phrase in words (`${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/lists-and-rows.md` → *Each fact about an item gets its own place*). Stricter than `v2 §9.F` (separators and dots), which rations the dot.
- **A hairline between groups** (list rows, label and value pairs, sections): no line, rows close inside a group and wider gaps between groups (`${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/lists-and-rows.md` → *A rule between neighbours needs a reason spacing can't give*). Stricter than `v2 §9.F` (lists and dividers), which allows one rule between rows.
- **A character typed as an icon** (`→`, `›`, `✓`, `•`, `★`, an emoji), in a sentence, a table cell or sample data too: the word in a sentence, a named glyph from the repo's icon list elsewhere (`${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/text-and-icons.md` → *An icon is drawn from the icon set, never typed as a character*, which also names what stays typed). Wider than `v2 §3.D`, which bans the emoji.
- **Hand-rolled icons and decorative SVGs**: a named glyph from the repo's list; a mark or illustration is a deliberate addition in the part map. `v2 §3.C`, `§4.8`, `§9.E`.
- **A fake screenshot drawn from divs** inside a screen (an onboarding preview, an empty-state picture): the real component in use, or an image the run made. `v2 §4.8`, `§9.E`, `§9.F`.

## Content

- **Fake-perfect numbers** (`99.99%`, `50%`, `1234567`): in sample rows of a data view, values with real texture (`47.2%`, `$1,284.50`); a stat or claim the product makes is the next line's. `v2 §9.D`.
- **An invented stat strip** (three or four round figures in a row with no source): show a figure the product holds, or no strip. `copy-tells` (*Second generation*, the strip of figures).
- **Generic names and avatars** (`John Doe`, a default-cast name, an egg or user-icon avatar): realistic names of the right locale and a specific avatar treatment. `v2 §9.D`, `copy-tells`.
- **A sample contact that reaches a real person** (a plausible phone, email or street address): email and web on a reserved domain (`example.com`, `example.org`, `example.net` or any name ending in `.example`), phones in the reserved fictional range `555-0100` to `555-0199` (`+1 (312) 555-0147`); a realistic one rings or mails a stranger. `taste kit`, `taste copy`.
- **Rendered residue** (`TBD`, `lorem`, a bracketed slot, a currency sign with a dash and no figure (`$ -`), a stale copyright year): finish it or cut it; one leftover says nobody finished the page. `taste copy-tells`, `taste gate`, `taste CHANGELOG`.
- **Links to pages that don't exist** (a nav or footer column filled with invented routes): link only pages the build has; a dead link is the first thing a visitor clicks. `taste sections`, `taste sections-library`.
- **Text set as a picture** (a menu, price list or opening hours as a PDF or image; words baked into a photo): live text on the page, since a picture of text can't reflow on a phone, be searched, translated or read aloud, and goes stale. `taste sections-library`, `taste photos`.
- **Startup-slop names** (`Acme`, `Nexus`, `SmartFlow`): a contextual name that could be real. `v2 §9.D`.
- **Filler verbs** (*elevate*, *seamless*, *unleash*) and the rest of the copy tells: `${CLAUDE_PLUGIN_ROOT}/skills/copywriting/references/ai-tells.md` and the AI tells line in `${CLAUDE_PLUGIN_ROOT}/skills/prose-fix/SKILL.md` cover them. `v2 §9.D`.

## Motion

- **A card that lifts on hover**: answer the hover with a fill or color change; the lift is on a tenth of the pages studied and on none of the admired ones. `taste motion`.
- **A replaced cursor or a magnetic button**, on a page or a working screen: the system pointer; both slow the hand and say nothing about the product. Pointer play inside a product demo is a separate call. `taste effects-usage`, `taste CHANGELOG`.
- **A count-up on a figure the reader must trust** (a year, a price, a rate): set it still. A plain quantity may count up once. `taste motion`, `taste sections-library`.
- **A loop or effect layer behind content** (motion on a background, a heading or a whole card; a canvas on a fixed layer, behind body copy or down the whole page): motion lives inside the one picture it explains; behind text it competes with reading on every screen. `taste motion`, `taste effects-usage`.

## Marketing and showcase pages

- **The split hero** (copy on one side, a product shot on the other, a badge row under it) and the centred headline over a row of cards: the template. A brand reduced to one accent on it is the category default with a sticker on. Draw a layout that answers the deck's first section (`landing-page`). `imp mode-persuade`.
- **A marquee or ticker** of logos, claims or a heading's words: it asks for attention it hasn't earned and hides half its content at any moment. Draw a still row of the logos that back a claim, in the section that makes it. `imp detector marquee`.
- **A gimmick on the headline** (a word that swaps on a timer, one word in outline, a highlighter band behind a word): set the claim once, in one ink; each trick costs the heading its read. `taste type-elements`, `taste kit`.
- **Reveals as a template** (a line-mask headline reveal, words fading from grey to full ink as you scroll, a reveal on every block): reveal only blocks whose arrival means something, and never the line mask or the word fade. `taste motion`, `taste moments`.
- **Product chrome as decoration** (window traffic-light dots, a glow behind the screen, chips floating around it, a hand holding it, a tilt so steep that the words suffer): a plain screen edge, a slight turn and one shadow, which say "this is a picture" and nothing more (`${CLAUDE_PLUGIN_ROOT}/skills/composition/reference/media.md` → *A product mock shows this product, readably*). What stands behind the screen is the product's own system (same file → *The system behind a screen*), or nothing. Looser than `taste grounds` and `taste sections-library`, which want the screen flat.
- **The zig-zag page** (three or more text-beside-picture sections alternating sides): change the form before the third, to a full-width picture, a list, a quote or a new width; strong pages use many section forms. `taste gate`, `taste layouts`.
- **One price drawn as a plan table**: a line of text with its terms; a one-column grid promises a choice that isn't there. `taste sections`, `taste sections-library`.
- **Steps dressed as a process** (arrows between steps, stair-stepped cards, giant numerals): number steps only when each needs the one before; numbers and arrows claim an order that separate features don't have. `taste sections`, `taste sections-library`.
- **A hero slider, entry gate or preloader**: one still first screen; each delays or hides the page's one message, and only the first slide is ever seen. `taste layout-v4`, `taste perf`, `taste CHANGELOG`.
- **A fake blinking cursor or typing prompt** in a hero: it borrows a dev tool's look; a real field draws its own caret. `imp detector blinking-cursor`.
- **Showcase numbers passed off as real**: demo figures on a showcase are labelled as sample data, and testimonials, logos and metrics are never invented; prove a claim with the working thing. `imp new-work`. Which proof a page carries is `${CLAUDE_PLUGIN_ROOT}/skills/landing-page/SKILL.md`'s.

## Count before handoff

Counted on every frame; a count the owning rule or the design system exempts in writing passes: 1 accent hue, grounds and drawings included (a second only as `${CLAUDE_PLUGIN_ROOT}/skills/composition/reference/color.md` allows); every radius from one stated scale or derived from it (`ui-polish` → *Outer radius equals inner radius plus padding*); 0 one-sided or edge-colored borders on rounded containers (no system exempts this: `${CLAUDE_PLUGIN_ROOT}/skills/ui-polish/SKILL.md` → *Shadows for elevation, borders for structure*); 0 characters or emoji typed as icons; 0 gradients without a brand reason or a legibility scrim (`${CLAUDE_PLUGIN_ROOT}/skills/composition/reference/media.md`); 0 duplicate labels for one action; 0 controls that do nothing; a loading, empty and error state drawn for every data view. A failed count is a finding, fixed or reported as `${CLAUDE_PLUGIN_ROOT}/skills/reflect-design/SKILL.md` step 4 says. `uizze` (step 4).
