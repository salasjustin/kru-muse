# Tabs

A tab switches the panel in place. If selection would trigger expensive work, make activation manual and start the work on selection. A focus handler would fetch every panel a keyboard user passes. For a route, let the URL own selection and check Back.

## Example · manual report selection

Use stable values for each pair. Give the list a name. Specify an initial value when rendering panels before the list on the server: the first enabled tab is unknown there, so no panel reaches the HTML.

```tsx
import { Tabs, TabsList, TabsPanel, TabsTab } from "@ui-sdk/react/tabs"

export function Reports() {
  return <Tabs defaultValue="week" activation="manual">
    <TabsList aria-label="Report period">
      <TabsTab value="week">Week</TabsTab>
      <TabsTab value="year">Year</TabsTab>
    </TabsList>
    <TabsPanel value="week">Weekly totals</TabsPanel>
    <TabsPanel value="year">Annual totals</TabsPanel>
  </Tabs>
}
```

A literal `defaultValue` narrows the value type to that literal. When `onValueChange` compares against another tab, write `<Tabs<string> …>` or your own union.

## What the defaults do

- With no `defaultValue`, the first enabled tab starts selected and `onValueChange` stays silent about it. To start with nothing selected, control the tabs with `value={null}`; `defaultValue={null}` still selects the first.
- A panel unmounts when its tab loses selection, and an unsaved field in it is lost. Put `keepMounted` on a panel that holds a draft.
- A disabled tab gets `aria-disabled` and stays reachable with the arrows. Enter and a click on it leave the selection alone.

## Check focus and selection independently

Focus Week and press Right. Year receives focus while Week stays selected and Weekly totals stays visible. Enter selects Year. Follow `aria-controls` from the selected tab to the visible panel and check its content. Set `orientation="vertical"` on `Tabs` and repeat with Down.

To test cancellation here, refuse the first attempt to select Year. Week stays selected, and the next Enter selects Year.
