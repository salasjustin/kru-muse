# Move popups from Ark UI

Select, Combobox, Menu, Dialog, Drawer and Date Picker, compared on `@ark-ui/react@5.37.2` and `@ui-sdk/react@0.1.0-beta.26`. Read [migrate-from-ark.md](migrate-from-ark.md) first: its order of work, *What changes everywhere* and *Popups in place* apply to these parts too.

Each part below starts with what changes **without a type error**, because the compiler won't point you to it. The renamed props come after.

Four changes reach several parts:

- **A press on the page only closes the popup.** With a Select or Menu open, Ark closes it and passes the press to the button under the pointer. UI SDK closes it and drops the press. Add `modal={false}` where the press has to go through.
- **An empty optional field is submitted.** Ark's Select sends nothing; UI SDK sends `plan=`. Check that the server treats an empty string as no choice.
- **Closed content is gone from the page.** Ark keeps it there, hidden, unless `lazyMount` and `unmountOnExit` are set. Text typed in a closed dialog or drawer is lost, and tests that find closed options stop finding them. Add `keepMounted` to the content where the old behavior matters, and a `key={record.id}` where one dialog serves several records.
- **Window blur closes Select and Combobox popups** (and a `multiple` Combobox also clears typed search text). Ark keeps both open and leaves the typed text. Cancel `details.reason === "window-blur"` in `onOpenChange` (`details.cancel()`) to match Ark.

## Select

**Changes without a type error**

- Down on the last item wraps to the first. Ark stops there; pass `loop={false}` to keep that.
- `required` stops the form with a message in `FieldError`.
- A controlled select resets only when it has a `defaultValue` beside `value`.
- The gap to the trigger is 4 pixels, from 8.

```tsx
// Ark UI
<Select.Root collection={createListCollection({ items: plans })} name="plan" defaultValue={["pro"]} onValueChange={({ value }) => setPlan(value[0] ?? null)}>
  <Select.Label>Plan</Select.Label>
  <Select.Control>
    <Select.Trigger><Select.ValueText placeholder="Choose a plan" /></Select.Trigger>
  </Select.Control>
  <Portal>
    <Select.Positioner>
      <Select.Content>
        {plans.map((item) => <Select.Item key={item.value} item={item}>
          <Select.ItemText>{item.label}</Select.ItemText>
          <Select.ItemIndicator><CheckIcon aria-hidden="true" /></Select.ItemIndicator>
        </Select.Item>)}
      </Select.Content>
    </Select.Positioner>
  </Portal>
  <Select.HiddenSelect />
</Select.Root>

// UI SDK
<Field name="plan">
  <FieldLabel>Plan</FieldLabel>
  <Select items={plans} defaultValue="pro" placeholder="Choose a plan" onValueChange={setPlan}>
    <SelectTrigger><SelectValue /></SelectTrigger>
    <SelectContent>
      {plans.map((item) => <SelectItem key={item.value} value={item.value} disabled={item.disabled}>
        {item.label} <SelectItemIndicator><CheckIcon aria-hidden="true" /></SelectItemIndicator>
      </SelectItem>)}
    </SelectContent>
  </Select>
  <FieldError />
</Field>
```

| Ark UI | UI SDK |
|---|---|
| `collection` | `items`, and `disabled` on each `SelectItem` you draw |
| `value={["pro"]}` for one choice | `value="pro"` or `null`; an array only with `multiple` |
| `Select.ValueText placeholder` | `placeholder` on `Select` |
| `Select.HiddenSelect` | Gone: `name` on the `Field` or the `Select` submits the value |
| `Select.ClearTrigger` | `SelectClear` |
| `Select.ItemGroup`, `Select.ItemGroupLabel` | `SelectGroup`, `SelectGroupLabel` |
| `loopFocus` | `loop`, on by default |
| `invalid` | The `Field` around it |

## Combobox

**Changes without a type error**

