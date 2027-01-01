---
name: accessibility-review
description: WCAG 2.2 AA accessibility audit of a design or page — keyboard and focus, accessible names and ARIA, forms, screen-reader announcements, hit areas, motion and zoom. Color contrast is the design's, and is audited nowhere on this team. Report-only unless fixes are asked for.
disable-model-invocation: true
---

<!-- vendored from `jakubkrehel/skills` (main, sha 0a657eaee0c43cbc6ec32ccb92abe9a946c972a6) → `skills/better-accessibility/`, adapted.
     Jakub Krehel, MIT © 2026 (`LICENSE` in this directory, verbatim). Replaces the earlier copy of the
     knowledge-work `design` plugin's skill. Keeps the name and folder `accessibility-review`, so every pointer to it holds.
     TEAM-ADAPTED, not verbatim:
     - contrast is APCA and the design's: every 1.4.3 / 1.4.11 row, every WCAG ratio and the 2.4.13 focus-appearance
       target removed; the audit names 1.4.3, 1.4.11 and 2.4.13 unassessed. 2.4.7, 2.4.11 and forced-colors stay assessed.
     - hit areas: 2.5.8 is the AA finding, 44×44 a recommendation; an icon button is the bare glyph and its hit area
       is an invisible overlay (a pseudo-element), so upstream's "44px box" alternative is dropped.
     - forms: *Errors that announce* keeps focus on the button when the first error is reported there; `reference/forms.md`
       points at `ui-patterns` → `reference/forms-and-mutations.md` for every rule that entry owns,
       and keeps the `autocomplete` and `inputmode` tables, never blocking paste, `novalidate` and labels.
     - announcements: a change the screen shows without text is announced in visually hidden text, never an added visible line (`reference/screen-readers.md`).
     - sibling routes: upstream's `better-*` skills are pointed at this team's owners (`ux-copy`, `composition`,
       `design-system`, `review-animations` / `motion`, `visual-review`) or dropped.
     - kept from the earlier copy: measured evidence through `local-browser`, static audits marking rendered
       criteria not verified, the tracker wiring through `TRACKER.md`, and the builders carrying `ark-ui`.
     - `reference/reporting.md` is the Output template, which the `accessibility-reviewer` seat copies verbatim.
     - two upstream additions from sha 2c72762dbc0c87b787ee4ec3e8c9de2579e57c5a are carried ahead of a full re-sync: `outline-hidden`
       in the ring-removal row and the scroll-container row, here and in `reference/focus-and-keyboard.md`.
     - focused invalid fields follow better-accessibility at 46f3c57. Preserve the project’s error and focus tokens.
     re-sync: re-download the pinned folder from https://github.com/jakubkrehel/skills, diff against this copy, re-apply the adaptations above. -->

# Accessibility review

This skill reviews semantics, keyboard and focus behavior, accessible names, forms, announcements, motion and zoom against **WCAG 2.2 Level AA**. It reports each failure against the WCAG criterion it breaks and, when fixes are asked for, writes the fix in the project's styling system. It is the team's a11y gate, the sibling of the `visual-review` (rendered states and cause) pass. Run it after a page or component is built and rendered.

Reviewing means two walks. Keyboard-only, where every flow completes without a mouse. Then screen-reader, where every control announces a name, a role and its state. When unsure, take the platform default over a custom rebuild, and remove ARIA rather than add it.

**Contrast is the design's and ships as authored, focus indicators included, judged in APCA Lc where the design records it. No WCAG 2 contrast ratio (4.5:1, 3:1) and no focus-appearance area or contrast is a target or a finding here, and no seat on this team computes a ratio.** So this audit never makes a full-AA claim: name 1.4.3, 1.4.11 and 2.4.13 as unassessed in *what wasn't verified*. What is still reportable is **breakage**: text over an image, video, gradient or translucency with no scrim is reported as unreadable, never as a number. Focus visibility (2.4.7), Focus Not Obscured (2.4.11) and forced-colors handling stay assessed: present, not hidden, not clipped.

