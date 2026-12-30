---
name: ui-polish
description: Finishing a component's surface with exact values — nested border radii, borders against shadows, optical alignment, icon stroke and state, a logo in its container, image edges, hover gating. Load when a built component's interaction is sound and its edges, icons and alignment get their final pass, or when reviewing that finish.
user-invocable: false
---

<!-- vendored from `jakubkrehel/skills` (main, sha 0a657eaee0c43cbc6ec32ccb92abe9a946c972a6) → `skills/better-ui/`, adapted.
     Jakub Krehel, MIT © 2026 (`LICENSE` in this directory, verbatim). Upstream name `better-ui`; here `ui-polish`.
     TEAM-ADAPTED, not verbatim:
     - contrast is APCA and the design's: upstream's non-text ratio on form inputs is the Lc the design records for UI (solid UI 30), never computed here.
     - borders sit on Radix steps 6 to 8 and the focus ring on step 8, as `design-system` states it; which separation a level takes (border, fill, shadow) is `design-system`'s elevation bundle, and the shadow recipes here are how a shadow ring is drawn.
     - optical padding applies to a button with a label and an icon, never to an icon-only button: that is the bare glyph with an invisible overlay (`accessibility-review` → `reference/hit-areas.md`).
     - the disabled icon takes the design's token, never an opacity that shifts with the surface behind it.
     - `overscroll-behavior` on overlays is dropped to `modern-css` → `reference/defensive.md`; upstream's sibling `better-*` routes point at this team's owners or are dropped; `agents/openai.yaml` left out.
     - `reference/reporting.md` drops upstream's `better-interface` orchestrator line.
     - *A mark that carries its own ground fills its box*, its four *Before you finish* rows and the description's logo branch are team-added, with no upstream counterpart.
     - the separation count and the all-the-way-round border rule under *Shadows for elevation, borders for structure*, with their two *Before you finish* rows, are team-added.
     - dividers are off upstream's list of borders to keep, and follow `ui-patterns`' rule on lines between groups.
     re-sync: re-download the pinned folder from https://github.com/jakubkrehel/skills, diff against this copy, re-apply the adaptations above. -->

# UI polish

This skill holds the finish of a surface and its icons, with the exact value each detail takes. It applies once the underlying interaction is sound, and a polish finding never outranks a broken interaction.

## Exact values, optional polish

The values below are exact, not ranges to approximate. An outline at `oklch(0 0 0 / 0.1)` is not one at `0.15`, and a `1.5px` stroke is not `2px`. The optical nudges and the concentric padding cutoff are the exceptions. They are starting points, judged by eye.

Keep the project's component library, tokens and density. A deliberate and consistent project convention, such as a style with no shadows, is a preference and not a finding. The same detail done two ways within the project is a finding. Where the project has a design system, its radius ladder, elevation levels and icon ladder are the values; the numbers here are what to use where it leaves one `UNSET`.

Other owners on this team: text wrapping, font rendering, tabular numbers and text spacing are `typography`'s. Hit areas, keyboard support, ARIA and the reduced-motion requirement are `accessibility-review`'s. Grouping, section spacing, breakpoints and which depth a surface takes are `composition`'s and `design-system`'s (`reference/depth.md` draws a level; the elevation rule picks it). Colour steps and every contrast judgement are the design's, recorded as APCA Lc by the designer and never computed here. Transitions, enters and exits, icon swaps and every other animation are `motion`'s and `review-animations`'.

## Outer radius equals inner radius plus padding

Where nested surfaces share a visible, even inset, the outer radius is the inner radius plus the padding plus any border width. Past `24px` of padding, or where the padding is deliberately asymmetric, treat the layers as separate surfaces and keep each one's radius token. Recipes are in [reference/surfaces.md](reference/surfaces.md).

## Align optically where geometry looks off

