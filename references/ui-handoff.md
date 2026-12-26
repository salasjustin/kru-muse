# The UI handoff — the seam, the closed set, and what rides with the builders

Detail behind `lead` → Step 3, and `visual-reviewer`'s spec-match pass. Reached when the change list contains a `.tsx`/`.svelte`/custom-element file or a plain TypeScript DOM module; a change that touches no component never loads this.

Four things live here: **who writes components** (the seam), **why conformance is a handoff property rather than a review finding** (the closed set), and the two crafts that ride *with* the UI builders instead of getting a hop of their own (**motion**, **primitives**).

## The UI seam (component ↔ everything-else split)

**Only `react-ui-builder`, `svelte-ui-builder`, `web-components-builder` and `hono-ui-builder` write components.** Every other seat hands component implementation across the seam — the framework seats (`sveltekit-builder`, `react-router-builder`, `nextjs-builder`), which own the **network boundary** (routes, loaders/`load`, actions, caching) and mount components as thin glue (`<Page {...props} />`), and the domain seats (`stripe-specialist`, `better-auth-specialist`, the data seats) alike, each of which states its own half in a **Builder owns** line.

**A file's directory does not own it**: `methods/stripe/form.tsx` is a component that happens to live under `stripe/`, and its React state, effects and lifecycle are `react-ui-builder`'s however much money the surrounding feature moves.

Component implementation routes to the render-library seat: `react-ui-builder` (React Router + Next), `svelte-ui-builder` (SvelteKit), `hono-ui-builder` (UI written in `hono/jsx`, mounted by a `hono-builder` route), or `web-components-builder` where no framework renders the UI — a plain TypeScript DOM app, or a component that has to **outlive a framework** (an embedded third-party widget, a multi-stack design system). That fourth seat's contract is the same seam in its native spelling: for an element, **attributes and properties in, `CustomEvent`s out**, and its public API (tag name, attributes, event `detail`, exposed `part`s and themeable custom properties) is what you carry on handoff instead of a props contract; for a plain DOM module, you carry its exported signature (the root and data it takes, the callbacks or events it fires, its teardown) instead.

The contract is **data-agnostic components**: everything crosses as serializable props + callbacks; components never touch loader data hooks, route types, or server imports (framework rendering imports like `Link` are fine — the seam is data flow, not rendering). You carry the **props contract** between the two seats on handoff (name, props, callbacks, loading/empty/error states) — either seat can author it, and they can run in either order (or parallel once the contract is fixed).

**Trivial, route-private markup stays with the framework seat** (a redirect notice, a bare error state) — don't pay a two-seat hop for a page that's all glue.

## Conformance is prevented, not detected

Design intent is settled **upstream** when the PM (or owner) approves the designer's mockups; engineering's job is to match the **approved spec**, not to re-decide the look. Don't try to catch token drift at the end — make it unavailable at the start. Two halves, both yours to enforce on the handoff:

- **The approved design spec and the token file are authoritative and closed.** Mockups + build spec come from the PM (`references/design-spec.md`). The token file is the *only* source of values in code. A builder writes **no literal value** that isn't in it. If the spec or system doesn't cover what the slice needs, it comes back as a **named gap** to the **PM** with the token name it would need. No seat extends the design system without an updated approved spec from the designer.
- **The handoff names the closed set and the spec.** Point at the token file and the approved mockups/build spec — never paraphrase values. Name components, variants, states, and breakpoint behavior from the build spec. **An unnamed value is a named gap; states the spec names must be built and named in the return.**

What *is* machine-checkable is the source: a literal hex, an off-scale `p-[13px]`, an ad-hoc duration are all greppable — and that is the **repo's own gate**, set up by the builder in Phase 0 and holding at every commit, not a review pass anyone dispatches. Procedure and craft: `${CLAUDE_PLUGIN_ROOT}/references/ui-practice.md` → *The conformance gate*. **Pixels vs the mockups** are **PM acceptance** on the preview (1440 and 375), or a task-named `visual-reviewer` pass — not lead Step 4. A gate runs in no context window and can't be skipped because a review pass was deferred.

The vocabulary is **shadcn's semantic set** as plain custom properties — the naming only, no shadcn or Tailwind dependency (`skills/roster/shared-blocks.md` → Block E is the canonical seat-facing text). The builders read the names off the real token file, which is the only authority: a brownfield repo has already answered the naming question and its names win. A handoff points at that file and never restates its values.

## Motion rides with the UI builders

There is no motion seat and no motion gate: motion intent comes from the approved design spec in the handoff; if the spec does not settle it, the PM gets it from the designer before builders run. The UI component builder implements it in-place (it carries the vendored Emil Kowalski pack: restraint gate + exact curves/durations/origins). Motion in the built UI is checked against the approved spec in **PM acceptance** on the preview, or a task-named `visual-reviewer` pass.

## UI primitives ride with the UI builders

Interactive UI primitives (modal/dialog/dropdown/menu/combobox/select/date-picker/tabs/tooltip/popover/toast) belong to the **UI component builders** — they check native HTML first (`modern-html`, loaded directly by `web-components-builder` and `hono-ui-builder`, and through `ark-ui`'s *Check the platform first* by `react-ui-builder` and `svelte-ui-builder`), carry `modern-css` and the design-token discipline, and build the accessible primitive in-place as part of the component work they already own.

**The platform comes first**: `<dialog>`/`showModal()`, the `popover` attribute, `<details name>`, `inert` and constraint validation each replace a primitive outright, and `modern-html` carries which are safe today.

Past that, `react-ui-builder`/`svelte-ui-builder` carry the `ark-ui` skill and its reach-for judgment: already-on-Ark, and Vue/Solid/Svelte with no component library yet → Ark; brownfield defers to the repo's existing lib, and a root **`components.json`** means shadcn, whose own vendored skill `react-ui-builder` loads, with `base-ui` or `ui-sdk` beside it when that is shadcn's base. With no `components.json`, a repo with both `@ark-ui/*` and `@ui-sdk/*` is moving to UI SDK: new components use `ui-sdk`, and unmoved ones stay on Ark.

**Greenfield React is the one call that is yours** — Ark and shadcn are both available, both answer to the same tokens, so **name the primitive library in the plan** (shadcn buys a styled, source-owned catalog and a Tailwind dependency; Ark buys headless primitives with no opinion on styling). Leave it unnamed and the builder stops to ask.

Building it accessibly in the first place is the point. `accessibility-reviewer` catches what that missed, and is **not a net the build leans on**: a criterion that keeps failing is a builder-prompt problem, not an audit-frequency one, and the seat is told to say so. Route the primitive to the UI builder as part of the feature.