- **The form submits the value, not the text.** Change the code that reads it in the same pull request:

  | Combobox | Ark UI submits | UI SDK submits |
  |---|---|---|
  | France chosen | `country=France` | `country=fr` |
  | France and Japan, `multiple` | the search text only | `country=fr` and `country=jp` |
  | "abc" typed, nothing chosen | `country=abc` | `country=`, and `required` stops the form |

- **Typed text that isn't chosen disappears** when focus leaves, even when nothing was chosen before. Ark then leaves it in the field and submits it.
- Emptying the text sets the value to `null` at once. Ark keeps the old value until another is chosen.
- A click in the field opens the list. Ark waits for typing unless `openOnClick` is set.
- With `allowCustomValue`, Enter takes the text as the value and a second Enter submits the form. In Ark, one Enter does both.
- With `multiple`, Backspace in an empty field removes the last choice.
- Reset goes back to `defaultValue`. Ark's combobox ignores it.
- The items are filtered for you. Remove `useListCollection` and `useFilter`; for results from a server, pass `filter={false}`, or they're filtered twice.

```tsx
// Ark UI
<Combobox.Root collection={collection} name="country" defaultValue={["fr"]} onInputValueChange={({ inputValue }) => filter(inputValue)} onValueChange={({ value }) => setCountry(value[0] ?? null)}>
  <Combobox.Label>Country</Combobox.Label>
  <Combobox.Control>
    <Combobox.Input />
    <Combobox.Trigger><ChevronDownIcon aria-hidden="true" /></Combobox.Trigger>
  </Combobox.Control>
  <Portal>
    <Combobox.Positioner>
      <Combobox.Content>
        <Combobox.Empty>No country found</Combobox.Empty>
        {collection.items.map((item) => <Combobox.Item key={item.value} item={item}>
          <Combobox.ItemText>{item.label}</Combobox.ItemText>
        </Combobox.Item>)}
      </Combobox.Content>
    </Combobox.Positioner>
  </Portal>
</Combobox.Root>

// UI SDK
<Field name="country">
  <FieldLabel>Country</FieldLabel>
  <Combobox itemToLabel={countryName} defaultValue="fr" onValueChange={setCountry}>
    <ComboboxInput />
    <ComboboxTrigger aria-label="Show countries"><ChevronDownIcon aria-hidden="true" /></ComboboxTrigger>
    <ComboboxContent>
      <ComboboxEmpty>No country found</ComboboxEmpty>
      <ComboboxList>
        {countries.map((item) => <ComboboxItem key={item.value} value={item.value} label={item.label}>{item.label}</ComboboxItem>)}
      </ComboboxList>
    </ComboboxContent>
  </Combobox>
  <FieldError />
</Field>
```

| Ark UI | UI SDK |
|---|---|
| `inputValue`, `onInputValueChange({ inputValue })` | `query`, `onQueryChange(query, details)` |
| `inputBehavior="autohighlight"` | `autoHighlight` |
| `inputBehavior="autocomplete"` | The Autocomplete part |
| `Combobox.ClearTrigger` | `ComboboxClear` |
| `openOnClick`, `openOnChange` | No matching prop: a click, typing and the arrow keys all open the list |

## Menu

**Changes without a type error**

- **An action that returns a promise keeps the menu open** until it settles or the user closes it. Ark closes at once. In UI SDK, closing it early lets the action run twice. A failure only sets the item's `error` state, while in Ark it reaches error tracking as an unhandled rejection. Call the function without returning its promise, as in [Menu](menu.md#actions-that-take-time).
- **Checkbox and radio items keep the menu open,** and only their own callbacks run. Ark closes the menu and also calls `onSelect`. Add `closeOnSelect` to keep closing.
- **`onAction` also receives items from submenus.** In Ark, each nested `Menu.Root` has its own `onSelect`, so check that two menus don't share a `value` with different meanings.
- Arrow keys stop on disabled items, which still don't run, and wrap at the end. Ark skips them and stops at the end; `loop={false}` turns the wrapping off.
- The context trigger is a `div`, not a button. Add `tabIndex={0}` to keep it reachable by keyboard.

