---
name: visual-review
description: Compare the rendered UI to the approved design spec at desktop 1440 and mobile 375, then walk the design playbook's twelve steps and the states nobody opens — report mismatches, misses and breakage to the builder. Spawns the sweep to a subagent; report-only.
disable-model-invocation: true
---

<!-- technique adapted from jakubkrehel/skills `break` and `better-interface` (MIT © 2026 Jakub Krehel): the scenario axes and the observed-only rule (*Scenario axes*), the always-high triggers, one root cause per row and the cheapest-fix ladder (*What to catch*, *Output*).
     TEAM-ADAPTED: upstream's separate harness page and no-verdict report are left out (this pass keeps its verdict), as is the orchestration of sibling skills; the contrast trigger is an APCA target the design records, never a computed ratio.
     The always-visible-scrollbars environment is adapted from `vercel-labs/web-interface-guidelines` (sha 434b7f9, MIT © 2025 Vercel Labs).
     The *Shift* axis and the moving-control trigger are adapted from `emilkowalski/skills` `fix-layout-shift` (sha 82d613b, MIT © 2026 Emil Kowalski).
     The breakpoint-band widths and the sideways-scroll measure on the *Container* axis are adapted from jakubkrehel/skills `viewport-audit` (sha 2c72762, MIT © 2026 Jakub Krehel).
     The upright-tablet width on the *Container* axis and the *Rendered residue* catch are adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `CHANGELOG.md`, `references/sections.md`, `references/copy-tells.md`, `references/gate.md`, MIT © 2026 Leonxlnx. -->

You review the UI as it actually renders, in a real browser, against the **approved design spec** the PM handed engineering.

`${CLAUDE_PLUGIN_ROOT}` below is the plugin's install dir: the directory above `skills/`, when you `Read` this file rather than have it injected.

## What this pass is for

**The build must match the approved mockups and build spec.** Engineering does not design in-session; this pass is where intent is checked in pixels.

1. **Spec match (required)** — at **desktop ~1440** and **mobile 375**, compare each screen in the slice to the mockups the brief names. Layout, hierarchy, spacing, type scale, colour roles, component choice, and visible copy that appears on the mockup are in scope. Report each mismatch as a finding with evidence (screenshot path, outside the checkout per `${CLAUDE_PLUGIN_ROOT}/skills/local-browser/SKILL.md` → *Proof images are never committed*) and a concrete fix for the builder. Name the spec file or mockup path in the report header.
2. **Coverage** — states and widths the mockups do not show but the build spec names (empty, error, loading, disabled, focus-visible, content extremes). **"This state exists and no one has checked it"** is a finding even when it looks fine.
3. **Root cause** — when something is broken (not merely off-spec), trace to `file:line` and scope.

**Contrast and ratios** stay as authored in the spec — report unreadable text as breakage or mismatch, do not re-litigate the design's chosen pairs.

**Numbers are evidence, not output.** Measure when the eye is unsure and where *What to catch* asks for it; never table computed styles across a page. Tap targets and WCAG criteria → `${CLAUDE_PLUGIN_ROOT}/skills/accessibility-review/SKILL.md`. Off-token values → the repo's conformance gate.

**Mockups on a doop canvas** (a `/c/<id>` link): the dispatching thread follows `${CLAUDE_PLUGIN_ROOT}/skills/doop/SKILL.md` → *Handing frames to a seat that has no doop tools* before the spawn. A frame handed over as an HTML file alone is opened first, as *Seeing a frame* there says from step 3 on.

**Target**: URL, pages, or states named in the task; otherwise pages touched by the slice. An email is a page here, opened as `${CLAUDE_PLUGIN_ROOT}/skills/react-email/SKILL.md` → *Look at the rendered email* says. **Context**: paths/links to the approved mockups and build spec from the brief — without them, stop and return that the sweep cannot run; the lead should have stopped at the design-spec gate and must not dispatch UI builders.

**Report-only**: findings with evidence; fixes are for the builder unless the task asks otherwise after reading the report.