Other owners on this team: wording of labels, errors and alt text is `ux-copy`'s. Layout, spacing and hierarchy are `composition`'s. Type sizes, colour and focus-ring tokens are `design-system`'s. Animation recipes are `review-animations` and `motion`'s. Rendered-state breakage is `visual-review`'s.

## Criteria, not conventions

A finding cites a WCAG 2.2 Level A or AA criterion by number, a concrete task an assistive-technology user cannot complete or an escalation trigger listed in [reference/reporting.md](reference/reporting.md). Everything else is a recommendation and never `HIGH`. That covers AAA criteria, APG conventions, the one-`<h1>` and no-skipped-levels outline, validating on submit over a disabled button and the 44px target. The criterion thresholds below are exact. The larger targets are heuristics, so keep an established, usable density.

## Native elements first

The first rule of ARIA: don't use ARIA when a native element exists. `<button>` for actions, `<a href>` for navigation, never `<div onClick>`. A real link must support Cmd/Ctrl/middle-click. See [reference/semantics-and-aria.md](reference/semantics-and-aria.md) for landmarks and button-vs-link.

## Disabled means unavailable

Use native `disabled` when a control is genuinely unavailable. Reach for `aria-disabled="true"` only when it should stay focusable, then block pointer, keyboard and form behavior in code and style the state explicitly. The rules are in [reference/semantics-and-aria.md](reference/semantics-and-aria.md).

## Visible focus rings

Style `:focus-visible`, not bare `:focus`. Keyboard users get a ring and mouse users usually don't. Where the design defines a ring, its focus token wins; otherwise prefer the browser's unmodified indicator.

A custom ring is the project's focus token (the design's ring, Radix step 8), never a hard-coded colour. Judge it present and visible in every state, with nothing suppressing, clipping or covering it; whether its colours reach any ratio is the design's. Never use `outline: none` without a replacement, and preserve system colors in forced-colors mode.

A focused element must never sit fully hidden behind anything pinned (2.4.11): a page header, footer or banner, or a card, toolbar or table column that sticks inside the content. Tab forwards and backwards past each one. The fix is `modern-css` → `reference/defensive.md` → *A scroller pads by whatever is pinned in it*. Recipes are in [reference/focus-and-keyboard.md](reference/focus-and-keyboard.md).

## Full keyboard support

Every pointer interaction needs a keyboard path. Follow the ARIA APG patterns: Escape closes overlays, arrow keys move within composite widgets, Tab moves between widgets, Enter and Space activate buttons.

Use only `tabindex="0"` to join the natural tab order and `tabindex="-1"` for programmatic focus. Positive values break that order. Composite widgets use roving tabindex, where the active item is `0` and every other is `-1`. Where focus must stay in an input, as in a combobox, use `aria-activedescendant` instead. Key maps per widget are in [reference/focus-and-keyboard.md](reference/focus-and-keyboard.md).

## Trap and restore focus

Prefer `<dialog>` opened with `showModal()`, which makes the background inert and handles Escape. A custom overlay sets `inert` on the background, `role="dialog"` and `aria-modal="true"` on itself. Either way, move focus inside on open and return it to the trigger on close.

Client-side route changes reset nothing. Update `document.title` and move focus to the new view's `<h1>` or `<main>`. Both recipes are in [reference/focus-and-keyboard.md](reference/focus-and-keyboard.md).

## Minimum hit area

WCAG 2.5.8's Level AA baseline is a 24×24 CSS-pixel target, or one of its exceptions (the 24px circle of an undersized target intersects no other target). That is the finding. 44×44px is a recommendation, never a finding.

An icon button is the bare glyph, with no padding, fill or border. Its hit area grows by an invisible overlay, a pseudo-element on the control, never by padding or a box around the glyph.

Never let extended hit areas overlap. Give decorative layers `pointer-events: none`, so a glow never swallows the clicks meant for the control beneath it.

