<!-- the base-rule paragraph under *Interruptible animations* is adapted from `jakubkrehel/make-interfaces-feel-better` (main, sha 2a1d3affe5ba207b68e084feef52b3254e9f7485) → `animations.md`, MIT © 2026 Jakub Krehel. -->
<!-- the hover rule under *High-frequency motion* (move a child, not the hovered box) is adapted from `pbakaus/impeccable` (main, sha ba1ff6f68a9f5ac8b0ef3275214765a0ec41a83f), Apache-2.0. -->
<!-- *Test it by interrupting it* is adapted from `emilkowalski/skills` (main, sha 82d613b20ae1ef6e8c1951232d8f8edabf784f95) → `skills/interrupt-ui/SKILL.md`, MIT © 2026 Emil Kowalski. -->
<!-- *Changes nobody caused snap*, *Replay a one-shot animation* and *Changing numbers and words* adapt techniques from `Jakubantalik/transitions.dev` (main, sha c9e195088f3d7018d29f859e0e6d1d7d8634355a), in our own words with the `motion` value set. Its license allows use and modification but not redistributing the collection, so no recipe is copied. -->
# Transitions

Recipes for interruptible transitions, press feedback, a shared spring, first-render behavior, theme switches and the reduced-motion fallback. Staged entrances and exits live in [enter-exit.md](enter-exit.md), and icon swaps in [icon-transitions.md](icon-transitions.md).

## Interruptible animations

| | CSS transitions | CSS keyframe animations |
| --- | --- | --- |
| **Behavior** | Interpolate toward the latest state | Run on a fixed timeline |
| **Interrupted** | Retarget mid-flight and reverse | Snap or restart from the beginning |
| **Use for** | Hover, toggle, open and close | Sequences that run once, such as enters and loading |

```css
/* Good: clicking again mid-animation reverses smoothly */
.drawer {
  transform: translateX(-100%);
  transition: opacity 150ms var(--ease-drawer);
  opacity: 0;
}
.drawer.open {
  transform: translateX(0);
  opacity: 1;
}

@media (prefers-reduced-motion: no-preference) {
  .drawer {
    transition-property: transform, opacity;
    transition-duration: 280ms;
  }
}

/* Bad: closing mid-animation snaps */
.drawer.open {
  animation: slideIn 280ms var(--ease-drawer) forwards;
}
```

Declare the `transition` on the element's base rule, as `.drawer` does above. One declared only on the state selector (`:hover`, `.open`, `[data-state="open"]`) animates into the state and snaps back out of it, and a reversal mid-flight has nothing to retarget.

### Test it by interrupting it

An animation is interruptible when it turns around from where it is. Three rules hold every fix: animate from the element's current value, never from where the last animation would have ended; never make the user wait (no disabled trigger, no ignored or queued click); and change state on the click, so the animation shows the state rather than decides it.

Slow the animation in DevTools' Animations panel, then interrupt it at about 30% and 70% of its duration. Close it while it opens and open it while it closes; toggle it five times in a second and check it ends in the last click's state; switch to a third tab before the second settles; press Escape halfway and check focus returns to the trigger; click the page behind a closing overlay; grab a moving drawer and let go. Click through demo data only, on a local or test environment.

