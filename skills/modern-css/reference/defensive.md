<!-- the *rubber-band*, *touch-action* and *native select* entries are technique adapted from `vercel-labs/web-interface-guidelines` (main, sha 434b7f91364665f2f733b310ec54809bf8f37937) → `README.md`, MIT © 2025 Vercel Labs. Re-sync: compare the README at a newer sha and adapt only new rules. The *overlay escapes a clipping ancestor* entry, the product-screen line on fluid type and the two RTL exceptions are adapted from `pbakaus/impeccable` (main, sha ba1ff6f68a9f5ac8b0ef3275214765a0ec41a83f) → `plugin/skills/impeccable/reference/`, Apache-2.0. The *fixed-size child in a flex row* and *sideways scroll* entries are adapted from `jakubkrehel/skills` (main, sha 2c72762dbc0c87b787ee4ec3e8c9de2579e57c5a) → `skills/better-layout/` and `skills/viewport-audit/`, MIT © 2026 Jakub Krehel. -->
# Defensive CSS

CSS that renders right on the content it was written against and breaks on what production sends: a long name, a phone, 200% zoom, an RTL locale. Each entry names the default that breaks, then the fix. Every fix runs in all four engines with no fallback; the newer replacements, each with its fallback, are in `SKILL.md` → *What this replaces*.

## Flex and grid

**A flex or grid child shrinks below its content only when told to.**
Default it corrects: a child holding a long word, a `<pre>` or a table that won't shrink, pushing the row past the viewport. Fix: `min-width: 0` on the child — `min-width: auto` is the default that causes it. The same on the block axis: a column's middle wrapper that must scroll takes `min-block-size: 0`.

**A fixed-size child in a flex row says it never shrinks.**
Default it corrects: an icon, avatar, checkbox or icon button left at `flex-shrink: 1`, so a tight row squashes a circle into a capsule and a glyph into a sliver. Fix: `flex-shrink: 0` on the flex item itself (the wrapper, where there is one), and `min-width: 0` on the text beside it, which is the child that gives way. Detect: a `border-radius: 50%`, `rounded-full` or `<svg>` flex child with no `flex-shrink: 0` / `shrink-0`.

**An auto-fit track's minimum is capped at the container.**
Default it corrects: `repeat(auto-fit, minmax(16rem, 1fr))`, which overflows any container narrower than 16rem. Fix: `minmax(min(100%, 16rem), 1fr)`.

**Centering that can overflow is `safe`.**
Default it corrects: `justify-content: center` on content that can outgrow its box, which pushes the overflow off the start edge where no scroll reaches it. Fix: `safe center`, which falls back to start when the content doesn't fit.

**A full-bleed section breaks out by grid line, never `100vw`.**
Default it corrects: `width: 100vw` with negative margins. `100vw` includes a classic scrollbar's width, so the page scrolls sideways on every desktop that shows one. Fix: a page grid with named lines (`full-width`, `content`); a child takes `grid-column: full-width`, and one that lays out its own children inherits the tracks with `grid-template-columns: inherit`.

**Stacked layers share one grid cell.**
Default it corrects: text over an image by `position: absolute`, which drops the text out of sizing, so a long caption spills past the image. Fix: `display: grid` on the parent, `grid-area: 1 / 1` on every layer, `place-self` to place each. Absolute stays for a layer that must not size the box.

**A query container is a box whose width comes from outside.**
Default it corrects: `container-type: inline-size` on a shrink-to-fit element (a content-sized flex item, `inline-block`, an absolute box). Size containment drops its intrinsic width and it collapses to zero. Fix: put the container on the slot — a block, a grid track, a `flex: 1` item — and the component inside it queries.

## Overflow and scroll

**Cutting off overflow is `overflow: clip`.**
Default it corrects: `overflow: hidden`, which makes a scroll container — a `position: sticky` descendant stops sticking, and focus moving into hidden content scrolls it into view. Fix: `clip`. `hidden` stays where a script scrolls the box.