Every drag interaction needs a single-pointer alternative, such as buttons or a menu that reorder or move the same item (2.5.7). Sizes, exceptions and collision rules are in [reference/hit-areas.md](reference/hit-areas.md).

## Label and type every control

Every input gets a `<label for>` or a wrapping `<label>`. A placeholder is never a label. Label and control share one hit target, with no dead zone between a checkbox and its text.

Give fields about the user a valid `autocomplete` token. Add a descriptive `name` attribute, plus the `type` and `inputmode` that summon the right keyboard. Never block paste; users paste passwords and one-time codes. See [reference/forms.md](reference/forms.md).

## Errors that announce

Mark failing fields `aria-invalid="true"`, point `aria-describedby` at the inline error text and focus the first invalid field, unless the first error is reported at the button. On focus, check that both the focus ring and the error remain visible. When submit validates, how an error is placed, and what a pending submit does are `ui-patterns` rules, pointed to from [reference/forms.md](reference/forms.md).

## Accessible names everywhere

Icon-only buttons need a descriptive `aria-label`. Visible label text must appear in the accessible name (2.5.3). Decorative elements get `aria-hidden="true"`, never on a focusable element.

## Pair color with a second cue

Status needs a redundant cue: an icon or text alongside the color (1.4.1). Only links are underlined, so the cue for a status is never an underline.

## Honor prefers-reduced-motion

Wrap movement, scale and blur in `@media (prefers-reduced-motion: no-preference)` so they are opt-in. Opacity fades, loading spinners, instant state changes and a brief press scale stay outside it. Under reduced motion, replace slides and scales with opacity cross-fades, and kill parallax and autoplay entirely. A spinner that stands still under the preference passes only on the terms in `motion` → *Gate motion behind the reduced-motion preference*. See [reference/motion-and-zoom.md](reference/motion-and-zoom.md).

## Nothing the user needs runs on a timer

Moving, blinking or scrolling content needs a visible pause control once it lasts more than 5 seconds. Auto-updating content needs one however long it runs, and a frequency control counts (2.2.2). Toasts carrying an action or an error stay until dismissed. The rules are in [reference/motion-and-zoom.md](reference/motion-and-zoom.md).

## Announce dynamic content

Three mechanisms, three jobs. `aria-describedby` carries field-specific validation. A polite live region (`role="status"`) carries non-urgent updates not tied to a control, such as toasts and result counts. `role="alert"` carries urgent errors not tied to a field, including one at the button that was pressed, and nothing else.

Repeated polite announcements need a stable empty region rendered before its text updates. Dynamically inserted alerts vary in support, so test them on the screen readers you target. See [reference/screen-readers.md](reference/screen-readers.md).

## Alt text by purpose

Decorative images get `alt=""`. Informative images describe the meaning. Functional images describe the action, never the picture. The full table is in [reference/screen-readers.md](reference/screen-readers.md).

## Structure is navigation

Use headings that describe their sections and form a coherent outline. Expose one visible primary `<main>` landmark. When repeated navigation or chrome precedes it, make a "Skip to content" link the first focusable element.

## Survive zoom and text resize

Text must survive 200% resize (1.4.4), and the page must reflow at 320px width without horizontal scrolling (1.4.10). Text containers take `min-height`, not `height`. Never set `maximum-scale=1` or `user-scalable=no` in the viewport meta. iOS input zoom is fixed by input text of at least `16px`, a type token the `design-system` owns.

## Before you finish

