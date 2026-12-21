<!-- the guard in *Image reveal on scroll* and the true-pair line in *Comparison slider* are adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/motion.md`, `references/architecture.md`, MIT © 2026 Leonxlnx. -->
# clip-path

Recipes for animating with `clip-path`. It moves nothing, so it needs no layout and no extra DOM. Do not count on it being composited: support varies across browsers. Hold, release and reveal timings follow [transitions.md](transitions.md).

## The inset shape

`clip-path: inset(top right bottom left)` defines a rectangular clipping region. Each value eats into the element from that side.

```css
/* Fully hidden from the right */
.hidden {
  clip-path: inset(0 100% 0 0);
}

/* Fully visible */
.visible {
  clip-path: inset(0 0 0 0);
}

/* Reveal from left to right */
.overlay {
  clip-path: inset(0 100% 0 0);
  transition: clip-path 200ms var(--ease-out);
}
.button:active .overlay {
  clip-path: inset(0 0 0 0);
  transition: clip-path 2s linear;
}
```

## Tabs with perfect color transitions

Duplicate the tab list. Style the copy as active, with a different background and text color. Clip the copy so only the active tab shows, and animate the clip on a tab change. The color change then follows the indicator exactly, which timing separate color transitions never achieves. Give the copy `aria-hidden` and `inert` so it adds nothing to the tab order or the accessibility tree.

## Hold to delete

Put a colored overlay on the button at `clip-path: inset(0 100% 0 0)`. On `:active`, transition it to `inset(0 0 0 0)` over `2s` with `linear`. On release, snap it back over `200ms` with `ease-out`. Add the press scale to the button for feedback. Pressing is slow where the user is deciding, and release is fast where the system responds.

```css
/* Release: fast */
.overlay {
  transition: clip-path 200ms var(--ease-out);
}

/* Press: slow and deliberate */
.button:active .overlay {
  transition: clip-path 2s linear;
}
```

A hold needs a keyboard and single-pointer path as well, which belongs to `accessibility-review`.

## Image reveal on scroll

Start at `clip-path: inset(0 0 100% 0)`, hidden from the bottom, and animate to `inset(0 0 0 0)` when the element enters the viewport. Use an `IntersectionObserver`, or Motion's `useInView` with `{ once: true, margin: "-100px" }`. Under reduced motion, show the image with an opacity fade. Apply the starting inset only under the class the script sets on `<html>`, and leave an image already on the first screen unclipped, so a failed script never leaves it hidden ([enter-exit.md](enter-exit.md#reveal-on-scroll)).

## Comparison slider

Overlay two images and clip the top one with `clip-path: inset(0 50% 0 0)`. Set the right inset from the drag position. It needs no extra DOM and no layout work.

Use it only for a true pair: the same subject in the same framing, before and after. A wipe between two different scenes reads as broken, not as a change.