**Sideways scroll is fixed at the element that forces it.**
Default it corrects: `overflow-x: hidden` on the root or a page wrapper, which cuts off content that used to be reachable by scrolling, and the same cover-up by `display: none` on what doesn't fit, smaller text, or `zoom` / `transform: scale()`. Fix: find the deepest element that forces the width (remove children until `document.documentElement.scrollWidth === clientWidth`) and repair its constraint. On a root that already hides overflow, compare that root's own `scrollWidth` with its `clientWidth` to find what it hides.

**An overlay escapes a clipping ancestor.**
Default it corrects: a dropdown, tooltip or menu rendered inside an `overflow: hidden`, `auto` or `clip` box, cut off at its edge. Fix: render it in the top layer (`popover`, `<dialog>`), or through a portal with `position: fixed`.

**A popup caps at the space it has, and scrolls.**
Default it corrects: a menu, select list or nav panel with no height cap, or only a fixed one, so on a short or zoomed screen its options run past the edge where no scroll reaches them. Fix: `overflow-y: auto`, `box-sizing: border-box` and a `max-height` equal to the space on the popup's side of its trigger. A maximum the design sets goes inside it: `max-height: min(20rem, <space>)`. Whatever places the popup knows the space:
- **Base UI, Ark UI:** `var(--available-height)`, which the library sets on the positioner.
- **Radix:** `var(--radix-<component>-content-available-height)`, such as `--radix-dropdown-menu-content-available-height`. On Select it exists only with `position="popper"`. Navigation Menu has none, and an unknown variable drops the cap with no error: cap its panel with the bar form below.
- **Floating UI:** `availableHeight` from its `size` middleware.
- **CSS anchor positioning, where the project already uses it:** `calc(100% - <the popup's own block margins>)`. `position-area` resolves the `100%` against the area beside the anchor, and the margins would push a full-height popup out of it. A capped popup never overflows, so `position-try-fallbacks: flip-block` never fires and the list stays squeezed on the short side; on a list long enough to scroll, add `position-try-order: most-block-size` to open it on the roomier side. The order also moves a short menu that already fits, so leave it off short menus.
- **A panel hung from a fixed or sticky bar:** `calc(100dvh - <the bar's bottom edge>)`.

Any other plain `position: absolute` popup knows none of this, so place it one of these ways first. Cap the part that scrolls, and subtract the height of any search field or footer that stays put from that cap.

**An inner scroller contains its own overscroll.**
Default it corrects: a dialog body, drawer or carousel whose scroll, once it hits the end, scrolls the page behind it. Fix: `overscroll-behavior: contain` on the inner scroller.

**Removing the page's rubber-band is scoped to a fine pointer.**
Default it corrects: `html { overscroll-behavior: none }` for every device, which also kills pull-to-refresh and swipe-back on touch. Fix: wrap it in `@media (pointer: fine)`, and test a touch laptop before shipping it. On a desktop it still disables trackpad swipe navigation; use `overscroll-behavior-y` where only the vertical bounce should go.

**A scroller pads by whatever is pinned in it.**
Default it corrects: anchor links and keyboard focus landing under a sticky header, or, where only the header is padded for, under a card, toolbar or table column that sticks inside the content. Focus hidden entirely fails WCAG 2.4.11 (Focus Not Obscured). Fix: `scroll-padding` on the scroller the element sticks in, on the edge it sticks to, adding up everything pinned there and the gaps between: `html { scroll-padding-block-start: calc(<header height> + <gap> + <card height>) }`. Each height comes from the token that sets it, or from a `ResizeObserver` where the content does. Set it at the breakpoints where the element sticks.
Where padding the whole scroller would drop other anchor targets too low, pad for the header only and give the focusable elements that pass under the card `scroll-margin-block-start: calc(<gap> + <card height>)`. The two add up, so count each height once. Where the pinned elements leave too little of a short screen to work in, unpin the card there.