| Pattern | Fix |
| --- | --- |
| `outline: none`, `outline-none` or `outline-hidden` with no `focus-visible` replacement nearby | Restore the browser ring or add the design's focus token |
| `<div onClick` or `<span onClick` | Use `<button>`, or `<a href>` when it navigates |
| `role="button"` or `role="tab"` with no `onKeyDown` | Use the native element, or implement the APG key map |
| `tabIndex={1}` or any positive `tabindex` | Fix the DOM order and use `0` |
| A container that scrolls (`overflow`, `overflow-x` or `overflow-y` set to `auto` or `scroll`, and its content overflows) with no focusable child | `tabindex="0"`, `role="region"` and an accessible name (2.1.1) |
| A press-and-hold action (`:active` fill, a `pointerdown` timer) with no other path | Give it a path with no hold: one press of Space or Enter, or one screen-reader click, opens a confirm step. A held key is itself a timing requirement (2.1.1) |
| `disabled={!isValid}` on a submit button (a recommendation, never `HIGH`) | Keep it enabled and validate on submit |
| `{msg && <div role="status">`, region mounted with its text | Render the empty region first and update its text |
| `aria-live="assertive"` on a success toast | `role="status"` |
| `<img` with no `alt` attribute | `alt=""` if decorative, otherwise describe the purpose |
| `aria-label` whose text omits the visible label | Start the name with the visible text |
| `aria-hidden` on an ancestor of a button, link or input | Remove it, or make the subtree inert |
| `maximum-scale=1` or `user-scalable=no` | Remove it |
| Tooltip on a natively `disabled` control | Text beside it, or `aria-disabled` so it stays focusable |
| `onDragStart` or a drag library with no button alternative | Add a single-pointer path to the same result |
| Icon button grown with padding, a fill or a border to reach a size | Bare glyph, with a pseudo-element overlay carrying the hit area |

## Reporting

**Verification.** Where the run stands on this ladder belongs in the report:

- **A dev server is up** → drive the live app through the `local-browser` skill (`chrome-devtools` MCP) and read **real values** with `evaluate_script`: `getBoundingClientRect` for target size, focus events for tab order and keyboard traps, computed styles for whether the focus indicator is present and nothing suppresses, clips or covers it. Tab the flow in order, read computed names and roles from the accessibility tree, and confirm a visible focus indicator at every stop. `lighthouse_audit` (`mode: "snapshot"`, or `"navigation"` for a fresh load) sweeps the automatable criteria in one call; treat its output as a lead list, not the audit: it catches missing names and roles, and it cannot see focus order, keyboard traps, or whether a target is big enough to hit. **Every measured number on a rendered page is this pass's**; `skills/visual-review/SKILL.md` hands target sizes here rather than tabling its own.
- **No dev server** → audit the source statically: accessible names on every interactive element, keyboard handlers on non-native controls, focus styles, `prefers-reduced-motion` guards and form labels bound to their inputs. Mark every rendered criterion **not verified** rather than passed.
- **Screen-reader behavior and 200% zoom are asserted from code, not observed.** Say which findings are inferred. Automated coverage catches a fraction of real defects, so a clean audit is "clean on what was checkable", never "accessible".

Report every check you could not run as `Not verified`.

**Tracker.** File findings via `TRACKER.md` when the lead asks for tickets; otherwise return the audit inline.

**Builders.** The UI component builders carry `ark-ui` and build accessible primitives in place. A finding that keeps recurring is a builder-prompt problem, not an audit-frequency problem; say so when you see it.

**Format.** The severity ladder and the Output template are in [reference/reporting.md](reference/reporting.md); copy the template verbatim.

## References

- [reference/semantics-and-aria.md](reference/semantics-and-aria.md): native elements, landmarks, names, ARIA rules, disabled states
- [reference/focus-and-keyboard.md](reference/focus-and-keyboard.md): focus rings, skip link, tabindex, focus traps, APG key maps, route changes
- [reference/forms.md](reference/forms.md): labels, autocomplete and inputmode tables, paste, `novalidate`
- [reference/hit-areas.md](reference/hit-areas.md): target sizes, the invisible overlay, collisions, drag alternatives
- [reference/screen-readers.md](reference/screen-readers.md): hidden content, announcements, alt text, SVG, media
- [reference/motion-and-zoom.md](reference/motion-and-zoom.md): reduced motion, timed UI, zoom and reflow
- [reference/reporting.md](reference/reporting.md): the severity ladder and the Output template
