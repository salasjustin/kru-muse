<!-- Team-added. The rules are technique adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/motion.md`, `references/scene.md`, `references/architecture.md`, `references/kit.md`, MIT © 2026 Leonxlnx. Its timings, distances and per-page stage count are not taken: the value set is this skill's, and a page keeps one authored moment. -->
# Scroll-held stages

A stage that holds a section in place while the page scrolls, stepping through a few states as the reader moves on (a pinned or "sticky" stage). It is the page's one authored moment when it is there, so most pages have none. The scroll-driven mechanism (`position: sticky` with `animation-timeline: view()` or `scroll()`) is `modern-css`'s; this file is when and how far to use it.

## The reader keeps the scroll

- **Never take over the wheel, touch or scroll keys.** The page scrolls at the reader's speed, and the stage reads its position from that scroll. Capturing input to step a stage (scroll-jacking) breaks keyboard scrolling, find-in-page and the reader's sense of where they are.
- **Each step costs about one screen of scroll at most.** A step that needs more feels like the page has stuck.
- **A held stage lets go within about three screens.** Past that, the reader stops trusting the scroll bar.
- **Show where the stage is.** A visible step count or progress line tells the reader how much is left.

## What moves

- **Each element makes one move.** A part that fades, slides and scales across one stage is three moves fighting for one glance.
- **Words on every screen.** Each scrolled screen of the stage carries a readable line; a screen that is a picture alone, or a heading caught mid-fade, reads as a dead frame.
- **Panels hand over, never stack.** The leaving state is gone before the next one settles, so two windows or a window and a photo never sit on top of each other at rest.

## Plain first, the stage on top

Write the plain layout first: the steps as ordinary stacked sections, every line set and every picture shown. Layer the stage on only under a class the script sets on `<html>`, and only at `768px` wide and up with a fine pointer and no reduced motion:

```css
@supports (animation-timeline: view()) {
  @media (min-width: 768px) and (pointer: fine) and (prefers-reduced-motion: no-preference) {
    html.motion-ready .stage { /* sticky frame and scroll-driven steps */ }
  }
}
```

On a phone, a touch screen, under reduced motion, in a browser without scroll-driven animation or without the script, the reader gets the stacked sections, which is also what print and crawlers see. The same guard as [enter-exit.md](enter-exit.md#reveal-on-scroll) applies to every state the stage hides.
