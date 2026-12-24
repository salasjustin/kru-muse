---
name: ui-sdk
description: "Vercel Labs UI SDK (@ui-sdk/*). Use to choose, integrate or test components in an installed framework adapter, or to move components there from Ark UI. For custom slots and behavior use ui-sdk-primitives. AI SDK and json-render are separate libraries."
user-invocable: false
---

Reproduced on **`@ui-sdk/react@0.1.0-beta.26`** (npm `latest`, 2026-12-24) with `@ui-sdk/core@0.1.0-beta.26` and `react@19.3.1`. Re-verify after a beta or minor bump.

## Find the part

Resolve the workspace's [UI SDK](https://github.com/vercel-labs/ui) adapter and core together. Follow the adapter's installed `docs/llms.txt` to the component page, then check the subpath export. Match the host framework. The examples in this skill use React.

Then read the file for the part you're building:

| Part | Read |
|---|---|
| Tabs | [references/tabs.md](references/tabs.md) |
| Tooltip | [references/tooltip.md](references/tooltip.md) |
| Slider, one value or a range | [references/slider.md](references/slider.md) |
| Any part replacing its `@ark-ui/*` version, or a repo with both packages | [references/migrate-from-ark.md](references/migrate-from-ark.md), then the part's own file |

A part without a file here has its page in the installed docs. The rules below cover it too.

## Refuse a change in both places

Change callbacks receive the new value and `details`: `onValueChange(value, details)`, `onOpenChange(open, details)`. `details.reason` says what asked for the change.

To refuse a change to a controlled part, call `details.cancel()` in the callback and keep the old prop. Each half fails alone:

- Keeping the old `value` without cancelling logs a development warning a moment later, and throws when the test setup sets `globalThis.__UI_SDK_STRICT__ = true`. On Tabs, the controller's `select()` also returns `true` for a selection that never happened.
- Cancelling while still passing a new `value` shows the new one.

Test cancellation on an uncontrolled part: refuse the first attempt, check that the state held, then check that the next attempt works. With a controlled value, a missing state update makes a broken cancellation look correct.

## Check it in a browser

Load the server's HTML with JavaScript off, then hydrate it and read the console. Go through the part with the keyboard alone, and once more with a disabled item. In a form, read the submitted `FormData` and then reset.

Style the exposed states with the project's tokens. If a wrapper loses a behavior, compare it with the unwrapped part first, then use `ui-sdk-primitives` to isolate the failing slot.
