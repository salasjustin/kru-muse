---
name: effect-ui
description: "Effect UI (effect/ui, effect/ui/html) on Effect v4: Html.component state, Commands, live data over WebSockets, third-party widgets, Story, HtmlPlay and mounted tests. Separate from React, Svelte and @ui-sdk/*; use effect-v4 alone for headless operations."
user-invocable: false
---

Reproduced on **`effect@4.2.2`** (npm `latest`, 2026-12-25) with Node 24, TypeScript 7.0.2 and jsdom 29.1.1. Re-verify after a minor bump. These exports are experimental.

## Put the command where its answer belongs

Find the component that will still exist when the answer arrives. An optimistic delete can remove the row that issued it. Let the surviving list issue the delete and handle recovery. Use the [command lifetime rules](https://github.com/Effect-TS/effect/blob/effect@4.2.2/ai-docs/src/90_ui/01_basics/40_command-results.ts) and `effect-v4` for the operation itself.

Keep `update` pure. Capture the submitted value in the command arguments. Map the outcome to a message, store a successful snapshot separately from the current draft and keep the draft on failure. Clear the stale error on resubmission. `h.isRunning` is view-only (`update` cannot read it, and `Command.Service` defaults to `"concurrent"`), so what `update` decides on — such as ignoring a second submit while saving — belongs in the model (`saving: boolean`). If overlapping saves are allowed, identify which result still owns the saved state.

## Follow live data and mount someone else's widget

Read [live.md](live.md) when the server pushes changes to the page, or when a third-party player, map or chart has to survive changing arguments. It holds a reconnecting `Query.StreamService`, `BrowserHost.mount` under `Layer.launch`, and `Mount.makeStream`.

## Reproduce an edit during a save

Check the installed subpaths with strict types and `exactOptionalPropertyTypes`. The [editor test](editor.md) uses `Command` and `UiSchema` from `effect/ui`, `Html` from `effect/ui/html` and `Story` from `effect/ui/testing`.

1. Assert the exact issued command, including its snapshot. Before sending a second edit or checking that a second submit is ignored, call `keepPending` on that command. A Story rejects the next send with unacknowledged work even after `expectExact`. Resolving first removes the race the test was meant to exercise.
2. Resolve the earlier snapshot. Verify both the saved value and the newer draft. A Story supplies the answer itself, so it cannot establish that the service ran.
3. For real Commands over test Layers with deterministic settling and `TestClock` (no jsdom or polling), use `HtmlPlay` from `effect/ui/html/testing` on `TestHost` from `effect/ui/testing`. To verify real DOM flush and unmount behavior, [mount the editor](mounted.md) with `BrowserHost`, building the test Layer into the enclosing mount scope with `Layer.build` rather than `mountEffect(...).pipe(Effect.provide(layer))` (which closes the Layer scope as soon as `mountEffect` returns). Wait for the rendered alert to disappear as well as the model to update, since the model can advance before the DOM flush.

Choose the [test level](https://github.com/Effect-TS/effect/blob/effect@4.2.2/ai-docs/src/90_ui/10_testing/LLMS.md) by what could break. For event wiring with simulated results, use `HtmlScene` from `effect/ui/html/testing`.
