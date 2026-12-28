<!-- vendored from `jakubkrehel/skills` (main, sha 0a657eaee0c43cbc6ec32ccb92abe9a946c972a6) → `skills/better-colors/`, adapted.
     Jakub Krehel, MIT © 2026 (`color/LICENSE`, verbatim). `SKILL.md` is this file; the other upstream files sit beside it in `color/`.
     Replaces the repo-authored colour entry, which contradicted the Radix generator `design-system` mandates
     (chroma rose toward the ramp ends and hue shifted 20-30 degrees as a lightness lever; upstream holds hue constant and peaks chroma mid-ramp).
     TEAM-ADAPTED, not verbatim:
     - contrast is APCA, never a WCAG ratio, judged by the designer and recorded per pair in `design-system`, never computed by a builder:
       upstream's WCAG table, its "report WCAG and add APCA" default and every ratio are removed; the APCA table stays.
     - Radix roles as `design-system` states them: borders on steps 6 to 8, focus ring on step 8 (upstream: ring on 7, hovered border on 8).
     - `token-naming.md` is not here: it is folded into `skills/design-system/audit.md` as checks.
     - the good example under *One colored action per view* in `color/color-usage.md` puts Cancel first, as `type="button"`, and Save last
       (`ui-patterns` → `reference/forms-and-mutations.md` → *A panel holds one primary press, its secondary beside it*).
     - upstream's `better-accessibility` and `better-ui` routes point at `accessibility-review`, `design-system` and `depth.md`; `reporting.md` is kept for a standalone review.
     - the second paragraph of *A system is ramps, not colors*, on what a page spends its color on, is not upstream: repo-authored, kept on a re-sync.
     - *Section grounds change on purpose* is not upstream: technique adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → `references/scene.md`, `grounds.md`, `sections.md`, MIT © 2026 Leonxlnx;
       its L* and screen-length thresholds are kit values and are left out, so a re-sync keeps the entry as written.
     re-sync: re-download the pinned folder from https://github.com/jakubkrehel/skills, diff against this copy, re-apply the adaptations above. -->

# Color

This builds and audits color systems. It generates ramps, maps their steps to roles and token names, converts notation and states the contrast targets a pair is judged against. The ramp *shape* (how many steps, what each is for) is `design-system`'s; this is the values craft.

Never estimate a color you could compute. Notation, a tinted neutral and a gradient's interpolation space are project choices, not findings. A broken role mapping, a failing pair and an out-of-gamut step are findings. Perceived lightness throughout means OKLCH `L`, from `0` to `1`.

Whether a pair is required to pass is the design's: contrast is APCA, recorded per pair by the designer in the design system, never computed by a builder, and `skills/accessibility-review/SKILL.md` leaves it unassessed. Surfaces and shadows belong to [depth.md](depth.md).

## Match the project's color system

Reuse the project's tokens and notation. A consistent hex system beats hex with `oklch()` scattered through it.

For a new system, `oklch()` is the best default, because its numbers behave the way the ramp rules below describe. Everywhere else, a color library produces the same ramp in the project's own notation ([color/color-formats.md](color/color-formats.md)).

## A system is ramps, not colors

One neutral ramp, one accent ramp and only the status ramps the product actually renders. A `warning` ramp nothing imports is maintenance for zero pixels. A second accent hue earns its place only when two things must be distinguishable at a glance. Otherwise use more steps of the one accent ramp.

A page spends the same ramps in everything drawn on it: grounds, panels, numbered dots, illustrations. By default that is the brand color in its shades, and the neutrals. Any other hue needs a reason you can name. "Warmer" isn't one, "a coin is gold" isn't one in a drawing, and a status color that marks no status isn't one either. In one hue, lightness does the telling apart: what the drawing is about takes steps far in lightness from its panel, dark and middle ones on a pale panel, pale and middle ones on a dark one. Real things keep their own colors: the product's own screen as it really looks, a logo or payment mark, a photo, another company's site inside a screen, a status. A brand whose written system has more colors keeps them, each in the role the system gives it, and an owner who asks for more colors gets them.

## Every step has a job

A ramp is not a gradient to pick from by eye. Each step exists because a role needs it: page background, component hover, border, solid fill, body text. Do not generate a step no role consumes. Both the Tailwind `50`–`950` and Radix `1`–`12` conventions map to those roles ([color/palette-structure.md](color/palette-structure.md)).

## Name primitives by hue, semantics by role

Primitives name a value (`--blue-600`) and are never applied in a component. Semantic tokens name a job (`--color-text-secondary`), point at a primitive and are the only tier components reference. That seam is what lets a theme repoint colors without touching components. The naming grammar and its anti-patterns are checks in `skills/design-system/audit.md`.

## Use a token only in its role

Never borrow a token because its value is right today. A separator used as a text color works until borders get lighter, and then the text goes with them. If a role has no token, add the token.

## Hold the hue across the ramp

A ramp holds one hue end to end, peaks in vividness mid-ramp and steps more finely at the light end. Build it with a color library, never by eye ([color/palette-generation.md](color/palette-generation.md)).

