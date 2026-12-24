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
| Password Input | [references/password-input.md](references/password-input.md) |
| Date Input, one date or a range | [references/date-input.md](references/date-input.md) |
| File Input | [references/file-input.md](references/file-input.md) |
| Image Cropper | [references/image-cropper.md](references/image-cropper.md) |
| Select | [references/select.md](references/select.md) |
| Combobox | [references/combobox.md](references/combobox.md) |
| Menu | [references/menu.md](references/menu.md) |
| Dialog | [references/dialog.md](references/dialog.md) |
| Drawer | [references/drawer.md](references/drawer.md) |
| Date Picker, one date or a range | [references/date-picker.md](references/date-picker.md) |
| Any part replacing its `@ark-ui/*` version, or a repo with both packages | [references/migrate-from-ark.md](references/migrate-from-ark.md), then the part's own file |

A part without a file here has its page in the installed docs. The rules below cover it too.

## Refuse a change in both places

Change callbacks receive the new value and `details`: `onValueChange(value, details)`, `onOpenChange(open, details)`. `details.reason` says what asked for the change.

To refuse a change to a controlled part, call `details.cancel()` in the callback and keep the old prop. Each half fails alone:

- Keeping the old `value` without cancelling logs a development warning a moment later, and throws when the test setup sets `globalThis.__UI_SDK_STRICT__ = true`. On Tabs, the controller's `select()` also returns `true` for a selection that never happened.
- Cancelling while still passing a new `value` shows the new one.

Test cancellation on an uncontrolled part: refuse the first attempt, check that the state held, then check that the next attempt works. With a controlled value, a missing state update makes a broken cancellation look correct.

## Reset a controlled part

Pass `defaultValue` beside `value` on a controlled part inside a form. When the value differs from that default, a form reset then runs `onValueChange` with it and the reason `reset`, just after the `reset` event, so a test has to wait for it. Without `defaultValue`, the callback never runs and your state keeps the old value. On File Input, the page then lists files the form no longer submits.

React resets a `<form action={fn}>` itself each time the action finishes, even when the server refused the data, so the next send carries the defaults. To keep what the user entered, cancel that reset and leave the action on the form: `<form action={fn} onReset={(event) => event.preventDefault()}>`. A `type="reset"` button then does nothing either. Return a refusal from the action: one that throws replaces the form with the error page. To clear the form, after a save that worked or from a button, change the `key` of the component that holds the form and its state. Pass it the saved values first, and keep the "saved" message outside it. The new `key` drops keyboard focus to the page, so move it to that message or to the first field.

## Write the text for the page's language

`locale` changes how values look. It doesn't translate the text a part writes itself, and much of that is only heard by screen readers. An empty `FieldError` shows English or the browser's language, not the page's. When the page's language is fixed or isn't English, write these yourself:

| Text | Set it with |
|---|---|
| Validation messages | `<FieldError match="valueMissing">` and one more for every other problem the field can have. A problem with no matching error blocks the submit, and your page shows nothing. The user gets at most the browser's own bubble, in English or the browser's language |
| Names, role descriptions and spoken values the part gives its own controls | `aria-label`, `aria-roledescription` and `aria-valuetext` on that part |
| What a change announces, such as "1 file accepted." | the part's `announcement` prop |

## Check it in a browser

Load the server's HTML with JavaScript off, then hydrate it and read the console. Go through the part with the keyboard alone, and once more with a disabled item. In a form, read the submitted `FormData` and then reset.

Style the exposed states with the project's tokens. If a wrapper loses a behavior, compare it with the unwrapped part first, then use `ui-sdk-primitives` to isolate the failing slot.
