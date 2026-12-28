<!-- *Display sizes* and *Headline fit* are technique adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/craft.md`, `references/gate.md`, `references/system.md`, `references/layout-v4.md`, MIT © 2026 Leonxlnx. *Paragraph breaks* and the button-trim paragraph in *Text trimming with text-box* are adapted from `pbakaus/impeccable` (main, sha ba1ff6f68a9f5ac8b0ef3275214765a0ec41a83f), Apache-2.0. -->
# Spacing and sizing

A starting type scale, the heading mapping, line-height for wrapping text and text trimming. The scale's steps are `design-system`'s typography rule; use this one only where the project has none.

## Type scale

Pick an existing scale or define one. Tailwind's `text-xs` through `text-9xl`, each pairing a size with a line height, is a solid ready-made choice.

A starting point for a product interface, named by role:

```css
:root {
  --text-caption: 0.8125rem;
  --text-body: 1rem;
  --text-heading: 1.125rem;
  --text-title: 1.5rem;
  --text-display: 2.25rem;
}
```

| Role | Size | Line-height | Weight |
| --- | --- | --- | --- |
| Display | `2.25rem` (36px) | `1.1` | `600` |
| Title | `1.5rem` (24px) | `1.2` | `600` |
| Heading | `1.125rem` (18px) | `1.3` | `600` |
| Body | `1rem` (16px) | `1.5` | `400` |
| Caption | `0.8125rem` (13px) | `1.4` | `400` |

Emphasis within a role spends a colour step or a size step first, as `composition` → `reference/hierarchy.md` orders it. One weight step up (`400` → `500`) can join either and never stands in for them, except on a few words inside one sentence, which rank nothing and can take weight alone. `Heading` is only 2px over `Body`, so over body text it needs an ink step as well, made by quieting the body.

## Heading hierarchy

```css
h1 { font-size: var(--text-display); }
h2 { font-size: var(--text-title); }
h3 { font-size: var(--text-heading); }
```

In Tailwind, centralize the per-level classes in a component or `@layer base` rather than repeating them inline. The tag is for the outline and the size is for the rank: an app screen's `h1` that acts as a label does not take the display step (`composition` → `reference/hierarchy.md`).

## Line-height for wrapping text

```css
/* Bad: card description at heading leading */
.card-description { line-height: 1.1; }

/* Good: it wraps to 3 lines, so it reads as body text */
.card-description { line-height: 1.4; }
```

## Display sizes

Past about `80px`, a short display line can close its leading to `0.88`-`0.96` and its tracking to `-0.03em`-`-0.045em`. At that size the default line box leaves a gap between lines wider than the gaps inside them, so the lines stop reading as one statement. Keep it to lines with few descenders; check that no descender touches the cap below. These are starting values: the project's scale wins.

## Headline fit

- The page's `h1` sets in two lines at most at every width, the narrowest phone (375px) included: a five-line headline pushes the message and the action off the first screen. Shrink the size on a phone before cutting words.
- A section `h2` sets in two lines on a desktop and three on a phone at most.
- A hero headline's fluid size (rem plus vw, `modern-css` → `reference/defensive.md`) tops out near `7vw` on a phone, so it shrinks instead of wrapping.
- A display size (about `80px` and up) is only for four words or fewer, or a name. A longer headline steps down to a heading size.
- The lead under a headline sits a step above body size, never at it, so it reads as part of the headline block.
- A brand name drawn beside the headline is smaller than it: the headline is the message.

Count the lines on the rendered page, not in the editor.

## Paragraph breaks

Mark a paragraph break with space between paragraphs or with a first-line indent, never both: each marks the break on its own.

## Text trimming with text-box

`text-box` takes which edges to trim (`trim-both`, `trim-start`, `trim-end`) and where. Name both edges, start then end. `cap`, `ex` and `alphabetic` need a second edge value, so `trim-start cap` is dropped and `trim-start cap text` is not.

| Keyword | Trims at |
| --- | --- |
| `cap` | The cap height (top) |
| `alphabetic` | The baseline (bottom) |
| `text` | The font's own text edge, keeping room for descenders |

```css
/* trim top and bottom */
.badge {
  text-box: trim-both cap alphabetic;
}

/* trim only the top */
.heading {
  text-box: trim-start cap text;
}

/* trim only the bottom */
.label {
  text-box: trim-end text alphabetic;
}
```

Supported in Chromium 133+ and Safari 18.2+, not yet Firefox. Unsupported browsers keep the default leading.

On a button, trim the label element (a `display: block` span), not the inline-flex button. Before the font loads, the trim follows the fallback's own cap height. Keep the fallback's generated metric overrides (`modern-css` → `reference/layout-shift.md`, *Fonts*), not a cap-height `size-adjust`: that changes line widths and moves the swap's shift into the line breaks. Then look at the result: a trimmed mixed-case label can still sit visually low.