| What you see | Cause | Fix |
| --- | --- | --- |
| Jumps to fully open, then closes | `@keyframes` start from their first frame | A transition between two states, with `@starting-style` or a `data-mounted` attribute for the entry |
| Restarts from zero on every click | A changing `key`, or `initial` values applied again | Keep the element mounted and change its state |
| Clicks do nothing until it finishes | An `isAnimating` guard or a disabled trigger | Delete the guard |
| New content waits for the old to leave | `AnimatePresence mode="wait"` | `mode="popLayout"`; `wait` stays for two dense views in a container that resizes both ways ([choreography.md](choreography.md#sequence-when-to-wait)) |
| The page stays blocked after closing | The overlay catches clicks while it fades | `pointer-events: none` as soon as closing starts |
| Disappears, or stays, after quick toggles | A stale timeout or `animationend` still fires | Cancel it on every change and check the current state before unmounting |
| A drawer stops dead when grabbed or released | A fixed duration that starts from zero speed | A spring from the current position and velocity |

Keyframes stay right for what never reverses: spinners, a one-time entrance. A library's own mechanism comes first: Base UI's `data-starting-style` / `data-ending-style`, and Motion's `animate`, which continues from the current value.

## Scale on press

`--ease-out` is the project's strong ease-out token, `cubic-bezier(0.23, 1, 0.32, 1)` by default (see *Ease out, and move on a curve* in `SKILL.md`).

```css
.button {
  transition-property: scale;
  transition-duration: 160ms;
  transition-timing-function: var(--ease-out);
}

.button:not(:disabled):active {
  scale: 0.97;
}
```

```tsx
// Tailwind
<button className="transition-transform duration-[160ms] ease-[cubic-bezier(0.23,1,0.32,1)] enabled:active:scale-[0.97]">
  Click me
</button>

// Motion
<motion.button
  whileTap={disabled ? undefined : { scale: 0.97 }}
  transition={{ duration: 0.16, ease: [0.23, 1, 0.32, 1] }}
  disabled={disabled}
>
  Click me
</motion.button>
```

Under `MotionConfig reducedMotion="user"` the `whileTap` scale is disabled, so pair it with an opacity or color change (`whileTap={{ scale: 0.97, opacity: 0.85 }}`) to keep the feedback.

`:enabled` never matches a link. A button that can render as `<a>` uses `:not(:disabled):active`, or `not-disabled:active:` in Tailwind 4.

### Static prop pattern

Where the button has no variant API to carry the opt-out, apply the scale class conditionally on a `static` prop:

```tsx
const tapScale = "enabled:active:scale-[0.97]";

function Button({ static: isStatic, className, children, ...props }) {
  return (
    <button
      className={cn(
        "transition-transform duration-[160ms] ease-[cubic-bezier(0.23,1,0.32,1)]",
        !isStatic && tapScale,
        className,
      )}
      {...props}
    >
      {children}
    </button>
  );
}

// Usage
<Button>Click me</Button>           {/* scales on press */}
<Button static>Submit</Button>       {/* no scale */}
```

## One transition for the surface

`MotionConfig` sets the default transition for every `motion` element inside it. A child overrides it only where it differs, as a tab indicator on `--ease-in-out` does:

```tsx
<MotionConfig transition={{ duration: 0.2, ease: [0.23, 1, 0.32, 1] }}>
  <Dialog />
</MotionConfig>
```

## Skip animation on page load

The icon recipe in [icon-transitions.md](icon-transitions.md#motion) shows `initial={false}` used correctly. It suits icon swaps, toggles, tabs and segmented controls, anything with a default state on page load.

Setting it around a first-time entrance skips that entrance entirely. Check the component on a full page refresh before adding it.

```tsx
// Bad: initial={false} skips the staggered page enter
<AnimatePresence initial={false}>
  <motion.div initial="hidden" animate="visible" variants={...}>
    ...
  </motion.div>
</AnimatePresence>
```

## Suppress transitions on theme switch

Inject a stylesheet that turns off every transition, force a style flush so the new colors commit while it applies, then remove it after the next frame:

```tsx
"use client";

import { useEffect } from "react";

export function DisableThemeTransitions() {
  useEffect(() => {
    const mql = window.matchMedia("(prefers-color-scheme: dark)");

    const handleChange = () => {
      const style = document.createElement("style");
      style.append(
        document.createTextNode(
          "*,*::before,*::after{transition:none !important}"
        )
      );
      document.head.append(style);

      void document.body.offsetHeight; // forces a synchronous style flush

      requestAnimationFrame(() => {
        requestAnimationFrame(() => style.remove());
      });
    };

    mql.addEventListener("change", handleChange);
    return () => mql.removeEventListener("change", handleChange);
  }, []);

  return null;
}
```

The new theme resolves while the override is still in the document, so no transition starts. The nested `requestAnimationFrame` removes the override only after that paint.

That covers the OS-level change. An in-app toggle needs the same steps around its own flip: apply the override, change the theme, flush and remove. `next-themes` ships this as `disableTransitionOnChange`.

## Changes nobody caused snap

Animate a change the user made or a live event brought in. Anything else lands at once:

- **A swapped result set.** A filter, search or page change replaces the rows. The user caused the swap, not each row, so the new set appears at once or with one fade on the container, never an entrance per row. A sort that keeps the same rows may move them ([layout-animation.md](layout-animation.md)).
- **Rows a virtualized list mounts.** Each mount looks new to an entrance animation, so scrolling replays it on every row. Rows in a virtual list never enter.
- **Repositioning.** An indicator or popover that moves because the window resized or the layout shifted snaps to its new place.
- **A reset for a new run.** A progress bar going back to zero jumps there and never drains backwards. Suspend its transition, set the value, flush and restore, the same steps as the theme switch above.

The first render is the same case: *Skip animation on page load*.

## Replay a one-shot animation

Keep the lasting state and the one-time effect on separate classes: `.is-invalid` stays while the field is wrong, and `.is-shaking` plays the shake. Adding a class the element already has starts nothing, so a second failed submit stays still. Restart the effect on each event: remove the class, read a layout property such as `offsetWidth` to flush, add it again and remove it on `animationend`. Or call `element.animate()`, which plays each time it is called. Tying the shake to the state class makes the error color and message blink off and on with every replay.

```js
function shake(el) {
  el.classList.remove("is-shaking");
  void el.offsetWidth; // flush, so the next add restarts the animation
  el.classList.add("is-shaking");
  el.addEventListener("animationend", () => el.classList.remove("is-shaking"), { once: true });
}
```

A shake is movement, so it sits behind the reduced-motion gate; the error color and message carry the state without it.

## Changing numbers and words

When a value changes in place, such as a count, a price or a status word, move only the characters that changed. Digits that stay the same, and the letters the old and new word share, hold still. A changed digit enters from below when the value rises and from above when it falls, so the direction means something. Size the offset in `em` so it scales with the type, and set tabular digits (`typography`) so the width does not jump. Use the icon cross-fade values in `SKILL.md`.

A change the user caused may roll visibly. A value a live feed updates every few seconds changes quietly: a cross-fade, or no motion at all.

A screen reader reads split digits one by one. Mark the animated spans `aria-hidden="true"` and keep the whole value once in visually hidden text beside them.

## High-frequency motion

```css
/* Good: a hover seen tens of times a day gets a minimal transition */
.row:hover {
  background-color: var(--surface-hover);
  transition: background-color 100ms ease;
}

/* Bad: every hover replays a full entrance */
.row:hover .row-icon {
  animation: bounceIn 500ms;
}
```

A hover that moves something moves a child, never the hovered element's own box: `.row:hover .row-chevron { transform: translateX(2px) }`. Moving the element itself moves its hit area, so a pointer near the edge falls off, the hover ends and it flickers. A preview delay sits on entering the hover only, so leaving is immediate; a hover submenu is the exception and keeps a short close delay, so a diagonal move to it doesn't close it.

## Reduced-motion fallback

The opacity fade runs for everyone, and movement, scale and blur join it only without the preference:

```css
.panel {
  transition: opacity 150ms var(--ease-out);
}

@media (prefers-reduced-motion: no-preference) {
  .panel {
    transition-property: opacity, translate, scale, filter;
    transition-duration: 250ms;
  }
}
```

In Tailwind, prefix movement, scale and blur utilities with `motion-safe:`. In Motion, wrap the app in `<MotionConfig reducedMotion="user">`. It turns off transform and layout animations under the preference and keeps opacity. Blur still runs there, so branch on `useReducedMotion()` where a recipe animates `filter`.
