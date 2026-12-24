# Password Input

One native password input with a button that shows and hides it. The password goes back to hidden on submit, reset and leaving the page, so the browser can offer to save it.

## Example · a sign-in password

```tsx
import { Field, FieldError, FieldLabel } from "@ui-sdk/react/field"
import { PasswordInput, PasswordInputControl, PasswordInputToggle } from "@ui-sdk/react/password-input"

export function SignInPassword() {
  return <Field name="password">
    <FieldLabel>Password</FieldLabel>
    <PasswordInput required autoComplete="current-password">
      <PasswordInputControl />
      <PasswordInputToggle aria-label="Show password">Show</PasswordInputToggle>
    </PasswordInput>
    <FieldError />
  </Field>
}
```

Keep the word and the `aria-label` the same in both states: `aria-pressed` says whether the password is shown, and a button named "Show password" that reads "Hide" doesn't answer to "click Hide" in voice control. Style the pressed state so it can be seen. An icon can change instead, with the children function's `visible`.

`autoComplete` is `"current-password"` unless you set it. On sign-up, reset and change-password forms, set `"new-password"` on the new password and on its confirmation, or the browser fills in the old one.

## Values and forms

- `name`, `required`, `disabled`, `readOnly`, `value` and `defaultValue` go on `PasswordInput`. Its `Field` can carry `name` and `disabled` instead, and ignores the other four. `id`, `placeholder` and `aria-label` go on `PasswordInputControl`.
- `disabled` leaves the value out of the form and stops the toggle. `readOnly` submits it, and the toggle still works.
- A controlled `visible` that ignores `onVisibleChange` stays shown after a submit. The field is still a password field while the browser reads the form.

## Style

Put the border and focus ring on the root with `:has(input:focus-visible)`, because the input and the toggle sit side by side inside it. The toggle is a Tab stop, so it needs a focus style of its own. `data-visible` and `data-capslock` mark every part.

## Check

Type a password and click the toggle: focus and the caret stay in the input. Tab to the toggle and press Space: the password shows and focus stays on the toggle. Show it and submit: the form holds the value and the input is hidden again. Reset: the field returns to its default value, hidden.
