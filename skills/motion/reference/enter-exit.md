<!-- the stagger gaps defer to `choreography.md` (`emilkowalski/skills` sha 82d613b). The wrapper for a positioning transform (*Origin from the trigger*) and the closed panel leaving the focus order (*Exit animations*) are adapted from `jakubkrehel/make-interfaces-feel-better` (main, sha 2a1d3affe5ba207b68e084feef52b3254e9f7485) → `animations.md`, MIT © 2026 Jakub Krehel. Content visible at rest (*Enter animations*) is adapted from `pbakaus/impeccable` (main, sha ba1ff6f68a9f5ac8b0ef3275214765a0ec41a83f), Apache-2.0. *Reveal on scroll* is adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/motion.md`, MIT © 2026 Leonxlnx; its timings are not taken. -->
<!-- *Streaming text* and *Exits a primitive unmounts* adapt techniques from `Jakubantalik/transitions.dev` (main, sha c9e195088f3d7018d29f859e0e6d1d7d8634355a), in our own words; no recipe is copied (its license bars redistributing the collection). The Radix behavior is checked against radix-ui.com's animation guide and component pages. -->
# Enter and exit animations

Recipes for staged entrances and the exits that follow them. For interactive state feedback see [transitions.md](transitions.md), and for icon swaps see [icon-transitions.md](icon-transitions.md).

## Enter animations

Content is visible at rest; an entrance only enhances it. Never ship `opacity: 0` waiting for a script or an observer to reveal it: if that fails, the content never shows.

1. **Split** into semantic groups such as title, description and actions.
2. **Stagger** the groups `30ms`–`80ms` apart, the gap varied by each group's importance rather than one fixed step ([choreography.md](choreography.md)).
3. **Split a short display headline** into words, staggered `50ms` apart, where it should read word by word.
4. **Combine** `opacity`, `blur` and `translateY` for each group's enter.

### Motion

```tsx
const item = {
  hidden: { opacity: 0, y: 12, filter: "blur(4px)" },
  visible: {
    opacity: 1,
    y: 0,
    filter: "blur(0px)",
    transition: { duration: 0.25, ease: [0.23, 1, 0.32, 1] },
  },
};

function PageHeader() {
  return (
    <motion.div
      initial="hidden"
      animate="visible"
      variants={{ visible: { transition: { staggerChildren: 0.06 } } }}
    >
      <motion.h1 variants={item}>Welcome</motion.h1>
      <motion.p variants={item}>A description of the page.</motion.p>
      <motion.div variants={item}>
        <Button>Get started</Button>
      </motion.div>
    </motion.div>
  );
}
```

Recent Motion versions deprecate `staggerChildren` in favor of `delayChildren: stagger(0.06)`. Use the one the installed version documents; `stagger` also takes `from` and `ease`, which vary the gaps.

### CSS

The hidden state lives in the `from` keyframe, so an item whose animation never runs stays visible. Reduced motion keeps only the opacity keyframe.

```css
.stagger-item {
  animation: fade-in 250ms var(--ease-out) both;
}

@media (prefers-reduced-motion: no-preference) {
  .stagger-item {
    animation-name: fade-in-up;
  }
}

.stagger-item:nth-child(2) { animation-delay: 60ms; }
.stagger-item:nth-child(3) { animation-delay: 100ms; }

@keyframes fade-in {
  from { opacity: 0; }
}

@keyframes fade-in-up {
  from {
    opacity: 0;
    transform: translateY(12px);
    filter: blur(4px);
  }
}
```

### Entering from display: none

A popover, dialog or element toggled from `display: none` has no previous style to transition from. `@starting-style` supplies one, and `transition-behavior: allow-discrete` keeps it rendered through the exit. The open state's duration applies on enter and the closed state's on exit.

```css
[popover] {
  opacity: 0;
  transition-property: opacity, display, overlay;
  transition-duration: 150ms;
  transition-timing-function: var(--ease-out);
  transition-behavior: allow-discrete;
}

[popover]:popover-open {
  opacity: 1;
  transition-duration: 200ms;
}

@starting-style {
  [popover]:popover-open {
    opacity: 0;
  }
}