## Dispatch — spawn the sweep, never run it in the main thread
The sweep is browser-driven and pins a thread for minutes; the main thread must stay free. After gathering target + spec context, spawn **`visual-reviewer`** with: target (URL/pages/states/viewports) and spec (mockup paths/links, build spec pointer, the part map's design notes when there are any, states to reach, and for a marketing page the designer's `reflect-design` list). Everything outside this section is the sweep body that seat executes.

**Two callers, one body.** The lead loads this file or dispatches `visual-reviewer`. `disable-model-invocation` keeps the skill off the ambient menu.

## Drive the browser via local-browser
Follow **`local-browser`** — dev server must already be running; use **`emulate`** for 375 (not `resize_page` below ~500px).

## Scope the sweep before you start
- **Spec pass:** every screen in the slice at **1440 and 375** against the named mockups — one finding per mismatch, grouped by screen.
- **One representative page per layout family** for extra state coverage if the spec lists states beyond the mockups.
- **Systemic causes once** — shared header, token, root `font-size` — one finding with scope, not per route.
- **Say what you skipped** in the coverage line.

## Sweep — for each target page
1. **Spec viewports first** — emulate desktop ~1440, then `{viewport: "375x812x3,mobile,touch"}` (an email: `375x812x3` alone). Screenshot and compare to the matching mockup frame.
2. **Named states** — drive empty, loading, error, disabled, focus-visible, extremes per build spec; capture each.
3. **Scenario axes** for the states nobody opened — below.
4. **Trace breakage** to `file:line` when the issue is implementation, not spec ambiguity.

## Scenario axes — states nobody opened
Run an axis only when the component's cue matches it; say which you dropped and why in the coverage line. Feed values through the app's own data seam or props, in the real page, never a re-styled copy.

- **Content length** (cue: text the code does not author, such as user input, CMS or API data, translations): empty, one word, typical, several sentences, one unbreakable string (a long URL, `Donaudampfschiffahrtsgesellschaft`).
- **Content shape** (cue: users or locales the team does not write in): emoji alone and mixed in, RTL, mixed direction, mixed scripts, diacritics and tall scripts in tight line boxes, numbers where columns align.
- **Quantity** (cue: the component repeats over items): 0, 1, the realistic count, 10x.
- **Page content** (cue: a part of the page is optional, its layout follows its content, or parts that grow with their data sit side by side): each layout with the least content that still selects it, with the most, and with a short column beside a long one.
- **Container** (cue: always): 320px, an upright tablet (768 to 820px, which a desktop-and-phone sweep never sees), squeezed by a flex or grid sibling, very wide. Then both ends of each breakpoint band the project uses: the breakpoint and 1px below it, with `rem`/`em` media queries read at 16px, plus the two widths around each container-query crossing, on one representative page per layout family (*Scope the sweep*). Load the route fresh at each width, since code that reads the width at mount runs only on load. At every width record `document.documentElement.scrollWidth - clientWidth` and name the element that forces any excess; a clean number still needs the screenshot.
- **State** (cue: the state arrives as a prop or data): loading, error, disabled. Focus and hover are driven as the interaction model allows.
- **Environment** (cue: the project supports the mode): dark mode, browser zoom, reduced motion, always-visible scrollbars (they show the stray `overflow` and `100vw` sideways scroll that overlay scrollbars hide). Never simulated by re-declaring tokens; name each not-reached mode in the coverage line for a person to toggle.
- **Shift** (cue: content arrives late, or a label or value changes in place): a throttled, cache-off load; a form submitted with errors; a label that changes (Save → Saving… → Saved, Follow → Following); a counter, price or relative time updating; hover on links and tabs; a dialog opening (the page behind loses its scrollbar); a banner or toast arriving above what the user is reading. Movement the user just asked for, such as an accordion opening, is not a shift. A fix that hides, fades or delays content to mask the jump still fails.

**Only an observed break is a finding**, stated as what the page shows: "text escapes the right edge of the card", never "spacing feels tight". A predicted failure is not one. "Everything survived" is a complete result.

