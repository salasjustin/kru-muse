---
name: design-gallery
description: The in-repo component gallery — every component and its states on the app's own dev server, maintained as ordinary app code.
disable-model-invocation: true
---

<!-- technique adapted from jakubkrehel/skills `state-machine` (MIT © 2026 Jakub Krehel): where a preview's states come from, how the data reaches them, and the check that each renders.
     TEAM-ADAPTED: upstream's throwaway route and `__state` switcher are left out, since the gallery is permanent previews by design. -->

Every component and every state it has, on one page, out of the repo's real parts — with the loop a builder already has: save the file, see it.

## Convention over configuration — the whole design

A preview is `previews/<component>.tsx` (the stack's extension): one default export rendering one component in each state worth seeing, using the component's own prop names. The gallery finds it by globbing the directory. **Registration is the file existing.**

```tsx
// previews/button.tsx
import { Button } from "@app/ui";

export default () => (
  <>
    <Button>Label</Button>
    <Button disabled>Label</Button>
    {/* each state the component's own props name */}
  </>
);
```

```tsx
const previews = import.meta.glob("./previews/*.tsx", { eager: true });
```

A gallery that lists its components in a config has a second place to update, and the list is the half that gets forgotten — so a builder adds a component, ships it, and it is missing from the surface people open to find out what exists. Under convention the add is one file and the removal is a delete. The filename is the label; the import says what it renders.

`import.meta.glob` is Vite's (SvelteKit, React Router, TanStack Start). Elsewhere the same move is whatever the stack reads a directory with — the format holds, the glob call is the stack's.

## Stand one up

1. **Put it where the components already live.** Components inside an app get a dev-only route there — `/dev/gallery`, excluded from the production build — inheriting the providers, the stylesheet, the token file, the router and HMR the app already wires, so a preview renders what a screen renders. Components in their own package get a **workspace app** of their own depending on it (`workspace:*`): a package has no dev server, so the gallery is the app that gives it one. The gallery is an app in both branches — the workspace layout picks which branch, not whether.
   A gallery app imports the package's **source** stylesheet entry rather than its built `dist`: under a JIT engine the built sheet holds only the utilities the app already wrote, so a class a preview introduces has no rule and fails silently.
2. **Glob the previews directory** and render each default export under its filename.
3. **Write one preview and open the route.** Done when changing a component shows up in the gallery with no file touched but its own.

The repo's own typecheck and lint already cover it — it is app code.

## What a preview carries

**The states, not the happy variant.** The default render is the one everyone has already seen; a preview earns its line by holding the ones nobody opens — empty, loading, error, disabled, focus, the string long enough to wrap, the list of one. Shipping only the primary variant tells the next reader the other states are fine when nobody has looked.

### Where the states come from

The component's own code branches, and nothing else. Read it and its data hooks:

- **Data** — loading, empty, error, one item, a typical set, a set long enough to scroll or paginate, some requests resolved and others pending, stale data refetching.
- **Account** — plan tier, role and permission checks, owner versus member.
- **Feature** — flags, trials, limits reached, a locked feature.

A state the code cannot reach is not a state: never add a branch to a component to make one reachable. Where the design shows a state the code lacks, list it as missing in the slice's report and leave it out of the preview. Name each state the way the product talks about it (`empty`, `enterprise`, `member-no-access`), and combine kinds only where the code branches on the combination (`member-empty`), never as a cross product.

### How the data gets in

Feed each state at the data boundary, without editing the component. Props first, where the component takes its data as props. Otherwise the app's own seam: a seeded query cache, a mock provider or the project's request handlers. A fixture threaded through five levels of props tests a path production never takes. Where the only way in is editing the component, say so and ask before adding a seam.

Sample data is a literal in the file: it reads at a glance and it diffs. It is shaped like the product, with real-looking names, timestamps, amounts and the item counts users actually have; three rows of "Test item" make every state look fine. A loading or pending state holds still: it stays pending, never resolving after a timeout.

**Open the route and check each state renders.** The preview must show the mock data, not the real data and not a blank region. Mock data that never appears is the common failure: live sync, a cache that refetches over the seed, or a server boundary dropping the fixture. Fix the plumbing before the slice is done; with no browser at hand, say so rather than claim it.

Three things a screen gives a component for free, which a preview supplies itself:

- **Explicit size** for anything with no intrinsic one — loaders, rings and image placeholders render invisible without it.
- **An open state** for overlays. A control holding its own open state is driven by the preview; one taking `open` is passed it.
- **Its context** — a component reaching for a router or a theme provider needs one wrapped around it. The in-app route supplies this, which is why it is step 1.

`fixed` resolves against the cell the gallery lays out rather than the viewport, so a corner-anchored element lands at the cell's corner. Compose around it.

## Keep it true

**The preview lands in the same slice as the component.** A gallery is worth opening while it is complete; a lagging one answers *what does this system have* wrongly, which is worse than not answering.

## Owned elsewhere

- **Rendered routes** — the states and widths of the running app, and the `file:line` behind a defect: `skills/visual-review/SKILL.md`.
- **Whether a value is on-system** — the repo's conformance gate, at every commit.
- **Publishing to people who don't write code** — the sync lane for the **designer** (`${CLAUDE_PLUGIN_ROOT}/references/design-sync.md`), not the engineering lead.
- **Whether the build matches the approved spec** — `visual-reviewer` at 1440 and 375.
