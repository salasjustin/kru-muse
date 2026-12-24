# Tooltip

A tooltip adds a hint to a control that already works without it. A tap on a plain tooltip's trigger only presses the control, so text a touch user needs belongs on the page. For an info button whose only job is the tip, set `toggleable`: a press then opens and closes it.

## Example · name an icon button

```tsx
import { Tooltip, TooltipContent, TooltipTrigger } from "@ui-sdk/react/tooltip"

export function ArchiveButton({ onArchive }: { onArchive?: () => void }) {
  return <Tooltip type="label">
    <TooltipTrigger onClick={onArchive}>
      <svg aria-hidden="true" width="16" height="16"><rect width="16" height="16" /></svg>
    </TooltipTrigger>
    <TooltipContent>Archive</TooltipContent>
  </Tooltip>
}
```

`type` goes on `Tooltip`. Without it, the part decides in the browser whether the text names or describes the trigger. The server's HTML can only describe, so an icon-only button has no name until it hydrates. `type="label"` names it from the first HTML. A trigger with its own text needs no `type`: the tooltip describes it, open or closed. A project wrapper used for both kinds of trigger passes `type` through, since `type="label"` on a text button replaces its name.

## A disabled trigger

Keep the button focusable with `aria-disabled="true"` and ignore its presses in your own handler, because `onClick` still runs. A native `disabled` button takes no focus, so keyboard users never reach the reason it's disabled, and development builds warn. Style `aria-disabled` to look disabled; the browser greys out only the native state.

## Sharing and timing

- `delay` is 600 ms and `closeDelay` is 0. Keyboard focus opens the tooltip at once.
- Tooltips group on their own: once one is open, the next opens immediately. There is no provider, so a different delay for the whole app lives in the project's own wrapper.
- For many triggers with one tooltip, create a controller with `createTooltipController<Payload>()` from `@ui-sdk/core/tooltip`. Pass it to `Tooltip` and to each `TooltipTrigger` with a `payload`, then read `state.payload` in a children function on `<TooltipContent<Payload>>`. The content renders before the first open, so handle an `undefined` payload. Give each trigger its own `aria-label`: with `type="label"` alone, no trigger has a name until the first open, and then all of them take the name of the last one opened.

## Style and layout

The content stays in the page while closed, `hidden`, right after the trigger. Import `@ui-sdk/core/layer.css` first in the global stylesheet: it puts the library's own styles below yours, and it keeps closed content hidden before hydration even when a class sets `display`.

The content is a `div`, which inside a `<p>` is invalid HTML and breaks hydration. There, pass `render={<span />}` to `TooltipContent`.

Style `data-open`, `data-side` and `data-align` on the content. Animate a transition from `data-starting-style` and to `data-ending-style`; the content stays until the exit finishes. The trigger carries no open or closed attribute.

## Check

Read the button's accessible name with JavaScript off, then after hydration. Tab to the trigger: the tooltip opens. Escape closes it and focus stays on the trigger. Move the pointer from the trigger onto the tooltip: it stays open.
