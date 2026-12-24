# Move from Ark UI

Compared on `@ark-ui/react@5.37.2` and `@ui-sdk/react@0.1.0-beta.26`. The common props of tooltip, tabs and slider are mapped below, those of the password, date, file and image inputs in [migrate-from-ark-inputs.md](migrate-from-ark-inputs.md), and those of select, combobox, menu, dialog, drawer and date picker in [migrate-from-ark-popups.md](migrate-from-ark-popups.md). For a prop with no row, or another part, apply *What changes everywhere* and read both packages' installed types. In another framework, take the names from its adapters' installed types too.

## Order the move

1. List every `@ark-ui/*` import and the wrapper it sits behind. Record what each wrapper promises its callers: props, `data-*` selectors in CSS and tests, the submitted form data, and the delay or placement people see today. Record each part's accessible name, keyboard path and server HTML too.
2. Move an overlay together with every popup opened from inside it. The two libraries stack differently, and each mixed pairing breaks:
   - An Ark popup in a `Portal`, opened inside a modal UI SDK `Dialog`, lands in the part of the page the dialog makes inert. It paints behind the dialog and takes no clicks or keys. If the popup must stay on Ark for now, drop its `Portal` so it renders inside the dialog.
   - A UI SDK popup inside an Ark dialog opens and works, but one Escape closes both.
3. Move one part at a time behind its wrapper, keeping the wrapper's own props. New components use UI SDK, and unmoved ones stay on Ark.
4. Remove `@ark-ui/*` when no import is left.

A part is moved when its name, keyboard path, form data and server HTML match step 1's record, or the difference is one you chose and told the callers about.

## What changes everywhere

| Ark UI | UI SDK |
|---|---|
| `X.Root`, `X.Trigger` from one namespace | `X`, `XTrigger` as named exports of `@ui-sdk/react/<part>` |
| `asChild` with a child element | `render={<a href="/export" />}`. A wrapper that takes the element as `children` passes it as `render={children}`: the element keeps its own content and handlers. Type that prop `ReactElement`, because `render` refuses a `ReactNode` |
| `onValueChange({ value })`, `onOpenChange({ open })` | `onValueChange(value, details)`, `onOpenChange(open, details)` |
| Controlled: skip the state update to refuse | Skip it and call `details.cancel()` |
| `Portal` and `X.Positioner` around the content | Neither: the content renders in place and shows in the browser's top layer |
| `positioning={{ placement: "bottom-start", gutter: 8 }}` on the root | `side="bottom" align="start" sideOffset={8}` on the content |
| `lazyMount`, `unmountOnExit` | Closed content unmounts by default; `keepMounted` keeps it. Tooltip content always stays, hidden |
| `onExitComplete` | `onOpenChangeComplete={(open) => { if (!open) … }}`, because it also runs after opening |
| `X.RootProvider` with `useX()` | `controller={…}` on the part, from `create<Part>Controller()`. Its reads don't re-render, so keep state you display in React state |
| `X.Context` | A children function on a part that renders an element, such as `Tabs` or `PopoverContent`; it receives that part's state. The root of a popup (`Popover`, `Dialog`, `Select`, `Tooltip`) takes no function |
| `data-scope` and `data-part` selectors | `data-slot`, or the class you pass |

### State attributes

`data-state="open"` becomes `data-open`, and `data-state="closed"` becomes `data-closed`. In Tailwind, `data-[state=open]:` becomes `data-open:`. Search CSS, class strings and tests for `data-state`, `data-part` and `data-placement`: an old selector fails without an error.

Key animations by how they're written:

- **Transition:** put the values it enters from on `data-starting-style` and the values it leaves to on `data-ending-style`.
- **Keyframes,** such as `animate-in`: enter on `data-open` and exit on `data-ending-style`. `data-starting-style` lasts one frame, so a keyframe animation there never plays. Give the exit its own keyframes: reusing the enter's keyframe name in reverse doesn't restart the animation.

An exit keyed to `data-closed` doesn't hold the content on the page while it plays.

### Popups in place

The content is now a sibling of its trigger, so the parent's rules and events reach it.

