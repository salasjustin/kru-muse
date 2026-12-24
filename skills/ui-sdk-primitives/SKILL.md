---
name: ui-sdk-primitives
description: "Use when binding @ui-sdk/core primitives to a framework, replacing a slot or diagnosing lost keyboard behavior in a Vercel Labs UI SDK wrapper. Use ui-sdk for ready-made components."
user-invocable: false
---

Reproduced on **`@ui-sdk/core@0.1.0-beta.26`** (npm `latest`, 2026-12-24) with `@ui-sdk/react@0.1.0-beta.26` and `react@19.3.1`. Re-verify after a beta or minor bump.

## Keep one owner for the interaction

Run the same keyboard sequence on the stock part and the wrapper. If only the wrapper fails, trace the slot identity, event handlers and ref to the rendered element. A second selection state in the wrapper lets the label change while the panel and keyboard focus follow the original instance.

Use the adapter's generated parts for naming and markup. Replace only the slot that needs its own logic. For missing behavior, first describe the state owner, events, focus destination and teardown. Search the installed `@ui-sdk/core` `docs/core.md` (~809 KB — read by heading instead of loading it whole) before defining a new primitive.

## Example · add a default title without losing disabled behavior

The React [custom part](https://ui-sdk.dev/docs/react/custom-parts) below finds the instance shared by the generated root. Pass `value` and `disabled` to the tab slot, and pass `StateOf<typeof tabs, "tab">` to `PartProps` so state-function `className`, `style`, `children` and `render` props stay typed. Give the element the caller's props, including an override for the title. `usePart` already combines caller and slot handlers. If the wrapper adds a handler, `mergeProps(wrapperProps, props)` runs the caller first and skips the wrapper handler when the caller prevents the default.

```tsx
"use client"
import type { StateOf } from "@ui-sdk/core"
import { tabs } from "@ui-sdk/core/tabs"
import { createParts, usePart, type PartProps } from "@ui-sdk/react/primitive"

export const { Root: Periods, List: PeriodList, Panel: PeriodReport } =
  createParts(tabs, { root: "div", list: "div", panel: "div" })

type PeriodProps = { value: string, disabled?: boolean } &
  Omit<PartProps<"button", StateOf<typeof tabs, "tab">>, "value" | "disabled">

export function Period({ value, disabled = false, ...props }: PeriodProps) {
  return usePart(tabs, "tab", { value, disabled },
    { title: "Show report for " + value, ...props }, "button")
}
```

Substitute these four exports for the root, list, tab and panel in the [report example](../ui-sdk/references/tabs.md). Set `orientation="vertical"` on the root and insert a disabled Month between Week and Year with its matching panel. Down focuses Month. Enter there leaves Week selected. Down again and Enter selects Year. Check that Month has `aria-disabled="true"` and no native `disabled` attribute. A natively disabled button cannot take focus, so the arrow key can leave focus stuck on Week. Check the [adapter contract](https://ui-sdk.dev/docs/react/components/tabs) again if the installed version changes.
