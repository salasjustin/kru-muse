<!-- the SVG `<g>` and scale-a-wrapper notes in *Performance notes* are technique adapted from `vercel-labs/web-interface-guidelines` (main, sha 434b7f91364665f2f733b310ec54809bf8f37937) → `README.md`, MIT © 2025 Vercel Labs. The unseen-loop note is adapted from `pbakaus/impeccable` (sha ba1ff6f, Apache-2.0); its one-loop-in-view sentence from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/interactions.md`, `references/motion.md`, MIT © 2026 Leonxlnx. -->
# Performance

Recipes for transition specificity, compositing hints, performance notes and loading Motion in parts.

## Transition only what changes

`transition: all` animates properties nobody meant to animate, such as colors on a theme flip. On layout properties such as `width` and `padding` it re-runs layout on every frame. Tailwind's bare `transition` is a curated list rather than `all`, and still covers more than most elements change.

```css
/* Good: only what changes */
.button {
  transition-property: scale, background-color;
  transition-duration: 160ms;
  transition-timing-function: var(--ease-out);
}

/* Bad: everything */
.button {
  transition: all 160ms var(--ease-out);
}
```

```tsx
// Tailwind's built-in `ease-out` is the weak `cubic-bezier(0,0,0.2,1)`, so these name the house curve
// Good: explicit properties
<button className="transition-[scale,background-color] duration-[160ms] ease-[cubic-bezier(0.23,1,0.32,1)]">

// Bad: transition all
<button className="transition-all duration-[160ms] ease-[cubic-bezier(0.23,1,0.32,1)]">
```

In Tailwind 4, `transition-transform` covers `transform, translate, scale, rotate`, and in Tailwind 3 only `transform`. Use it when animating transforms alone. Mixing transform and other properties takes the bracket syntax, as in `transition-[scale,opacity,filter]`.

## Use will-change sparingly

`will-change` promotes an element to its own compositing layer ahead of time. Without it the browser promotes when the animation starts, and that one-time promotion can stutter on the first frame. Each extra layer costs memory, so never add it preemptively.

The same promotion can also move the element by `1px`–`2px` on the first or last frame, most visibly in Safari on iOS. `will-change: transform` keeps the layer for the whole animation and removes the jump.

```css
/* Good: names the property that animates */
.animated-card {
  will-change: scale, opacity;
}

/* Bad: never all */
.animated-card {
  will-change: all;
}

/* Bad: these never composite */
.animated-card {
  will-change: background-color, padding;
}
```

| Property | Worth `will-change` |
| --- | --- |
| `transform`, `translate`, `scale`, `rotate` | Yes |
| `opacity` | Yes |
| `filter` | Yes |
| `clip-path` | Rarely, since compositing it is not reliable across browsers |
| `top`, `left`, `width`, `height` | No |
| `background`, `border`, `color` | No |

`will-change` on a transform property or `filter` makes the element the containing block for its `position: fixed` descendants, so a fixed modal or tooltip inside it stops tracking the viewport. Any of these values also creates a stacking context, which can reorder `z-index` against siblings.

## Performance notes

**Animate `transform` and `opacity`.** They skip layout and paint and run on the compositor. Animating `padding`, `margin`, `height` or `width` triggers all three rendering steps. Measured height is the one exception worth making.

**Motion's `x`, `y` and `scale` are fine from `motion` 14.2.** Motion's performance docs state that independent transforms are hardware accelerated, like animating `transform` directly, and that Motion runs on WAAPI where an animation is eligible. From 14.2 that holds for `x`, `y`, `scale` and `rotate` on HTML elements, so write `animate={{ x: 100 }}` and never rewrite it into a `transform` string for speed. Before 14.2 they run on `requestAnimationFrame` on the main thread and drop frames under load: upgrade, or use the full `transform` string. See [motion.dev/docs/performance](https://motion.dev/docs/performance).

**Some Motion animations stay on the main thread in every version:** layout animations (`layout`, `layoutId`), animations with `onUpdate` or `transformTemplate`, inertia (drag momentum), and values driven every frame by a motion value (drag, `useTransform`).

**A CSS variable on a parent recalculates every child.** Changing a custom property on a container makes the browser recalculate styles for all its descendants. In a drawer with many items, updating `--swipe-amount` on the container is expensive. Set `transform` on the element that moves.

```js
// Bad: triggers recalc on all children
element.style.setProperty('--swipe-amount', `${distance}px`);

// Good: only affects this element
element.style.transform = `translateY(${distance}px)`;
```

**CSS beats JS while the main thread is busy.** A CSS animation of `transform` and `opacity` runs on the compositor, off the main thread, so it stays smooth while the page loads, runs scripts or paints. An animation driven from `requestAnimationFrame` on every frame, a Motion layout animation included, drops frames then. Use CSS for predetermined motion, and JavaScript or a spring for motion that is dynamic or interruptible. A shared layout animation on a tab bar that drops frames during page loads is a case for a CSS transition.

**WAAPI is CSS performance with JavaScript control.** `element.animate()` is hardware accelerated, interruptible and needs no library:

```js
element.animate([{ clipPath: 'inset(0 0 100% 0)' }, { clipPath: 'inset(0 0 0 0)' }], {
  duration: 1000,
  fill: 'forwards',
  easing: 'cubic-bezier(0.77, 0, 0.175, 1)',
});
```

**A loop nobody sees stops.** Pause a nonessential loop when it leaves the viewport (`IntersectionObserver`) or the tab is hidden (`visibilitychange`); otherwise it burns battery and main-thread time for nothing. Of the loops in view, one plays; the rest wait for the reader to press play, since two moving pictures split attention and neither gets read. A loop plays inside the frame it explains, with its pause control in that frame's corner.

**Keep blur under `20px`.** A heavy blur is expensive, most of all in Safari.

**Rotate or scale part of an SVG through a `<g>`.** Put the transform on a `<g>` wrapper with `transform-box: fill-box; transform-origin: center`. Without it the origin is the SVG viewport's corner, so a spinning icon orbits instead of spinning.

**Scale a wrapper, not the text.** Scaling a text node mid-animation changes its anti-aliasing, so the glyphs shimmer or go soft. Animate a wrapper around the text; if it still shimmers, give that wrapper `will-change: transform` for the duration only.

## Lazy Motion

`LazyMotion` loads Motion's features separately from the components, and the `m` components are the ones that work inside it:

```tsx
import { domMax, LazyMotion, MotionConfig } from "motion/react";
import * as m from "motion/react-m";

<LazyMotion features={domMax}>
  <MotionConfig reducedMotion="user">{children}</MotionConfig>
</LazyMotion>
```

| Feature set | Covers |
| --- | --- |
| `domAnimation` | Animations, variants, exits and the hover, tap and focus gestures |
| `domMax` | Everything in `domAnimation`, plus drag, pan and layout animation |

Follow what the project already does. Never add `LazyMotion` to a project that imports `motion` directly, since mixing the two loads the full bundle anyway.