- **Child selectors.** `space-y-*`, `divide-y`, `& > *` and `:last-child` count the content. With `space-y-*`, a trigger that was last gains a bottom margin: with a tooltip it's there all the time, and with a popover the layout jumps on open. Space the parent with `gap` on a flex or grid container, which ignores the content open or closed. Excluding `[popover]` from the rule doesn't fix this case, because the margin lands on the trigger, and tooltip content has no `popover` attribute until it first opens. Where the parent can't change, send the content elsewhere with `container`.
- **Events.** A click inside the popup bubbles to the elements around the trigger. Keep the part outside a clickable card or a link.
- **Forms.** Keep a dialog that contains a form outside any surrounding form. Moving its content with `container` isn't enough: React still runs the outer form's `onSubmit`, unless the inner one calls `event.stopPropagation()`.
- **Global stylesheet.** Import `@ui-sdk/core/layer.css` first, so your styles win over the library's and server HTML keeps closed content hidden.

## Tooltip

```tsx
// Ark UI
<Tooltip.Root openDelay={400} closeDelay={150} positioning={{ placement: "top" }}>
  <Tooltip.Trigger asChild><button type="button" onClick={onArchive}><ArchiveIcon /></button></Tooltip.Trigger>
  <Portal>
    <Tooltip.Positioner><Tooltip.Content>Archive</Tooltip.Content></Tooltip.Positioner>
  </Portal>
</Tooltip.Root>

// UI SDK
<Tooltip type="label" delay={400} closeDelay={150}>
  <TooltipTrigger onClick={onArchive}><ArchiveIcon /></TooltipTrigger>
  <TooltipContent side="top" sideOffset={8}>Archive</TooltipContent>
</Tooltip>
```

| Ark UI | UI SDK |
|---|---|
| `Tooltip.Arrow` with `Tooltip.ArrowTip` | `TooltipArrow` |
| `openDelay` (400) | `delay` (600) |
| `closeDelay` (150) | `closeDelay` (0) |
| Placement `bottom`, `gutter` 8 | `side="top"`, `sideOffset={4}` |
| `closeOnClick`, `closeOnPointerDown` | `closeOnPress` |
| `closeOnEscape={false}` | Cancel in `onOpenChange` when `details.reason` is `"escape-key"` |
| `closeOnScroll` | No matching prop |
| `interactive` | Always on: the pointer can move onto the content |
| `aria-label` on the root | Write the text in the content and choose `type` |
| `triggerValue`, `onTriggerValueChange` | `createTooltipController` with a `payload` and an `aria-label` on each trigger |
| `data-state`, `data-expanded` on the trigger | None: style the trigger from its own state |

The defaults differ, so write Ark's old delay, side and offset out when the design should stay the same.

Ark describes the trigger, and only while the tooltip is open. An icon-only button therefore needed its own `aria-label`. UI SDK links the text at all times. For a tooltip with one trigger, either drop the `aria-label` and set `type="label"`, or keep it and set `type="label"` when both say the same thing, so it's read once.

## Tabs

| Ark UI | UI SDK |
|---|---|
| `Tabs.Trigger` | `TabsTab` |
| `Tabs.Content` | `TabsPanel` |
| `Tabs.List`, `Tabs.Indicator` | `TabsList`, `TabsIndicator` |
| `activationMode` | `activation` |
| `loopFocus` | `loop` |
| `translations.listLabel` | `aria-label` on `TabsList` |
| `navigate` for link tabs | `render={<a href="…" />}` on `TabsTab` |
| `--left`, `--top`, `--width`, `--height` on the indicator | `--active-tab-left`, `--active-tab-top`, `--active-tab-width`, `--active-tab-height` |

Three behaviors change without a type error:

- **Panels unmount.** Ark keeps every panel mounted and hidden, so a half-filled field survives a tab change. Add `keepMounted` to panels that rely on that. Ark tabs with `lazyMount unmountOnExit` need nothing.
- **A first tab is selected.** Ark with no `defaultValue` selects nothing. To keep that, control the tabs and start from `value={null}`; `defaultValue={null}` still selects the first tab.
- **Disabled tabs take focus.** Ark skips them with the arrows. UI SDK stops on them, with `aria-disabled` in place of the native `disabled`, so move `:disabled` styles and test queries to `data-disabled`.

The indicator arrives without positioning or a transition. Put `position: relative` on the list and `position: absolute` on the indicator, set its place and size from the variables, and add the transition. Hide it while `:not([data-visible])`, because it has no position until the page's script runs.

## Slider

