# Slider

Pass a number for one thumb and an array for a range. Callbacks return the shape you passed, so `[40]` reports `[41]` and `40` reports `41`. In a shadcn project, always pass an array: its `Slider` draws one thumb per entry, and two for a plain number.

## Example · a price range in a form

```tsx
import { Field, FieldLabel } from "@ui-sdk/react/field"
import { Slider, SliderControl, SliderIndicator, SliderThumb, SliderTrack, SliderValue } from "@ui-sdk/react/slider"

export function PriceFilter() {
  return <Field>
    <Slider name="price" defaultValue={[200, 800]} max={1000} step={10}>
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
}
```

Give each thumb of a range its `index` and `aria-label`; the `FieldLabel` then names the group. With one thumb, `FieldLabel` names the thumb itself. Without a `Field`, put `aria-label` on the thumb.

## Values and forms

- `onValueChange` runs through a drag. `onValueCommit` runs once when the drag ends or the key comes up, and only if the value changed. Save or fetch on commit.
- One thumb submits `volume=40`. A range submits a single `price=200/800`, so split it on the server.
- `disabled` leaves the value out of the form. `readOnly` still submits it. To show a disabled slider and still send its value, add a hidden input with the same `name`.
- Reset returns to `defaultValue`. A controlled slider needs `defaultValue` beside `value`, or reset leaves it where it is; with both, `onValueChange` runs with the reason `reset`.
- `format` takes `Intl.NumberFormat` options or a function of one value. It sets the text in `SliderValue` and what a screen reader hears.
- Pass `locale` when the value shows separators, a currency or a percent for readers outside English. The server otherwise writes the English format until the page is interactive.

## Style

The parts ship without a size. Give the track its thickness and the thumb its width and height. A hidden range input inside the thumb takes focus, so draw the ring with `:has(:focus-visible)` on the thumb. The thumb's center meets the ends of the track by default, so half of it hangs over; `thumbAlignment="edge"` keeps it inside.

Under a content security policy without `unsafe-inline` styles, the slider also needs `style-src-attr 'unsafe-inline'` to sit correctly before hydration.

## Check

Press Right, Up, Page Up, Home and End: Up raises a horizontal slider too. Submit, reset and submit again. Repeat with `disabled` and confirm the field is absent.
