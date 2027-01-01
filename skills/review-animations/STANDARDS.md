# Animation Standards Reference

The precise values, curves, and rules behind the review. Cite these in findings instead of approximating. Distilled from Emil Kowalski's design engineering philosophy.

<!-- Kru adaptation of `emilkowalski/skills` (sha 3ee2f06) → `improve-animations/RULES.md`; edits: (1) the Motion `x`/`y`/`scale`
     shorthand note keeps Kru's correction (independent transforms are hardware accelerated, motion.dev/docs/performance: never
     rewrite them into a `transform` string), scoped to upstream's `motion` 14.2; (2) *Motion library
     rules* added from `skills/motion/` (`AnimatePresence` mode, `initial={false}`, `layoutId`, `MotionConfig reducedMotion` and blur,
     theme-switch suppression) and the `will-change` containing-block note in *Performance*; (3) the Low Power Mode line in *Debugging*,
     adapted from `vercel-labs/web-interface-guidelines` (sha 434b7f9, MIT © 2025 Vercel Labs); (4) the Radix origin variable stays
     (upstream dropped it; `skills/motion/` still covers Radix); (5) the *Performance* first bullet keeps Kru's `filter` allowance;
     (6) `../choreograph/SKILL.md` points at `${CLAUDE_PLUGIN_ROOT}/skills/motion/reference/choreography.md`; (7) the exit-focus line in *Accessibility*, adapted from `jakubkrehel/make-interfaces-feel-better` (sha 2a1d3af, MIT © 2026 Jakub Krehel); (8) the hover example moves a child and the stagger example keeps its hidden state in the keyframe, matching `motion`. The value set here is `motion`'s. -->


## Should it animate? (frequency table)

| Frequency | Decision |
| --- | --- |
| 100+ times/day (keyboard shortcuts, command palette toggle) | No animation. Ever. |
| Tens of times/day (hover effects, list navigation) | Remove or drastically reduce |
| Occasional (modals, drawers, toasts) | Standard animation |
| Rare / first-time (onboarding, feedback, celebrations) | Can add delight |

**Never animate keyboard-initiated actions** — they repeat hundreds of times daily; animation makes them feel slow and disconnected. (Raycast has no open/close animation — correct for something used hundreds of times a day.)

Valid purposes for motion: spatial consistency, state indication, explanation, feedback, preventing jarring change. "It looks cool" on a frequently-seen element is not valid.

## Easing

Decision order:
- Entering or exiting → **`ease-out`** (starts fast, feels responsive)
- Moving / morphing on screen → **`ease-in-out`**
- Hover / color change → **`ease`**
- Constant motion (marquee, progress) → **`linear`**
- Default → **`ease-out`**

**Never `ease-in` on UI.** It starts slow, delaying the exact moment the user is watching. `ease-out` at 200ms *feels* faster than `ease-in` at 200ms.

Built-in CSS easings are too weak. Use strong custom curves:

```css
--ease-out: cubic-bezier(0.23, 1, 0.32, 1);        /* strong ease-out for UI */
--ease-in-out: cubic-bezier(0.77, 0, 0.175, 1);    /* strong ease-in-out for on-screen movement */
--ease-drawer: cubic-bezier(0.32, 0.72, 0, 1);     /* iOS-like drawer curve (Ionic) */
```