```tsx
// Ark UI
<Slider.Root name="price" defaultValue={[200, 800]} max={1000} step={10} aria-label={["Minimum price", "Maximum price"]} onValueChangeEnd={({ value }) => save(value)}>
  <Slider.Label>Price</Slider.Label>
  <Slider.ValueText />
  <Slider.Control>
    <Slider.Track><Slider.Range /></Slider.Track>
    <Slider.Thumb index={0}><Slider.HiddenInput /></Slider.Thumb>
    <Slider.Thumb index={1}><Slider.HiddenInput /></Slider.Thumb>
  </Slider.Control>
</Slider.Root>

// UI SDK
<Field>
  <Slider name="price" defaultValue={[200, 800]} max={1000} step={10} thumbAlignment="edge" onValueCommit={(value) => save(value)}>
    <FieldLabel>Price</FieldLabel>
    <SliderValue />
    <SliderControl>
      <SliderTrack>
        <SliderIndicator />
        <SliderThumb index={0} aria-label="Minimum price" />
        <SliderThumb index={1} aria-label="Maximum price" />
      </SliderTrack>
    </SliderControl>
  </Slider>
</Field>
```

The thumbs move inside `SliderTrack`, which centers them on its line, and `Slider.HiddenInput` goes away. Remove any offset that lined the Ark thumb up with its track.

| Ark UI | UI SDK |
|---|---|
| `Slider.Range` | `SliderIndicator` |
| `Slider.ValueText` | `SliderValue` |
| `Slider.Label` | `FieldLabel` inside a `Field` |
| `value={[40]}` for one thumb | `value={40}`; an array still works, stays an array in callbacks, and is what shadcn's `Slider` needs |
| `onValueChangeEnd({ value })` | `onValueCommit(value, details)` |
| `aria-label={[…]}` on the root | `aria-label` on each `SliderThumb` |
| `getAriaValueText={({ value }) => …}` | `format={(value) => …}`, which also sets the visible value |
| `thumbAlignment="contain"`, the default | `thumbAlignment="edge"` |
| `thumbAlignment="center"` | `thumbAlignment="center"`, the default |
| `data-focus` on the thumb | `:has(:focus-visible)` on the thumb |
| `Slider.MarkerGroup`, `Slider.Marker`, `origin`, `thumbCollisionBehavior` | No matching part or prop: draw marks yourself and hide them from screen readers |

Form data changes, so change the code that reads it in the same pull request:

| Slider | Ark UI submits | UI SDK submits |
|---|---|---|
| One thumb | `volume=40` | `volume=40` |
| Range | `price[]=200` and `price[]=800` | `price=200/800` |
| Disabled | `volume=40` | nothing |

If the server still needs a disabled slider's value, send it in a hidden input. For a `GET` form, keep reading `price[]` too, because saved links carry it.

A controlled Ark slider resets on its own. In UI SDK, pass `defaultValue` beside `value`, or reset does nothing.

While a key is held, Ark ends the change on every repeat. UI SDK commits once, when the key comes up. On a horizontal slider, Up and Down do nothing in Ark and change the value in UI SDK. Ark hides the thumbs until the page hydrates; UI SDK's server HTML already shows them in place.

## Open upstream reports

These were open in `vercel-labs/ui` when this file was written. The first three were reproduced here in Chromium. The last two need Safari on an iPhone and were not: neither showed in Chromium at phone size with touch. Before you rely on one or work around it, check it: `gh issue view <number> -R vercel-labs/ui --json state,title`.

**Reproduced**

- **Modal Dialog** ([#2342](https://github.com/vercel-labs/ui/issues/2342)): a script that adds its own overlay to `body`, such as a card check or bank login, can't be seen or used over an open modal dialog, whatever its `z-index`. Close the dialog before the script starts and open it again after, with `keepMounted` on the content to keep what was typed.
- **Date Input, Date Picker** ([#2343](https://github.com/vercel-labs/ui/issues/2343)): the segmented input takes one date. `mode="range"` with two dates is a type error on `DateInput`, and when forced it shows one empty date, submits an empty string and logs nothing. Use two inputs, or the Date Picker with its free-text inputs.
- **Menu item** ([#2117](https://github.com/vercel-labs/ui/issues/2117)): when an async handler fails, the error reaches neither the console nor error tracking, in development or production. Catch the error in the function, call `reportError(error)` and show a message. Don't return its promise to the item: see [Menu](menu.md#actions-that-take-time). The report also names Button and the toast action, which weren't tried here.

**Not reproduced**

- **Popover shown as a sheet** ([#1022](https://github.com/vercel-labs/ui/issues/1022)): in Safari on iOS, the trigger's row can keep the sheet's width from the second open.
- **Select shown as a sheet inside a sheet dialog** ([#1433](https://github.com/vercel-labs/ui/issues/1433)): with the on-screen keyboard up on iOS, tapping the trigger can close the keyboard and show no sheet.