@media (prefers-reduced-motion: no-preference) {
  [popover] {
    translate: 0 -12px;
    transition-property: opacity, translate, display, overlay;
  }

  [popover]:popover-open {
    translate: 0 0;
  }

  @starting-style {
    [popover]:popover-open {
      translate: 0 12px;
    }
  }
}
```

The closed state is the exit target, so it carries the `-12px` exit offset. A popover that opens upward flips both signs.

`@starting-style` and discrete `display` transitions are Baseline 2024. `overlay` is Chromium only, and browsers without support show and hide instantly.

## Streaming text

Animate only the chunk that just arrived. Text already on screen never animates again. Key each chunk by its offset in the message so the next token's render doesn't remount and replay the earlier ones, and never re-split the whole message per token. An opacity fade on the new chunk is enough. Movement or blur per word makes the line the reader is on shimmer. When the reply completes, render it as plain text.

## Reveal on scroll

A reveal on scroll is an entrance that waits for the reader, so it carries the same promise: the page is whole if the reveal never runs, with no script, a script error, print, a crawler or a screenshot tool.

- **The hidden state needs the script.** Put it only under a class the script sets on `<html>` once it runs (`html.motion-ready .reveal`). Without the class, every block sits in its finished place.
- **What is already on screen stays put.** A block inside the viewport when the script starts keeps the state it was painted in. Hiding it to fade it back in is a flash on the first screen.
- **A scroll-linked fade never starts invisible.** With `animation-timeline: view()` the reader can stop scrolling halfway through the range, so the first keyframe stays readable.
- **Final figures are in the HTML.** A number that counts or a bar that fills on reveal has its end value in the markup, so the page without the script states the true figure.

Under reduced motion, drop the travel and the clip; the block fades in on opacity alone. Whether a block should reveal at all is the [frequency question](../SKILL.md#how-often-it-is-seen-decides-whether-it-moves): a reveal on every section is not an authored moment. A section held while the page scrolls is [scroll.md](scroll.md).

## Origin from the trigger

The popup scales from the side its trigger sits on. Positioning libraries publish that side as a variable, so the origin follows when the popup flips:

```css
/* Base UI */
.popup {
  transform-origin: var(--transform-origin);
}

/* Radix */
.popover-content {
  transform-origin: var(--radix-popover-content-transform-origin);
}
```

Radix names the variable after the component, as in `--radix-dropdown-menu-content-transform-origin` and `--radix-tooltip-content-transform-origin`. Without a library, set it by hand, such as `transform-origin: top left` for a menu that opens below the left edge of its button.

A positioning library that places the popup with `transform: translate(…)`, as Floating UI's `floatingStyles` does by default, loses that placement when the enter animation writes `transform: scale(…)` on the same element. Keep the positioning transform on a wrapper, and put the scale and its `transform-origin` on the element inside.

## Menus opened all day

A context menu or a command menu opens and closes at once, with no transition in either direction. With Base UI, leave the starting and ending states unstyled, or zero them where a shared popup rule sets a transition:

```css
.menu-popup[data-starting-style],
.menu-popup[data-ending-style] {
  transition-duration: 0ms;
}
```

A menu opened occasionally takes the standard enter above.

## Exit animations

A panel that stays mounted at `opacity: 0` after closing still takes Tab and clicks. On close, set `inert` on it (cleared on reopen) or let the primitive manage focus, moving focus out first if it was inside. A panel that unmounts runs its exit through the library's presence API. Never hold a dismissal open, focus-trapped or blocking, to let a fade finish.

### Exits a primitive unmounts

Radix keeps closed content mounted only while a CSS animation runs on it, so a transition-only exit gets no time and snaps. Give a Radix exit `@keyframes` on `[data-state="closed"]`; shadcn's `animate-out` classes are already keyframes. This is the one place an exit takes keyframes over a transition. Two parts need more than that:

- **Checkbox indicator.** Radix's `Checkbox.Indicator` renders only while checked or indeterminate, and its closed state is `unchecked`, not `closed`, so an uncheck transition never runs. A check toggles back and forth, so pass `forceMount` and transition it from `data-state` rather than giving it a keyframe exit.
- **Collapsible and Accordion content.** Animate `height` with keyframes between `0` and `var(--radix-collapsible-content-height)` (`--radix-accordion-content-height` for Accordion), with `overflow: hidden`.

With a JS animation library, `forceMount` hands mounting to that library's presence API.

### Subtle exit

```tsx
<motion.div
  exit={{
    opacity: 0,
    y: -12,
    filter: "blur(4px)",
    transition: { duration: 0.15, ease: [0.23, 1, 0.32, 1] },
  }}
>
  {content}
</motion.div>
```

### Full exit

Slide fully out only where the destination carries meaning, such as a card returning to a list or a drawer closing:

```tsx
<motion.div
  exit={{
    opacity: 0,
    x: "-100%",
    transition: { duration: 0.2, ease: [0.32, 0.72, 0, 1] },
  }}
>
  {content}
</motion.div>
```

### Good and bad

```css
/* Good: subtle exit */
.item-exit {
  opacity: 0;
  transform: translateY(-12px);
  transition: opacity 150ms var(--ease-out), transform 150ms var(--ease-out);
}

/* Bad: dramatic exit that steals focus */
.item-exit {
  opacity: 0;
  transform: translateY(-100%) scale(0.5);
  transition: all 400ms var(--ease-out);
}

/* Sometimes correct: remove at once when motion adds no information */
.item-exit {
  display: none;
}
```
