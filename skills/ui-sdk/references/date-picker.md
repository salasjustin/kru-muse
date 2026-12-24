# Date Picker

A date the user types or picks from a calendar, or a range of two. It takes and submits ISO strings, such as `2026-11-02`. For typing alone, use [Date Input](date-input.md).

## Example · a due date

```tsx
import { DatePicker, DatePickerContent, DatePickerHint, DatePickerInput, DatePickerTrigger } from "@ui-sdk/react/date-picker"
import { Field, FieldError, FieldLabel } from "@ui-sdk/react/field"

export function DueDateField({ due, locale }: { due: string | null; locale: string }) {
  return <Field name="due">
    <FieldLabel>Due date</FieldLabel>
    <DatePicker locale={locale} defaultValue={due} min="2000-01-01" required>
      <DatePickerInput />
      <DatePickerTrigger>Choose date</DatePickerTrigger>
      <DatePickerHint />
      <DatePickerContent />
    </DatePicker>
    <FieldError />
  </Field>
}
```

An empty `DatePickerContent` draws the calendar. `DatePickerHint` shows the order to type in, such as `DD/MM/YYYY`: keep it, because `2/11` is February 11 in `en-US` and 2 November in `en-GB`. Pass the locale the server rendered the page with, or the server's HTML shows the English format until the page hydrates.

## Example · a stay, from and to

```tsx
import { DatePicker, DatePickerContent, DatePickerHint, DatePickerInput, DatePickerTrigger } from "@ui-sdk/react/date-picker"
import { Field, FieldError } from "@ui-sdk/react/field"

export function StayField({ locale }: { locale: string }) {
  return <fieldset>
    <legend>Stay</legend>
    <Field>
      <DatePicker mode="range" startName="from" endName="to" locale={locale} min="2000-01-01" required>
        <DatePickerInput aria-label="From" />
        <DatePickerInput end aria-label="To" />
        <DatePickerTrigger>Choose date</DatePickerTrigger>
        <DatePickerHint />
        <DatePickerContent />
      </DatePicker>
      <FieldError />
    </Field>
  </fieldset>
}
```

Keep `required` on a range. An optional one lets a half-filled range through: `from` alone submits with an empty `to`, and `to` alone submits both empty, though the page still shows the date. For an optional range, use two [Date Inputs](date-input.md#example--a-stay-from-and-to) without `required`: each submits what it shows. Then check on the server that both dates came or neither did.

## Values and forms

- **Save when the form is submitted, not from `onValueChange`.** It doesn't run for text that isn't an allowed date, so your state keeps the old date while the field shows the new text. A range also reports one day twice, such as `["2026-10-12", "2026-10-12"]`, on the way to the real one.
- **Text that isn't an allowed date stays in the field and stops the form.** `31/04/2026`, `hello` and a date outside `min` and `max` all give "Enter a valid date.", so write the limits near the field.
- **A missing or short year is filled in.** `2/11` becomes this year, `26` is 2026, `49` is 1949 and `99` is 1999. The field shows the full date once the user leaves it. Give every date a `min`, or `0026-11-02` passes.
- **Pass a date, not a timestamp.** `2026-11-02T00:00:00Z` shows as an empty field, submits an empty string and logs nothing.
- Emptying the field gives `null`. A form reset goes back to `defaultValue`.
- **A new `defaultValue` is ignored after the first render.** Give the form `key={record.id}` when it shows another record.

## Style

To style the days or change the header, write the calendar parts inside `DatePickerContent`: `CalendarPrevious`, `CalendarHeading`, `CalendarNext` and `CalendarGrid`, all exported from the same path. Style `data-selected`, `data-today`, `data-disabled` and, in a range, `data-range-middle` on the days, and `data-invalid` on the `Field`. The calendar's button names are in English; pass `aria-label` for another language.

## Check

Type a date in the hint's order and press Enter: the form data has the ISO date. Type `31/04/2026` and submit: the form refuses. Open the calendar, choose a day with the arrow keys and Enter: focus returns to the calendar button. Submit it empty. For a range, fill one end only and submit, then type the end before the start: both refuse. Repeat in a second locale.