```tsx
// Ark UI
<Menu.Root onSelect={({ value }) => run(value)}>
  <Menu.Trigger>Actions</Menu.Trigger>
  <Portal>
    <Menu.Positioner>
      <Menu.Content>
        <Menu.Item value="docs" asChild><a href="/docs">Docs</a></Menu.Item>
        <Menu.CheckboxItem value="grid" checked={grid} onCheckedChange={setGrid}>
          <Menu.ItemText>Show grid</Menu.ItemText>
          <Menu.ItemIndicator><CheckIcon aria-hidden="true" /></Menu.ItemIndicator>
        </Menu.CheckboxItem>
        <Menu.Separator />
        <Menu.Root onSelect={({ value }) => run(value)}>
          <Menu.TriggerItem>Move</Menu.TriggerItem>
          <Portal>
            <Menu.Positioner>
              <Menu.Content><Menu.Item value="top">To the top</Menu.Item></Menu.Content>
            </Menu.Positioner>
          </Portal>
        </Menu.Root>
      </Menu.Content>
    </Menu.Positioner>
  </Portal>
</Menu.Root>

// UI SDK
<Menu onAction={(value) => { run(value) }}>
  <MenuTrigger>Actions</MenuTrigger>
  <MenuContent>
    <MenuItem value="docs" render={<a href="/docs" />}>Docs</MenuItem>
    <MenuCheckboxItem value="grid" checked={grid} onCheckedChange={setGrid}>
      Show grid <MenuItemIndicator><CheckIcon aria-hidden="true" /></MenuItemIndicator>
    </MenuCheckboxItem>
    <MenuSeparator />
    <MenuSub>
      <MenuSubTrigger>Move</MenuSubTrigger>
      <MenuSubContent><MenuItem value="top">To the top</MenuItem></MenuSubContent>
    </MenuSub>
  </MenuContent>
</Menu>
```

| Ark UI | UI SDK |
|---|---|
| `onSelect({ value })` on the root | `onAction(value, details)` |
| `onSelect()` on an item | `onSelect(event, details)`; `event.preventDefault()` keeps the menu open |
| Nested `Menu.Root` with `Menu.TriggerItem` | `MenuSub` with `MenuSubTrigger` and `MenuSubContent` |
| `Menu.RadioItemGroup`, `onValueChange({ value })` | `MenuRadioGroup`, `onValueChange(value, details)` |
| `Menu.ItemGroup`, `Menu.ItemGroupLabel` | `MenuGroup`, `MenuGroupLabel` |
| `Menu.ContextTrigger` | `MenuContextTrigger` |
| `valueText` | `label` |
| `loopFocus` | `loop`, on by default |

## Dialog

**Changes without a type error**

- **Closing discards what was typed,** because the content leaves the page. See the shared list above.
- **`Dialog.CloseTrigger` with an `onClick` still closes at once.** To wait for a save, pass the work as `action` on `DialogClose`, which holds the dialog open while it runs and when it fails.
- A dialog that's open when the page loads moves focus to its first field. Ark leaves focus on the page.
- An overlay another script adds to `body` can't be used over a modal dialog. See *Open upstream reports* in [migrate-from-ark.md](migrate-from-ark.md#open-upstream-reports).

