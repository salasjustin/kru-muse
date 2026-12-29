# Combobox

A text field that filters a list and keeps one choice from it, or several. The value is the chosen item, never the typed text. For free text with suggestions, use Autocomplete.

## Example · a country in a form

```tsx
import { Combobox, ComboboxContent, ComboboxEmpty, ComboboxInput, ComboboxItem, ComboboxItemIndicator, ComboboxList, ComboboxTrigger } from "@ui-sdk/react/combobox"
import { Field, FieldError, FieldLabel } from "@ui-sdk/react/field"
import { CheckIcon, ChevronDownIcon } from "lucide-react" // or the project's own icon library

const countries = [
  { value: "fr", label: "France" },
  { value: "de", label: "Germany" },
  { value: "jp", label: "Japan" },
]
const countryName = (value: string) => countries.find((country) => country.value === value)?.label ?? value

export function CountryField({ country }: { country: string | null }) {
  return <Field name="country">
    <FieldLabel>Country</FieldLabel>
    <Combobox itemToLabel={countryName} defaultValue={country} autoHighlight required>
      <ComboboxInput placeholder="Search countries" />
      <ComboboxTrigger aria-label="Show countries"><ChevronDownIcon aria-hidden="true" /></ComboboxTrigger>
      <ComboboxContent>
        <ComboboxEmpty>No country found</ComboboxEmpty>
        <ComboboxList>
          {countries.map((item) => <ComboboxItem key={item.value} value={item.value} label={item.label}>
            {item.label} <ComboboxItemIndicator><CheckIcon aria-hidden="true" /></ComboboxItemIndicator>
          </ComboboxItem>)}
        </ComboboxList>
      </ComboboxContent>
    </Combobox>
    <FieldError />
  </Field>
}
```

`itemToLabel` turns the saved value into the text in the field. Without it, the server's HTML shows `fr`. `autoHighlight` lets Enter take the first match.

## Values and forms

- **Typed text isn't a choice.** Type "France" in full, press Tab or the submit button, and the field goes back to the last choice, or empties when there was none. `required` stops the empty form with a message, but nothing marks the old choice coming back. For a short list, use Select.
- **Emptying the text clears the value at once.** `onValueChange` reports `null` before the user has picked anything else, so save when the form is submitted, not from that callback.
- **A saved value that left the list still counts.** It shows as raw text, `required` accepts it and the form submits it. On a required field, pass `null` instead so the user chooses again. On an optional one, keep it: `null` submits an empty value and erases what was saved.
- **A new `defaultValue` is ignored after the first render.** Give the form `key={record.id}` when it shows another record.
- An empty optional field submits `country=`. With `multiple`, every choice is its own entry. With no choices the field is missing from the form data, so read that as an empty list.

## Results from a server

- **Use `useAsyncOptions`** from `@ui-sdk/react/async-options`, with `{ immediate: true }` so the list loads before the first letter. It waits for a pause in typing and drops answers that arrive late. Draw its `items`, pass its `status` and `filter={false}`, and send `onQueryChange` to its `setQuery`. Use whole objects as the values, with `itemToValue`, `itemToLabel` and `isItemEqualToValue`, so the chosen label survives when the item leaves the results.
- **Leave out `autoHighlight` here.** Until new results arrive, Enter would take the first of the old ones.
- **Say when a search fails.** A plain `ComboboxEmpty` also shows after a failed search, and before the first one without `immediate`, so the user reads that the record doesn't exist. Put these two in the content, before the list, with `status` from the hook:

```jsx
<ComboboxStatus>
  {({ count }) => status === "error" ? "Couldn't load people. Change the text to try again."
    : status === "loading" ? "Searching…"
    : count > 0 && `${count} found`}
</ComboboxStatus>
<ComboboxEmpty>{({ empty }) => empty && status === "idle" && "No one found"}</ComboboxEmpty>
```

A `ComboboxStatus` replaces the number of results that screen readers hear by default, so it has to say it too.

## Style

Give the content `width: var(--anchor-width)`, `max-height: var(--available-height)` and `overflow-y: auto`. Style `data-highlighted` and `data-selected` on the items. Focus stays in the input while the arrows move, so `:focus` never reaches an item.

## Check

Type part of a label, press Enter, then submit: the form data has the value, not the label. Type a whole label and press Tab, then submit: an empty required field refuses, and a filled one still has its old choice. Type text with no match: the empty message shows. Press Escape: the last choice comes back. Reset. For server results, answer two searches in the wrong order: the list follows the last one typed. Then make a search fail: the list says so, and doesn't say that nothing was found.
