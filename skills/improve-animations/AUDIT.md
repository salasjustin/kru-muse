# Animation Audit Playbook

The eight audit categories, what to look for in each, and the exact target values to cite in findings and plans. Distilled from Emil Kowalski's design engineering philosophy ([emilkowal.ski](https://emilkowal.ski/)). Never approximate a value that appears here — copy it.

<!-- Kru adaptation of `emilkowalski/skills` (sha 3ee2f06) → `improve-animations/RULES.md`; edits: (1) the Motion `x`/`y`/`scale`
     shorthand finding is scoped to upstream's pre-14.2 versions, and from 14.2 Kru's correction holds (independent transforms are
     hardware accelerated, motion.dev/docs/performance: never plan a `transform`-string rewrite); (2) `will-change` and Motion-library
     rules added from `skills/motion/` in categories 4, 5 and 6; (3) the Radix origin variable stays (upstream dropped it;
     `skills/motion/` still covers Radix); (4) category 5's first bullet keeps Kru's `filter` allowance; (5) `../choreograph/SKILL.md`
     points at `${CLAUDE_PLUGIN_ROOT}/skills/motion/reference/choreography.md`; (6) the hover example moves a child, matching `motion`. The value set here is `motion`'s. -->


## 1. Purpose & frequency

Every animation must answer "why does this animate?" — spatial consistency, state indication, feedback, explanation, or preventing a jarring change. "It looks cool" on a frequently-seen element is not a purpose.

| Frequency | Decision |
| --- | --- |
| 100+ times/day (keyboard shortcuts, command palette toggle) | No animation. Ever. |
| Tens of times/day (hover effects, list navigation) | Remove or drastically reduce |
| Occasional (modals, drawers, toasts) | Standard animation |
| Rare / first-time (onboarding, feedback, celebrations) | Can add delight |

Hunt for: animations on keyboard-initiated actions, command palettes with open/close transitions (Raycast has none — correct), decorative motion on list items or hover states hit constantly. The strongest fix is often **delete the animation**.

## 2. Easing & duration

Decision order for easing:

- Entering or exiting → **`ease-out`** (starts fast, feels responsive)
- Moving / morphing on screen → **`ease-in-out`**
- Hover / color change → **`ease`**
- Constant motion (marquee, progress) → **`linear`**
- Default → **`ease-out`**

**`ease-in` on UI is always a finding** — it starts slow, delaying the exact moment the user is watching. Built-in CSS easings are too weak for deliberate motion; plans should introduce strong custom curves (as tokens, matching repo conventions):

```css
--ease-out: cubic-bezier(0.23, 1, 0.32, 1);        /* strong ease-out for UI */
--ease-in-out: cubic-bezier(0.77, 0, 0.175, 1);    /* strong ease-in-out for on-screen movement */
--ease-drawer: cubic-bezier(0.32, 0.72, 0, 1);     /* iOS-like drawer curve */
```

Duration budgets — **UI animations stay under 300ms. Modals, drawers, sheets, and toasts are the documented exceptions** (modals and drawers up to 500ms; Sonner-style toasts use 400ms `ease`):

| Element | Duration |
| --- | --- |
| Button press feedback | 100–160ms |
| Tooltips, small popovers | 125–200ms |
| Dropdowns, selects | 150–250ms |
| Modals, drawers | 200–500ms |
| Marketing / explanatory | Can be longer |

Hunt for: `ease-in` anywhere, bare `ease`/`linear` on entrances (Sonner-style toasts excepted), durations > 300ms on UI elements other than modals, drawers, sheets, and toasts, tooltip delay + animation on every tooltip in a toolbar (after the first, they should be instant).

## 3. Physicality & origin

- **Never `scale(0)`** — nothing in the real world appears from nothing. Target: `scale(0.9–0.97)` + `opacity: 0`.
- **Popovers/dropdowns/tooltips scale from their trigger**, not center:
  ```css
  .popover { transform-origin: var(--radix-popover-content-transform-origin); } /* Radix */
  .popover { transform-origin: var(--transform-origin); }                       /* Base UI */
  ```
  **Modals are exempt** — they appear centered; `transform-origin: center` is correct there. Do not report it.
- **Press feedback**: `transform: scale(0.97)` on `:active` with `transition: transform 160ms var(--ease-out)`. Keep it subtle (0.95–0.98).

Hunt for: `scale(0)`, pure-fade entrances with no initial transform, `transform-origin: center` (or none) on trigger-anchored elements, pressable elements with no press feedback.

## 4. Interruptibility

Check whether the same element can change target in flight. If it can, use a transition or spring that retargets from its current position.

- Entry without JS: `@starting-style` (legacy fallback: a `data-mounted` attribute set in `useEffect`).
- Gesture-driven motion should use springs — they carry velocity when interrupted.
- Spring configs, Apple-style (recommended): `{ type: "spring", duration: 0.5, bounce: 0.2 }`. Keep bounce subtle (0.1–0.3); reserve visible bounce for drag-to-dismiss and playful moments.
- **Asymmetric timing**: deliberate phases (press, hold, destructive confirm) animate slower; the system's response snaps. Symmetric timing on press-and-release is a finding.