```tsx
// Ark UI
<Dialog.Root open={open} onOpenChange={({ open }) => setOpen(open)} closeOnEscape={!saving} closeOnInteractOutside={!saving} initialFocusEl={() => nameRef.current}>
  <Dialog.Trigger>Rename</Dialog.Trigger>
  <Portal>
    <Dialog.Backdrop className="backdrop" />
    <Dialog.Positioner>
      <Dialog.Content className="dialog">
        <Dialog.Title>Rename project</Dialog.Title>
        <input ref={nameRef} aria-label="Name" defaultValue="Kiln" />
        <Dialog.CloseTrigger>Cancel</Dialog.CloseTrigger>
      </Dialog.Content>
    </Dialog.Positioner>
  </Portal>
</Dialog.Root>

// UI SDK
<Dialog open={open} onOpenChange={setOpen} dismissible={!saving}>
  <DialogTrigger>Rename</DialogTrigger>
  <DialogBackdrop className="backdrop" />
  <DialogContent className="dialog" initialFocus={() => nameRef.current}>
    <DialogTitle>Rename project</DialogTitle>
    <input ref={nameRef} aria-label="Name" defaultValue="Kiln" />
    <DialogClose>Cancel</DialogClose>
  </DialogContent>
</Dialog>
```

| Ark UI | UI SDK |
|---|---|
| `closeOnEscape={false}` with `closeOnInteractOutside={false}` | `dismissible={false}` |
| Only `closeOnInteractOutside={false}` | `closeOnOutsidePress={false}` |
| Only `closeOnEscape={false}` | Call `details.cancel()` in `onOpenChange` when `details.reason` is `"escape-key"` |
| `onEscapeKeyDown`, `onInteractOutside` | `details.reason` in `onOpenChange`, or `onDismissAttempt` while `dismissible` is `false` |
| `initialFocusEl`, `finalFocusEl` | `initialFocus`, `finalFocus` on the content |
| `role="alertdialog"` | The Alert Dialog part |
| `trapFocus` without `modal` | `modal="trap-focus"` |
| `Dialog.Positioner` that scrolls | `DialogViewport` |

