# Select

One choice, or several, from a list the user opens. For a list long enough to search, use Combobox. For actions, use Menu.

## Example · a plan in a form

```tsx
import { Field, FieldError, FieldLabel } from "@ui-sdk/react/field"
import { Select, SelectContent, SelectItem, SelectItemIndicator, SelectTrigger, SelectValue } from "@ui-sdk/react/select"
import { CheckIcon } from "lucide-react" // or the project's own icon library

const plans = [
  { value: "free", label: "Free" },
  { value: "pro", label: "Pro" },
  { value: "team", label: "Team", disabled: true },
]

export function PlanField({ plan }: { plan: string | null }) {
  return <Field name="plan">
    <FieldLabel>Plan</FieldLabel>
    <Select items={plans} defaultValue={plan} placeholder="Choose a plan" required>
      <SelectTrigger><SelectValue /></SelectTrigger>
      <SelectContent>
        {plans.map((item) => <SelectItem key={item.value} value={item.value} disabled={item.disabled}>
          {item.label} <SelectItemIndicator><CheckIcon aria-hidden="true" /></SelectItemIndicator>
        </SelectItem>)}
      </SelectContent>
    </Select>
    <FieldError />
  </Field>
}
```

Pass `items` as well as drawing them: the trigger takes its label from there before the list has opened. `name` sits on the `Field`.

## Values and forms

- **A saved value that left the list still counts.** The trigger shows the raw value, such as `legacy`, `required` accepts it, and the form submits it. On a required field, pass `null` instead so the user chooses again. On an optional one, `null` submits an empty value and erases what was saved: add the old value to the items, with a label and `disabled`. Check it again on the server.
- **A new `defaultValue` is ignored after the first render.** When the same form shows the next record, give it `key={record.id}`, or the select submits the old record's choice.
- **To let the user choose nothing,** add an item with `value: ""`, such as "No plan". It shows its label and submits `plan=`, and `required` refuses it. Without it, an optional select can't go back to empty.
- An empty optional select submits `plan=`. With `multiple`, every choice is its own entry under the same name, and none submits nothing.
- **A letter typed on the closed trigger picks at once,** so `onValueChange` can run without the list opening.
- A form reset goes back to `defaultValue`.

## Style

Size the content with `min-width: var(--anchor-width)` and `max-height: var(--available-height)`, and give it `overflow-y: auto`. Style `data-highlighted` for the item the keyboard or pointer is on, `data-selected` for the choice, `data-disabled`, and `data-placeholder` on the trigger while nothing is chosen.

## Check

Submit it empty: the message shows and focus moves to the trigger. Open it with Down, choose with Enter, and check that focus returns to the trigger. Go past the last item with Down: it wraps to the first and skips disabled ones. Press a button elsewhere on the page while the list is open: the list closes and the button doesn't run. Read the submitted value, then reset.