Find curves at [easing.dev](https://easing.dev/) or [easings.co](https://easings.co/) — don't hand-roll from scratch.

## Duration

| Element | Duration |
| --- | --- |
| Button press feedback | 100–160ms |
| Tooltips, small popovers | 125–200ms |
| Dropdowns, selects | 150–250ms |
| Modals, drawers | 200–500ms |
| Marketing / explanatory | Can be longer |

**Rule: UI animations stay under 300ms. Modals, drawers, sheets, and toasts are the documented exceptions** (modals and drawers up to 500ms; toasts use Sonner's 400ms `ease`, see Cohesion). A 180ms dropdown feels more responsive than a 400ms one. Faster spinners make load feel faster (same actual time). Instant tooltips after the first (skip delay + animation) make a toolbar feel faster.

## Physicality

- **Never `scale(0)`.** Start from `scale(0.9–0.97)` + `opacity: 0`. Nothing in the real world appears from nothing.
- **Origin-aware popovers.** Scale from the trigger, not center:
  ```css
  .popover { transform-origin: var(--radix-popover-content-transform-origin); } /* Radix */
  .popover { transform-origin: var(--transform-origin); }                       /* Base UI */
  ```
  **Modals are exempt** — they appear centered in the viewport, keep `transform-origin: center`.
- **Button press feedback.** `transform: scale(0.97)` on `:active`, `transition: transform 160ms var(--ease-out)`. Subtle (0.95–0.98). Applies to any pressable element.

## Springs

Feel natural because they simulate physics; no fixed duration — they settle on parameters. Use for: drag with momentum, "alive" elements (Dynamic Island), interruptible gestures, decorative mouse-tracking.

```js
// Apple-style (easier to reason about) — recommended
{ type: "spring", duration: 0.5, bounce: 0.2 }

// Traditional physics (more control)
{ type: "spring", mass: 1, stiffness: 100, damping: 10 }
```

Keep bounce subtle (0.1–0.3); avoid bounce in most UI — reserve for drag-to-dismiss and playful interactions. Springs maintain velocity when interrupted (keyframes restart from zero), so they're ideal for gestures users may reverse mid-motion.

Mouse interactions: interpolate with `useSpring` rather than tying value directly to mouse position (direct = artificial, no momentum). Only do this when the motion is decorative.

## Interruptibility

Use transitions or springs when the same element must reverse in flight. A new item entering while another enters is a separate animation.

```css
/* Interruptible — good for dynamic UI */
.toast { transition: transform 400ms ease; }

/* Not interruptible — avoid for dynamic UI */
@keyframes slideIn { from { transform: translateY(100%); } to { transform: translateY(0); } }
```

Use `@starting-style` for entry without JS:

```css
.toast {
  opacity: 1; transform: translateY(0);
  transition: opacity 400ms ease, transform 400ms ease;
  @starting-style { opacity: 0; transform: translateY(100%); }
}
```

Legacy fallback: `useEffect(() => setMounted(true), [])` + `data-mounted` attribute.

## Asymmetric timing

Slow where the user is deciding, fast where the system responds.

```css
.overlay { transition: clip-path 200ms var(--ease-out); }            /* release: fast */
.button:active .overlay { transition: clip-path 2s linear; }  /* press: slow, deliberate */
```

## Performance

- **Default to `transform` and `opacity` for movement** — they skip layout/paint and run on the GPU. `filter` (a short blur on exit or swap), `clip-path` reveals and one measured `height` are allowed, not findings. `padding`/`margin`/`width`/`top`/`left` trigger all three rendering steps and are the finding.
- **Don't drive child transforms via a CSS variable on the parent** — it recalcs styles for all children. Set `transform` directly on the element.
  ```js
  element.style.setProperty('--swipe-amount', `${d}px`); // bad: recalc on all children
  element.style.transform = `translateY(${d}px)`;        // good: only this element
  ```
- **Motion's `x`/`y`/`scale` shorthands are fine from `motion` 14.2.** From that version independent transforms are hardware accelerated on HTML elements, like `transform` itself — Motion runs them through WAAPI where eligible ([motion.dev/docs/performance](https://motion.dev/docs/performance)). On 14.2+ never report them, and never rewrite them into a `transform` string. Before 14.2 they run on the main thread via rAF and drop frames under load, so on those versions the fix is an upgrade, or the full transform string. Layout animations (`layout`, `layoutId`) run on the main thread in every version.
- **`will-change`** only after you have seen the first frame stutter or the element shift 1–2px; name the property (never `all`). On a transform property or `filter` it makes the element the containing block of its `position: fixed` descendants, so a fixed modal or tooltip inside it stops tracking the viewport.
- **CSS animations beat JS under load** — they run off the main thread; rAF-based animations stutter while the browser loads/scripts/paints. Use CSS for predetermined motion, JS for dynamic/interruptible.
- **WAAPI** gives JS control with CSS performance (hardware-accelerated, interruptible, no library):
  ```js
  element.animate([{ clipPath: 'inset(0 0 100% 0)' }, { clipPath: 'inset(0 0 0 0)' }],
    { duration: 1000, fill: 'forwards', easing: 'cubic-bezier(0.77, 0, 0.175, 1)' });
  ```

## Transforms & clip-path

- **`translate` percentages** are relative to the element's own size — `translateY(100%)` moves by the element's height regardless of dimensions (how Sonner/Vaul position toasts/drawers). Prefer over hardcoded px.
- **`scale()` scales children too** (font, icons, content) — a feature for press feedback.
- **3D**: `rotateX/Y` + `transform-style: preserve-3d` for depth/orbit/flip without JS.
- **`clip-path: inset(t r b l)`** is a powerful animation tool: each value eats in from that side. Uses: reveal-on-scroll (`inset(0 0 100% 0)` → `inset(0 0 0 0)`), hold-to-delete overlay, seamless tab color transitions (duplicate + clip the active copy), comparison sliders.

## Motion library rules

- **`AnimatePresence` mode by where the children sit**: `sync` (default) when they occupy different places, `wait` when the new child may enter only after the old one left, `popLayout` when they cross-fade in the same place. A child that swaps for another needs a `key` that changes with the state.
- **`initial={false}`** on an `AnimatePresence` that wraps a state swap, so the default state does not animate in on first render. Around an intentional entrance (a staggered hero) it skips the entrance — a finding the other way.
- **`layoutId`**: one id per shared pair; unrelated elements sharing one animate into each other. No `initial`/`exit` on a `layoutId` element — they run during the move.
- **Animated height** measures an inner wrapper and animates the outer element to that number; never `height: "auto"` on a container whose children swap.
- **`MotionConfig reducedMotion="user"`** drops transform and layout animation but keeps opacity, and **blur still runs** — branch on `useReducedMotion()` where a recipe animates `filter`.
- **Theme switch**: suppress every transition for the swap (inject `transition: none !important`, force a style flush, remove after the next frame), or each color transition fires at once and the switch smears.

## Gestures & drag

- Check a short flick, a reversal past the threshold, a pause and a cancelled swipe against *Gesture physics* in `${CLAUDE_PLUGIN_ROOT}/skills/motion/reference/drag.md`. For a hold, try a second press during reset and slide off the control before completion.
- **Damping at boundaries**: dragging past a natural edge moves less the further you go (real things slow before stopping).
- **Pointer capture** once dragging starts, so it continues when the pointer leaves bounds.
- **Multi-touch protection**: ignore extra touch points after the drag begins (`if (isDragging) return`) — prevents jumps.
- **Friction over hard stops** — allow over-drag with rising resistance rather than an invisible wall.

## Masking imperfect crossfades

When a crossfade shows two overlapping states despite tuning easing/duration, add subtle `filter: blur(2-4px)` during the transition to blend them into one perceived transformation. Keep blur < 20px (heavy blur is expensive, especially Safari).

## Stagger

Stagger group entrances; 30–80ms between items. Longer delays feel slow. Stagger is decorative — never block interaction while it plays. For group entrances, follow `${CLAUDE_PLUGIN_ROOT}/skills/motion/reference/choreography.md` (one entrance per container, non-uniform delays).

```css
.item { animation: fadeIn 300ms var(--ease-out) both; } /* hidden state in the keyframe, never the base rule */
.item:nth-child(2) { animation-delay: 50ms; }
.item:nth-child(3) { animation-delay: 90ms; }
@keyframes fadeIn { from { opacity: 0; transform: translateY(8px); } }
```

## Accessibility

```css
@media (prefers-reduced-motion: reduce) {
  .element { animation: fade 0.2s ease; } /* keep opacity/color, drop transform-based motion */
}
@keyframes fade { from { opacity: 0; } }
@media (hover: hover) and (pointer: fine) {
  .element:hover .element-surface { transform: scale(1.05); } /* move a child, not the hovered box; gate hover motion — touch fires false hovers on tap */
}
```

```jsx
const reduce = useReducedMotion();
const closedX = reduce ? 0 : '-100%';
```

Reduced motion means fewer and gentler animations, not zero — keep transitions that aid comprehension, remove movement/position changes.

An exit leaves the element out of the focus order: a closed panel kept mounted at `opacity: 0` with no `inert` (or primitive focus management) still takes Tab and clicks, and a dismissal held open to let a fade finish is a finding.

## Debugging (recommend in reviews when feel is uncertain)

- **Slow motion**: bump duration 2–5× or use DevTools animation inspector. Check colors crossfade cleanly, easing doesn't stop abruptly, `transform-origin` is right, coordinated properties stay in sync.
- **Frame-by-frame**: Chrome DevTools Animations panel reveals timing drift between coordinated properties.
- **Real devices** for gestures (drawers, swipe) — connect a phone, hit the dev server by IP, use Safari remote devtools.
- **Low Power Mode and desktop Safari** — iOS Low Power Mode throttles frame callbacks, so JS-driven motion that is smooth on a dev machine stutters there.
- **Fresh eyes next day** — imperfections invisible during development surface later.

## Cohesion

Match motion to the component's personality: playful can be bouncier; a professional dashboard should be crisp and fast. Sonner feels right partly because easing, duration, design, and even the name are in harmony — slightly slower, `ease` rather than `ease-out`, to feel elegant. Opacity + height in entering/exiting lists is trial and error; there's no formula — adjust until it feels right.