`Dialog.Positioner` usually placed the dialog. Place the content itself, as in the [Dialog](dialog.md#style) styles.

## Drawer

**Changes without a type error**

- **Remove the transform.** Ark's content reads `--drawer-translate-x` and `--drawer-translate-y` in your CSS. UI SDK moves it on its own, so leftover rules fight it.
- **A drawer beside the page stays open.** With `modal={false}`, a press on the page closes Ark's drawer and leaves UI SDK's open. Close it yourself if it should still go.
- **Give the sheet a height near the full screen** when the last snap point is `1`, such as `height: calc(100dvh - 3rem)`. It can't grow past its CSS size, so a short one opens at its last point at once.
- A quick drag down from a middle snap point goes to the next point. In Ark it closed the drawer.
- Focus starts on the first control, which is `DrawerHandle` when there is one. Ark starts on the close button. Set `initialFocus` to choose.
- `DrawerHandle` is a button that also answers the keyboard, so it adds a Tab stop and needs an `aria-label`.

```tsx
// Ark UI
<Drawer.Root snapPoints={[0.5, 1]} onSnapPointChange={({ snapPoint }) => setPoint(snapPoint)}>
  <Drawer.Trigger>Filters</Drawer.Trigger>
  <Portal>
    <Drawer.Backdrop className="backdrop" />
    <Drawer.Positioner>
      <Drawer.Content className="ark-sheet">
        <Drawer.Grabber><Drawer.GrabberIndicator /></Drawer.Grabber>
        <Drawer.Title>Filters</Drawer.Title>
        <Drawer.CloseTrigger>Done</Drawer.CloseTrigger>
      </Drawer.Content>
    </Drawer.Positioner>
  </Portal>
</Drawer.Root>

// UI SDK
<Drawer snapPoints={[0.5, 1]} onSnapPointChange={setPoint}>
  <DrawerTrigger>Filters</DrawerTrigger>
  <DrawerBackdrop className="backdrop" />
  <DrawerContent className="sheet">
    <DrawerHandle aria-label="Resize filters" />
    <DrawerTitle>Filters</DrawerTitle>
    <DrawerClose>Done</DrawerClose>
  </DrawerContent>
</Drawer>
```

| Ark UI | UI SDK |
|---|---|
| `swipeDirection` | `side`: the edge it comes from |
| `Drawer.Grabber`, `Drawer.GrabberIndicator` | `DrawerHandle`, or a plain bar when there is one resting point |
| `closeOnInteractOutside` | `closeOnOutsidePress` |

The dialog rows above apply too.

## Date Picker

**Changes without a type error**

- **The form submits an ISO date, not the text on screen.** Change the code that reads it in the same pull request:

  | Date Picker | Ark UI submits | UI SDK submits |
  |---|---|---|
  | One date, `en-US` | `due=10/16/2026` | `due=2026-10-16` |
  | The same date, `de-DE` | `due=16.10.2026` | `due=2026-10-16` |
  | A range | the `name` on each input | `startName` and `endName` on the root |

- **A wrong date stops the form.** Ark clears or reinterprets text it can't read, and moves a date outside `min` and `max` to the nearer one. UI SDK keeps the text, marks it invalid and refuses to submit. Add a `FieldError` so the user sees why.
- **Ark can have saved ranges backwards.** It swaps a range typed backwards on Enter, but submits it as typed after Tab. UI SDK refuses such a range, so swap the saved ones first.
- **A half-filled optional range can submit both ends empty,** though the page still shows the date. Ark submits the end that is filled. Keep `required`, or use two Date Inputs, as in [Date Picker](date-picker.md).
- **Enter submits the form** after it takes the typed date. In Ark, Enter only takes the date.
- Reset goes back to `defaultValue`. Ark keeps the date that is there.
- After a pick, focus goes to the calendar button. In Ark it goes to the input.

```tsx
// Ark UI
<DatePicker.Root locale="en-GB" defaultValue={[parseDate("2026-10-16")]} min={parseDate("2026-01-01")} onValueChange={({ value }) => setDue(value[0]?.toString() ?? null)}>
  <DatePicker.Label>Due date</DatePicker.Label>
  <DatePicker.Control>
    <DatePicker.Input name="due" />
    <DatePicker.Trigger>Calendar</DatePicker.Trigger>
  </DatePicker.Control>
  <Portal>
    <DatePicker.Positioner>
      <DatePicker.Content>{calendar}</DatePicker.Content>
    </DatePicker.Positioner>
  </Portal>
</DatePicker.Root>

// UI SDK
<Field name="due">
  <FieldLabel>Due date</FieldLabel>
  <DatePicker locale="en-GB" defaultValue="2026-10-16" min="2026-01-01" onValueChange={(value) => setDue(typeof value === "string" ? value : null)}>
    <DatePickerInput />
    <DatePickerTrigger>Choose date</DatePickerTrigger>
    <DatePickerHint />
    <DatePickerContent />
  </DatePicker>
  <FieldError />
</Field>
```

`calendar` stands for Ark's views and tables. An empty `DatePickerContent` draws a month of days in their place.

| Ark UI | UI SDK |
|---|---|
| `value` as an array of `DateValue` | One ISO string or `null`; a range is two strings or `null`. The callback is typed for both, so narrow it as above |
| `min`, `max` as `DateValue` | ISO strings |
| `selectionMode="range"`, `Input index={1}` | `mode="range"`, `DatePickerInput end` |
| `selectionMode="multiple"` | No match in Date Picker |
| `isDateUnavailable(date, locale)` | `unavailable`: ISO dates, ranges, weekdays or a function |
| `numOfMonths` | `months`, with one `CalendarGrid` for each |
| `startOfWeek` | `weekStartsOn` |
| `DatePicker.PresetTrigger` | `DatePickerPreset`, with dates you work out yourself |
| `DatePicker.ClearTrigger` | `DatePickerClear` |
| `Table`, `TableCell`, `TableCellTrigger` | `CalendarGrid`, `CalendarWeeks`, `CalendarDay` |
| Month and year views | `CalendarMonthSelect` and `CalendarYearSelect` in the header |