- **Motion library**: an `AnimatePresence` whose mode fits where its children sit (`sync` different places, `wait` enter after exit, `popLayout` cross-fade in place) with a `key` on a swapping child; `initial={false}` on a state swap but never around an intentional entrance; one `layoutId` per shared pair, with no `initial`/`exit` on it.

Name the element that must change direction mid-animation. Check a short flick, a reversal past the threshold, a pause and a cancelled swipe against *Gesture physics* in `${CLAUDE_PLUGIN_ROOT}/skills/motion/reference/drag.md`. For a hold, try a second press during reset and slide off the control before completion.

## 5. Performance

- **Default to `transform` and `opacity` for movement.** `filter` (a short blur on exit or swap), `clip-path` reveals and one measured `height` are allowed, not findings. `width`/`margin`/`padding`/`top`/`left` trigger layout + paint + composite and are the finding.
- Flag `transition: all` and shorthand that omits the property. Both can animate an unintended change.
- **Motion's `x`/`y`/`scale` shorthands are not a finding from `motion` 14.2** — from that version independent transforms are hardware accelerated on HTML elements, like `transform` (they run through WAAPI where eligible, [motion.dev/docs/performance](https://motion.dev/docs/performance)). On 14.2+ never plan a rewrite into a `transform` string. **Before 14.2** they run on the main thread and drop frames under load. Target: upgrade to `motion` 14.2+; on older versions, the full transform string, `animate={{ transform: "translateX(100px)" }}`. Layout animations (`layout`, `layoutId`) still run on the main thread in every version.
- **`will-change` on a transform property or `filter` makes the element the containing block of its `position: fixed` descendants.** Add it only after a stutter or a 1–2px shift is seen, naming the property, never `all`.
- **Don't drive child transforms via a CSS variable on the parent** — it recalcs styles for all children. Set `transform` directly on the element.
- CSS (and WAAPI) beat rAF-based JS under load — use CSS for predetermined motion, JS/springs for dynamic and gesture-driven motion.
- Keep transition-time `filter: blur()` under 20px — heavy blur is expensive, especially in Safari.

Hunt for: `transition: all`, animated layout properties, Motion shorthand props on busy pages (on versions before 14.2), layout animations on busy pages, `will-change: all` or on an element that never animates, `setProperty('--x', …)` driving child transforms, rAF loops doing what CSS could.

## 6. Accessibility

Check the computed styles in each state with reduced motion enabled. A more specific selector can restore movement. Test that closed controls stay out of the tab order and ignore clicks even while mounted.

```css
@media (prefers-reduced-motion: reduce) {
  .element { animation: fade 0.2s ease; } /* keep opacity/color, drop movement */
}
@keyframes fade { from { opacity: 0; } }
@media (hover: hover) and (pointer: fine) {
  .element:hover .element-surface { transform: scale(1.05); } /* move a child, not the hovered box; touch fires false hovers on tap */
}
```

Reduced motion means fewer and gentler animations, **not zero** — keep transitions that aid comprehension, remove position changes. In JS: `useReducedMotion()` and branch transform values.

`MotionConfig reducedMotion="user"` drops transform and layout animation but keeps opacity, and blur still runs — branch on `useReducedMotion()` where `filter` animates. A theme toggle with color transitions needs every transition suppressed for the swap (style flush, restore after the next frame), or the switch smears.

Hunt for: movement with no `prefers-reduced-motion` handling, blur left running under reduced motion, a theme toggle with no transition suppression, ungated `:hover` motion, reduced-motion implementations that nuke all feedback.

## 7. Cohesion & tokens

- Motion should match the product's personality — playful can be bouncier, a dashboard stays crisp. Mismatched personality across components is a finding.
- Curves and durations should live as shared tokens. Five hand-typed cubic-beziers that almost match is a consolidation finding.
- Everything-at-once group entrances where a **30–80ms stagger** belongs. Stagger is decorative — it must never block interaction. For group entrances, follow `${CLAUDE_PLUGIN_ROOT}/skills/motion/reference/choreography.md` (one entrance per container, non-uniform delays).
- A jarring crossfade that shows two overlapping states can be masked with subtle `filter: blur(2-4px)` during the transition.

Hunt for: duplicated near-identical easings/durations, one bouncy component in a crisp app, list/grid entrances with no stagger, crossfades that visibly double-expose.

## 8. Missed opportunities

The additive category — places that don't animate but should:

- State changes that teleport (content swaps, layout jumps) where a brief transition would prevent a jarring change.
- Spatially-connected UI (a panel that appears from a trigger) with no motion explaining where it came from.
- Rare, high-emotion moments (first-run, success, celebration) rendered with none of the delight budget they're allowed.
- `translate` percentages (`translateY(100%)` = element's own height) and `clip-path: inset()` reveals as tools for these — no hardcoded pixel offsets.

Report at most 4, grounded in actual UX seams you observed — not a wishlist.