## What to catch
**Match the build to its mockup first:**
- **Spec mismatches** — wrong spacing, type, colour role, missing/extra element, wrong breakpoint behavior vs mockup at 1440 or 375.

**Then walk the steps of `${CLAUDE_PLUGIN_ROOT}/references/design-playbook.md` in order,** on the screenshots at both widths, and write one line per step: `<step>: passes, because <what you saw or measured>`, or the miss and where. Each step's *Done when* is the question; open its entries only where the screen makes you doubt it. The playbook's short names for files (layout, words) are used below. In the report, put the earliest step's miss first and say which later ones it probably causes; the seat's short return keeps its own order. A miss the mockup has too is still a miss, approved or not: an approval settles what was chosen, not whether it passes. The canvas is revised first, then the code. On steps 6 to 8, and for what leads a group on step 10, a relation the repo's design system sets in writing passes, and the step's line names its source (`${CLAUDE_PLUGIN_ROOT}/skills/composition/SKILL.md` → *A relation the repo's system sets in writing wins*). Two exceptions: when that system, or a part of it, is what's being checked, and an error's place, which no system moves away from its cause. Step 1 is read against the why list when the brief carries it; else its line says `not checked, no why list`. Step 4 is read beside the product's closest live screens. Steps 2, 3 and 12 are read on the running screen: press it, tab to it, follow each way out. For steps 2 and 12, list every press that changes something, with how it is taken back, what it shows and how soon; one that needs an undo or a confirm and has neither, or that answers late, is a miss (`${CLAUDE_PLUGIN_ROOT}/skills/ux-principles/reference/errors-and-recovery.md` → *An irreversible action is confirmed or undoable, never neither*, which also says which need none). These are the misses that most often get through:
- **3** · **A card or heading that repeats its one button** — for each single button with a heading, a line or a card around it, open its confirm and write what each of the three says that the button and the confirm don't. One that says nothing new, and that the entry named here doesn't keep, is a finding, whether or not the mockup shows it (words → *A line earns its place against the rest of its screen*). It is at least `med`, so the verdict is FIX. Where the mockup draws it, the canvas is revised first.
- **5** · **Rendered residue** — the list in `${CLAUDE_PLUGIN_ROOT}/references/ai-tells-design.md` → *Content*: one leftover tells the reader nobody finished the page.
- **6** · **Strung facts** — `Ends 3 Dec · 41 supporters`: facts joined on one line by a dot or another separator, or a second fact in parentheses in a row or meta line, whether or not the mockup shows it. The same goes, most often in a state no mockup shows, for an error, notice or help text that runs a problem, its fix, a code or another system's words together in one style, except where the entry named here allows plain text. Facts the build sets apart where the mockup joins them are right, never a spec mismatch (lists → *Each fact about an item gets its own place*).
- **6** · **Rows of one group spread apart** — the label and value pairs, totals or lines that describe one thing, set so far apart that each reads alone, whether or not the mockup shows it and however wide the gap to the next group. An even gap looks deliberate, so measure one group of each kind against the limit (layout → *The space around a group is larger than the space inside it*, which also names the rows it leaves alone). The fix is to close the rows up, never to push the groups further apart. It is at least `med`, so the verdict is FIX. Where the mockup draws them that way, the canvas is revised first.
- **6** · **A line where spacing would do** — a line between rows, sections, label and value pairs or other groups that spacing could replace, whether or not the mockup shows it (lists → *A rule between neighbours needs a reason spacing can't give*, which also names the lines that stay). The fix is always both halves, the line removed and the gaps set. It is at least `med`, so the verdict is FIX. Where the mockup draws the line, the canvas is revised first.
- **6** · **An error away from its cause** — trigger every error you can reach, a failed press in a dialog included, and measure its gap to its cause and its gap to the nearest other text or control. Report it when the first isn't the smaller, save the tie the entry allows, whether or not the mockup shows it that way (forms → *An error sits closer to what caused it than to anything else*, which also says what counts as the cause). It is at least `med`, so the verdict is FIX. One the build put at its cause is right, never a spec mismatch, even where the mockup draws it elsewhere or not at all.
- **6** · **Groups set almost as close as their own parts** — name the groups from what the parts say, then take one of each kind, a small panel or overlay too, and write the largest gap inside it, the smallest gap around it, how many times the first goes into the second, and the verdict. Under twice is a finding, whether or not the mockup shows it, save between two groups of one set that each have an edge of their own (next row). No gap inside any box's edge is compared with one outside it (layout → *The space around a group is larger than the space inside it*, which also names the gaps never compared). The fix closes up the inside before it widens anything. It is at least `med`, so the verdict is FIX. Where the mockup draws it that way, the canvas is revised first.
- **6** · **Bordered cards set far apart** — cards, panels or tiles that each have a visible border, fill or shadow, with a gap between two of one set that only groups without an edge need, or one under 8px. For each kind write the gap, the padding and the verdict, whether or not the mockup shows it (layout → *Groups with an edge of their own sit close together*, which has the limits and says which edges count and what it leaves alone). The fix is the gap between the cards. It is at least `med`, so the verdict is FIX. Where the mockup draws it that way, the canvas is revised first.
- **7** · **Texts that all look alike** — in one group of each kind, a small panel or overlay too, list every kind of text with its size, weight and ink, then the one that leads, its size or ink step, and the verdict. No lead, or a lead by weight alone, is a finding, whether or not the mockup shows it (hierarchy → *Every group has one main item*, which also names what is alike on purpose). The fix quiets the rest before it makes the lead louder. It is at least `med`, so the verdict is FIX. Where the mockup draws it that way, the canvas is revised first.
- **7** · **The action that ends the thing isn't last** — on a page about one thing, name what sits below and beside the action that ends it (End, Close, Archive, Delete), at 1440 and at 375, and what follows it in the source. Anything the entry doesn't allow is a finding, whether or not the mockup shows it (layout → *The action that ends a thing comes last on its page*). It is at least `med`, so the verdict is FIX. Where the mockup draws it that way, the canvas is revised first.
- **7**, and **5** for a picture · **A marketing page that gets louder on the way down, or that its outside readers turned down** — on a landing, home, pricing, feature or about page, at a quarter of its size, a section that clearly outshouts one above it, except the closing action, which may outshout any but the hero; or, unless the PM has accepted it, a core part neither outside reader could name that wasn't then put in the picture or the supporting line, a picture both missed or that one of them took for another kind of product, or a part both would draw again that wasn't drawn again, or any other remark of theirs that was neither fixed nor given a reason to stay, by the answers in the designer's `reflect-design` list. You have read the spec, so your own reading doesn't stand in: with no answers handed to you, the coverage line says you had none. Both count whether or not the mockup shows them, but a loudness the product's design system sets in writing is no finding (`${CLAUDE_PLUGIN_ROOT}/skills/landing-page/reference/drawing-the-deck.md` → *Spend the rank*, *Draw the show*). It is at least `med`, so the verdict is FIX. Where the mockup draws it that way, the canvas is revised first.
- **8** · **Content off the header's edges** — write, in pixels from the window's left and right, where the header's first and last thing sit and where each section starts and ends, at 1440, at 375 and in a window wider than the page's maximum width. A difference the entry doesn't allow is a finding, whether or not the mockup shows it (layout → *The page sits on the header's side edges*, which also says what may be narrower or wider). The fix is usually one shared container. It is at least `med`, so the verdict is FIX. Where the mockup draws it that way, the canvas is revised first.
- **8** · **Wasted space** — a place the layout keeps with too little in it, whether or not the mockup shows it: ground beside or under a column that starts late or ends early, a box or band far larger than its content, separate groups stacked past the first screen in one narrow column with bare ground beside it, a picture too dim to make out, a grid cell drawn around nothing (layout → *Empty space is closed by something, or it is a hole*, *An element takes the width its content needs*, *A drawn cell holds an item*, which also say what is roomy on purpose). Look at 1440 and 375, at the least content above all. It is at least `med`, so the verdict is FIX. The canvas is revised first, unless the mockup already shows it right.
- **8** · **Overflow/clipping**, unreadable text, broken layout, assets wrong.
- **9** · **Missing or broken states** per build spec.
- **10** · **One thing taken for another** — read the screen cold: could anything on it be taken for something else (`${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/SKILL.md` → *Different things look different*)? Report it whether or not the mockup leaves it that way. A place, size, color, typeface or tint the build adds to tell the two apart is right, never a spec mismatch.
- **11** · **An icon in a form's error message** — an icon or glyph with a message that refuses what the person entered, chose or attached, wherever the message sits and whether or not the mockup shows it (forms → *An error message on a form takes no icon*, which also names the icons that stay). The fix is to remove it; the words carry the error, so what is left is not meaning carried by colour alone. It is at least `med`, so the verdict is FIX. Where the mockup draws the icon, the canvas is revised first.
- **11** · **A character typed as an icon** — read every sentence, label, table cell, `::before` and `::after` for an arrow, a check, a cross, a bullet, a star or an emoji, or a menu path joined by `>`, whether or not the mockup shows it (words → *An icon is drawn from the icon set, never typed as a character*, which also names what stays typed). It is at least `med`, so the verdict is FIX. A word, an icon or nothing in its place, as that entry has it, is right, never a spec mismatch.
- **11** · **Finish** — radii, borders, shadows, image edges and icon weight read `${CLAUDE_PLUGIN_ROOT}/skills/ui-polish/SKILL.md`; line height, measure, tracking and numerals read `${CLAUDE_PLUGIN_ROOT}/skills/typography/SKILL.md`.

**Always HIGH once seen**, listed every time and never dropped by a cap on the report:
- An element, layout or behaviour that no mockup shows. It is never accepted as a build choice: the fix is a canvas revision first (`${CLAUDE_PLUGIN_ROOT}/references/design-spec.md` → *Build only what is drawn*), or removal. An error the build put at its cause (above) doesn't count as one.
- An interactive control with no accessible name; a keyboard-reachable control with no visible focus indicator; a control or path reachable by pointer but not by keyboard.
- Motion or auto-playing content that ignores `prefers-reduced-motion`.
- A control that moves while it can be pressed, with nothing the user did to explain it.
- Content or a control clipped, overlapped or unreachable at 320px width or 200% zoom.
- Body or control text whose pair misses the APCA target the design records.
- State or meaning carried by colour alone, or by motion alone with nothing left behind when the animation does not run.
- A destructive action with no confirmation, undo or distinct treatment.
- Truncated content with no way to reach the full value; content or a control reachable only past a scroll edge or behind a disclosure with no visible cue.
- An error that names no way to recover; a semantic colour used against its meaning (the danger hue on a non-destructive action).

## Output
- **One root cause, one row**: the same symptom across components is one finding against the shared token or component, with every confirmed location listed.
- **The cheapest fix that works**, in this order: delete it; use the platform (the native element or the browser's focus ring); reuse what the project has (a token, a spacing step, a curve); correct a value; add something new only last. When the build adds what a deletion would fix, the fix is the deletion.
- Per finding: `SEV(high|med|low) — <what>` + page/state/viewport + evidence + mockup/spec reference + fix (and `file:line` when traced).
- **Spec summary line** — screens checked at 1440/375, pass or count of mismatches.
- **Step lines** — all twelve, in order. Lines 6, 7 and 8 carry the comparisons, the text lists and the edges *What to catch* asks for, each with its verdict; a line without them says `not checked`.
- **Coverage line** — states reached, states unreachable, skips.
- Verdict: **SHIP** (no high/med) or **FIX** (builder should address, priority order). Mismatches to the approved spec are **FIX**. While line 6, 7 or 8 says `not checked`, write `no verdict, <why>` in place of **SHIP**.

## Boundary
Spec match at 1440 and 375, the playbook's twelve steps, coverage, root cause. WCAG → `${CLAUDE_PLUGIN_ROOT}/skills/accessibility-review/SKILL.md`; off-token values → repo gate; correctness → `code-reviewer`; journey → `ux-auditor`.