## One color, one meaning

Use a color for one purpose across the whole interface, treating anything within `15°` of OKLCH hue as the same color ([color/color-usage.md](color/color-usage.md)). Never let color be the only carrier of meaning. Pair it with an icon or a label, a requirement `accessibility-review` owns.

## Fill exactly one action per view

When filled color encodes primary emphasis, one primary action gets it and peers stay neutral. Put the color on the background, not the label. A filled button reads as primary across the room; accent-colored text on a neutral button reads as a link.

Keep an established hierarchy that already signals emphasis another way. Several colored backgrounds are fine when they encode distinct states or categories rather than competing as peers.

## Judge the rendered pair

A foreground is judged against the background it actually renders on, not the page background. The designer records each pair as an APCA Lc target by role (body Lc 75, preferred 90; non-body text 60; large text 45; fine icons 45; solid icons and UI 30; dividers 15; disabled 30) and a builder reuses it. When a pair misses its target, report the pair and the target it misses, then leave the colors alone. They are a design decision. Change them only when asked, and have the designer re-judge after ([color/contrast.md](color/contrast.md)).

## Pick a gradient's interpolation space

The space is a look, not a correctness setting. Default to `in oklab`, and reach for `in oklch` when a two-hue gradient goes gray in the middle ([color/color-usage.md](color/color-usage.md)).

## Section grounds change on purpose

Every section after the hero stands on the page ground. A page takes one other ground at most (its opposite ground, a neutral close to its own, or a step of the brand colour), for one run of neighbouring sections; grounds that alternate section by section chop the argument into slides. A short section between two of one ground takes that ground too. Between two grounds close in lightness, blend; between two far apart, cut hard at the section edge with no border rule, since a crossfade between far grounds passes through a muddy middle.

The brand colour at full strength is a ground spent small: one section of about a screen, whose content fills it, and only where the brand colour is muted; a saturated accent stays on buttons, links and one figure. Never put it under a form or under prices, where it drowns the one accent and makes fields and figures harder to read. The ink on it is a recorded pair like any other.

## Before you finish

| Pattern | Fix |
| --- | --- |
| A hex, `rgb(` or `oklch(` literal in a component file where a token exists | Reuse or add the role token, in the project's notation |
| One `oklch(` value in a codebase otherwise written in hex | Write it in the established notation unless a migration is in scope |
| `var(--blue-600)` or `bg-blue-600` in a component file | Point a semantic token at the primitive and use that |
| A semantic name containing a hue or a component, as in `--color-blue-button` or `--color-sidebar-gray` | Rename it for its role: `--color-accent-solid`, `--color-bg-surface` |
| `--color-primary` and `--color-text-primary` both defined | Rename the brand token `accent` |
| A `border` or `separator` token inside `color:`, or a `text` token inside `background:` | Add a token for the missing role |
| `hsl(` ramp values that differ only in lightness | Rebuild with a constant perceived hue, in the project's notation |
| `50`–`200` stepping as far apart in OKLCH `L` as mid-ramp steps do | Tighten the light end to about `0.04`–`0.05` per step |
| One chroma or saturation number copied across every hue's ramp | Use the same proportion of each hue's own maximum |
| A status hue within `15°` of the accent hue | Move it at least `15°` away, or give the destructive action a distinct treatment |
| Dark tokens equal to the light ramp in reverse step order | Lower the accent's chroma, widen the dark end and have the designer re-judge every pair |
| Color tokens set under both `prefers-color-scheme` and a `.dark` class | Pick one switching mechanism and use it throughout |
| A contrast fix that changes hue and leaves lightness | Change lightness, the channel contrast responds to |
| `prefers-contrast: more` overriding a color for both appearances in one block | Give each appearance its own increased-contrast value |
| Text on a color with alpha, such as `/50`, `rgba(` or `color-mix(` with `transparent` | Judge the rendered result, or use a solid token |
| `text-white` on a Tailwind `500` fill | Report it for the designer to judge; white on most `500` hues and several `600` hues misses the label's Lc target |
| `oklch()` chroma beyond sRGB with no sRGB value declared before it | Declare the sRGB value first, then the vivid one inside `@media (color-gamut: p3)` |

## Reporting

**Verification.** Without a browser: token values, the gamut of every declared color and both theme blocks present. With one: the background actually rendered behind the text, including opacity and any image beneath it, in both light and dark. Contrast is the designer's APCA call, so no pair is computed here. Report every check you could not run as `Not verified`.

A standalone review takes its severity ladder and format from [color/reporting.md](color/reporting.md).

Files in `color/`: [palette-structure.md](color/palette-structure.md) (what a system is made of, step roles) · [palette-generation.md](color/palette-generation.md) (producing ramp values, dark mode) · [color-usage.md](color/color-usage.md) (meaning, gradients, appearance variants) · [color-formats.md](color/color-formats.md) (notation, gamut) · [contrast.md](color/contrast.md) (APCA targets) · [reporting.md](color/reporting.md) (standalone review format) · `color/LICENSE` (upstream, MIT).