## Viewport

**Full height is `svh` or `dvh`.**
Default it corrects: `100vh` on a phone, which is the height with the browser toolbar retracted, so the bottom of the screen sits under the toolbar. Fix: `min-height: 100svh` for a layout floor, `dvh` only for an element that should track the toolbar.

**An edge-to-edge page pads by the safe area.**
Default it corrects: a fixed bottom bar under the home indicator, or a header under the notch, once the viewport meta carries `viewport-fit=cover`. Fix: `padding-block-end: max(var(--space), env(safe-area-inset-bottom, 0px))`, and the same at the top.

**A control pressed in quick succession sets `touch-action: manipulation`.**
Default it corrects: a stepper, +/− pair or keypad where iOS reads two fast taps as a double-tap zoom. Fix: `touch-action: manipulation` on the control. Pinch-zoom still works, which is why it is this value and not `none`.

## Text

**User-supplied text breaks anywhere.**
Default it corrects: a URL, email or long name blowing a card's width. `overflow-wrap: break-word` wraps it in a block, but doesn't reduce a flex or grid item's min-content width, so the item still overflows. Fix: `overflow-wrap: anywhere` on that text — or `break-word` plus `min-width: 0` on the item.

**A form field's text is at least 16px.**
Default it corrects: a 14px input that iOS Safari zooms into on focus, leaving the page zoomed. Fix: `font-size: max(16px, 1rem)` on `input`, `select`, `textarea`.

**Fluid type is `rem` plus `vw`, and its max is at most 2.5× its min.**
Default it corrects: `font-size: 4vw`, or a clamp whose middle term is `vw` alone — viewport units ignore browser zoom, failing WCAG 1.4.4 (Resize Text). Fix: `clamp(min, Xrem + Yvw, max)` with bounds in rem. The slope is (max − min) / (wide − narrow): `Yvw` is slope × 100, `Xrem` is min − slope × narrow. Past 2.5× apart, zoom can't reach 200%. Fluid type is for marketing and display text; a dense product screen keeps fixed rem steps and responds by reflowing, so its type doesn't shift with the window.

**A shipped RTL locale means logical sides.**
Default it corrects: `padding-left`, `margin-right`, `left: 0`, `text-align: left`, all of which stay on the wrong side when `dir="rtl"`. Fix: `padding-inline-start`, `margin-inline-end`, `inset-inline-start`, `text-align: start`. Applies when the product ships an RTL locale; otherwise follow the repo. Two exceptions: `left: 50%; transform: translateX(-50%)` centring is direction-agnostic and breaks if converted, and direction comes from `dir`, never from `lang` alone.

## Colour and theme

**A grey's hue is `none`.**
Default it corrects: `oklch(70% 0 0)` mixed toward a coloured token with `color-mix(in oklch, …)`. The hue interpolates from 0, so the midpoints tint pink. Fix: `oklch(70% 0 none)` — a missing hue takes the other colour's.

**Mix a Tailwind v4 `lab()` token `in oklab`.**
Default it corrects: `color-mix(in oklch, <lab colour> N%, transparent)` on a see-through step — Tailwind v4 / Lightning CSS ships every `oklch()` token as `lab()` (with hex fallback), and Chrome 141 resolves the mix with hue `none`, so the step reads pink-red. Fix: mix those steps **`in oklab`** (visually the same, stable hue). Name any colour-notation change in the return, so the PM's screen check covers it.

**A theme toggle sets `color-scheme`, never the tokens.**
Default it corrects: every `light-dark()` token restated under `[data-theme="dark"]`, which is a second palette to drift. Fix: `:root[data-theme="dark"] { color-scheme: dark }` (and `light`); every `light-dark()` value flips with it.

**A native `<select>` sets both its background and its text colour.**
Default it corrects: a `<select>` that sets one of the two. In Windows dark mode the option list inherits the other from the system, and the options turn unreadable. Fix: set `background-color` and `color` together on `select`.