Where geometric centering looks off, nudge by eye. Give a button that has a label and an icon `2px` less padding on its icon side, shift a play triangle toward its point and fix asymmetric glyphs in the SVG itself. An icon-only button is the bare glyph with no padding, so it takes no nudge of this kind. Recipes are in [reference/surfaces.md](reference/surfaces.md#optical-alignment).

## Shadows for elevation, borders for structure

Where a border exists only to create depth, replace it with layered transparent `box-shadow` values. Keep borders on table cells and selected states, on Radix steps 6 to 8. Keep them on form inputs too, whose boundary stays visible at the Lc the design records for UI. A divider takes steps 6 to 8 as well, where `ui-patterns` → `reference/lists-and-rows.md` → *A rule between neighbours needs a reason spacing can't give* still calls for one. The focus ring is the accent step 8 and `accessibility-review`'s to judge.

Forced-colors mode removes every `box-shadow`. Keep `border: 1px solid transparent` under a shadow ring so that mode still draws an edge. Recipes are in [reference/surfaces.md](reference/surfaces.md#shadow-recipes).

Count what already separates a surface before drawing an edge on it. A scrim dimming the page behind it, an elevation shadow lifting it, a fill that differs from what it covers: each of those is the separation, and a visible hairline added on top of one separates nothing, so it reads as a seam laid across the surface. Drop the hairline and keep what was already doing the work. Count rather than assume: a shadow over a dark ground in dark mode separates almost nothing, so the count comes up empty there and the edge is what carries it. The transparent border under a shadow ring above is not this, since it draws nothing until forced-colors mode removes the shadow, and neither are the structural borders kept above (an input's boundary, a selected state, a table cell), which mark structure rather than separate a surface.

A visible border on a rounded container (`border-radius > 0`) runs all the way round in one uniform color and weight, or is dropped. Never put a one-sided border or an edge-colored border strip on any side (top, left, right or bottom — physical or logical, one side of a border recolored or thicker, or a colored bar hugging a rounded edge) of a rounded container: its ends break and taper inside the corner curve, reading as a broken outline or a clipped stripe, and the accent edge itself reads as template decoration rather than hierarchy. Carry a panel's state in its text instead (`ui-patterns` → `reference/text-and-icons.md` → *A status is bare text in its own ink, never a chip*). No design system, neighbouring screen or mockup overrides this on a rounded container. Three things are not this: an interior divider crossing between the straight sides of one surface without meeting an outer corner (`ui-patterns` → `reference/lists-and-rows.md` → *A rule between neighbours needs a reason spacing can't give*), an inset `box-shadow` lighting highlight that follows the curve (`composition` → `reference/depth.md`), and an edge on a square-cornered (`border-radius: 0`) element such as a flat active nav underline, a full-bleed layout top strip or a square-cornered panel a design system settles in writing (`ui-patterns` → `reference/lists-and-rows.md`, *A box is a plain panel*).

## Outline images in pure black or white

Give content images a `1px` outline inset by `1px`. Use `oklch(0 0 0 / 0.1)` in light mode and `oklch(1 0 0 / 0.1)` in dark. Never use a palette near-black, a tinted neutral or the accent color, because the tint shows as a colored fringe on the image edge. Skip transparent artwork such as logos and illustrations. User uploads sitting in a fixed frame are `composition` → `reference/media.md`'s; this is the edge that frame takes. The recipe is in [reference/surfaces.md](reference/surfaces.md#image-outlines).

## A mark that carries its own ground fills its box

This applies where the design draws a container for each mark in a slot: a row of round presses, a grid of app or provider tiles. The **box** is the slot's layout size, and the **container** is the shape drawn in it. A toolbar's icon-only button draws no container and stays the bare glyph of *Align optically* above.

Decide per mark. A mark has its own **ground** when its outermost painted shape closes a silhouette of its own, filled (a disc, a tile, a solid band) or a ring, and the glyph sits on it or is cut out of it. A ring counts when its band is a tenth of the ground's width or more, measured on the artwork as the file draws it, with its clearspace trimmed off; a filled shape always counts. Read the painted silhouette, not how the file encodes it. In an SVG, a ring may be a stroked circle or a filled ring-shaped path. In a raster, the ground is the opaque shape at the artwork's edge, whether tile corners, a disc or a ring, however much transparent padding surrounds it. A mark with a ground is complete, and a container around it is a second shape with a moat between. Give it the box's full size with no border and no inset. A mark with no ground is a bare glyph. A ring whose band is under a tenth, such as a thin circle at the glyph's own stroke weight, is part of the glyph, not a ground: it keeps the container and the inset (`composition` → `reference/media.md`, a small icon in a large slot), and the container's border beside it reads as the button's edge rather than a second ring, because the inset scales that ring down and sets a clear gap inside the border. The ground decides, not the row's uniformity, the asset's format or whose brand it is, so a row holding both treatments is one convention, not *the same detail done two ways*.

Fill the box by scaling the mark's ground to it, never by clipping the mark to the container's shape, because a brand's square tile cropped into a circle breaks most brand guidelines. A platform icon mask the artwork was drawn for is `brand-marks`', not this. Where the asset ships its own clearspace, its ground meets the box edge, not the file's bounding box. Trim an SVG's `viewBox` to the ground. Size a raster up by the file-to-ground ratio, centred with `overflow: visible`. Scale a raster only from a source at least the box's device-pixel size, and otherwise ask for a vector. A photograph is not a mark: a user upload in a fixed frame stays `composition` → `reference/media.md`'s, cover-cropped and ringed.

A container usually carries the hover, press and focus states. A mark standing without one gets them on the button around it, in the same family as the neighbours that kept their containers. Draw the hover and press as the neighbours' shadow or ring outside the ground, never as a fade or recolour of the artwork. Draw the focus ring as an `outline` rounded to the ground's shape. Where the ground's colour matches the surface behind it (a black disc in dark mode), the button takes the image outline from *Outline images* above, rounded to the ground, so the mark keeps an edge.

## Hover effects only on hover-capable pointers

Put hover-only styling behind `@media (hover: hover)`. On touch, `:hover` latches after a tap and reads as a stuck selected state. Tailwind 4's `hover:` variant already compiles under that query, and Tailwind 3's does not. Where a control draws its own pressed state, set `-webkit-tap-highlight-color: transparent` so the default gray flash does not double it.

## Match icon stroke to text weight

An icon's rendered stroke tracks the weight of the text beside it, from `1.5px` at 400 to `2.5px` at 700, unless the design's icon ladder fixes the stroke the set is drawn at. Use one icon library per surface, and draw an icon from that set, never type it as a character (`ui-patterns` → `reference/text-and-icons.md`). The table, sizing and grid rules are in [reference/icons.md](reference/icons.md).

## One SVG, recolored per state

Icons use `currentColor` and take hover, selected and disabled states from the design's color tokens, never from separate assets or an opacity. Outline is the default variant, and fill marks the active state. Under `dir="rtl"`, mirror only icons whose meaning follows reading direction. See [reference/icons.md](reference/icons.md#icons-in-rtl).

## Before you finish

| Detection | Fix |
| --- | --- |
| Padded parent and child with the same `rounded-*` or `border-radius` | Add the padding to the outer radius |
| `box-shadow: 0 0 0 1px` ring with no `border` beside it | `border: 1px solid transparent` |
| A panel over a scrim, or one whose elevation shadow shows against its ground (not a dark ground in dark mode), that also draws a visible hairline along its edge | Drop the hairline; the scrim or the shadow is the separation |
| A border on fewer than four sides or an edge-colored border strip on or inside a container with `border-radius > 0` (`border-top`/`border-left`/`border-right`/`border-bottom`, `border-block`/`border-inline` or `-*`, `border-t`/`border-l`/`border-r`/`border-b`/`border-s`/`border-e`/`border-x`/`border-y` with or without `-*`, one side recolored or thicker, or a colored bar hugging a rounded edge; interior dividers off outer corners excepted) | Run one uniform border all the way round, or drop it; carry state in text |
| `outline-slate-*`, `outline-zinc-*` or a hex outline color on `img` | `outline-black/10` and `dark:outline-white/10` |
| `fill="#..."` or `stroke="#..."` inside an icon SVG | `currentColor` |
| Plain-CSS `:hover` or Tailwind 3 `hover:` outside `@media (hover: hover)` | Wrap it in the query |
| Icon-only button given `padding-inline` or a fill to look balanced | Bare glyph, no optical padding |
| In a row of drawn containers, a mark whose outermost shape, in an SVG or a raster, is a filled disc, tile or solid band, or a ring whose band is a tenth of the ground's width or more, clearspace trimmed, still sits in a bordered, inset container | Drop the border and the inset, and scale its ground to the box |
| Every mark in a row of drawn containers at one inset, grounds and bare glyphs alike | Decide per mark; keep the container only where the glyph is bare |
| A mark with a ground given `object-fit: cover`, `overflow: hidden` or a `border-radius` clip to fill the container | Trim the `viewBox` to the ground, or size it by the file-to-ground ratio |
| A container-less mark whose hover fades or recolours the artwork | Hover and press on the button, outside the ground |

## Reporting

**Verification.** Without a browser, read every state the component defines from the code, such as hover, pressed, selected, loading and empty. With one, walk each state in both themes. Report every check you could not run as `Not verified`.

A standalone review takes its severity ladder and format from [reference/reporting.md](reference/reporting.md).

## References

- [reference/surfaces.md](reference/surfaces.md): concentric radius, optical alignment, shadow rings, image outlines
- [reference/icons.md](reference/icons.md): stroke against text weight, one SVG per state, outline and fill, RTL mirroring
- [reference/reporting.md](reference/reporting.md): the severity ladder and format of a standalone review
