<!-- the shortcut, word-joiner and `translate="no"` lines are technique adapted from `vercel-labs/web-interface-guidelines` (main, sha 434b7f91364665f2f733b310ec54809bf8f37937) → `README.md`, MIT © 2025 Vercel Labs. The `ch`-on-the-sized-element line and *Hang marks at display sizes* are adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/type-elements.md`, `references/craft.md`, MIT © 2026 Leonxlnx. -->
# Wrapping and punctuation

Line length, typographic characters and mixed-direction text.

## Measure (line length)

Any unit works. One `ch` is the width of the `0` in the current font, which is wider than the average character, so 60–75 characters is about `45ch`–`60ch`. At a `16px` body size the range lands roughly between `420px` and `570px` depending on the font. Tailwind's `max-w-md` (`448px`) and `max-w-lg` (`512px`) fit. `max-w-xl` (`576px`) runs a few characters over, and `max-w-prose` (`65ch`) holds 80 or more. Recheck the cap if the body font size changes.

Put a `ch` cap on the element that carries the text's `font-size`, not on a wrapper. `ch` resolves against the element's own font, so a `60ch` wrapper around larger or smaller text measures the wrong line.

## Smart punctuation

| Instead of | Use |
| --- | --- |
| Straight quotes `"..."` | Curly quotes that curve around the text (keep straight quotes in code) |
| Three periods `...` | The single ellipsis character `…`. A button, link or menu label takes it only for work in progress or text cut to fit, else no dots (`ux-copy` → *Verb-first buttons*) |
| Regular space in `10 km` | `&nbsp;` so the value never breaks apart |
| Regular spaces in `⌘ + K` or a two-word product name | `&nbsp;` between the parts |
| Two parts with no space that must not split | The word joiner `&#x2060;` |
| Uncontrolled word breaks | `&shy;` to mark where a word may break, or `hyphens: auto` with the correct `lang` |

UI text takes no em dash, and a range in a UI string takes a hyphen: `2010-2020`. Reword an aside rather than setting it off with a dash.

## Hang marks at display sizes

At display sizes, a quote mark or the side-bearing of a T, W or V visibly indents the line. Pull an opening quote mark outside the text edge so the letters line up with the lines below, and let a T or W overhang the edge by a few pixels (about `4px`-`10px`, judged by eye) so its stem sits on the shared margin. `hanging-punctuation: first` does the quote mark in Safari only; elsewhere use a negative `text-indent` on the quoted block. At body sizes leave both alone: the indent is too small to see.

## Internationalization

- **Long paragraphs align by their own language.** A one- or two-line snippet follows the surrounding UI's direction. A paragraph of three or more lines aligns to its own script instead, so an English paragraph stays start-aligned LTR even inside an RTL interface. `text-align: start` with the correct `lang` and `dir` on the paragraph element handles this.
- **Digits keep their order.** A phone number or "541" reads identically in RTL, because the Unicode bidi algorithm keeps digit runs left to right. `<bdi>` repairs a value whose order adjacent RTL text disturbs.
- **Names and code stay untranslated.** Wrap a brand or product name, a command and a code token in `translate="no"`, so browser auto-translate doesn't rename the product or break a command the reader copies.
- Logical sides for the rest of an RTL layout are `modern-css` → `reference/defensive.md`.
