<!-- the non-credential autofill line in *Autocomplete and input types* is technique adapted from `vercel-labs/web-interface-guidelines` (main, sha 434b7f91364665f2f733b310ec54809bf8f37937) → `README.md`, MIT © 2025 Vercel Labs. -->
# Forms

Labels, error wiring, autocomplete, input types and submit behavior. The behavior rules live in `skills/ui-patterns/reference/forms-and-mutations.md`; this file keeps what that one lacks.

## Labels

Every control needs a programmatic label: `<label for>` pointing at the input's `id`, or a wrapping `<label>`. A placeholder disappears the moment the user types, so it never stands in for a label.

```html
<!-- Good: explicit association -->
<label for="email">Email</label>
<input id="email" type="email" autocomplete="email" />

<!-- Good: wrapping label, so label and control share one hit target -->
<label>
  <input type="checkbox" /> Send me updates
</label>
```

Clicking "Send me updates" toggles the checkbox, with no dead zone between them. Mark required fields with native `required` plus a visible indicator explained once per form ("* required").

## Error messaging

Submit with the last field invalid and focus it. Check the focused and unfocused states. Keep the error text visible and preserve the invalid border when the focus rule takes effect. Use the error ring token where available and retain a distinct focus outline. In forced colors, check that the outline still shows. With a sticky action row or the phone keyboard open, scroll the field and its whole message into view.

When validation runs, where focus goes, and where the error sits are `ui-patterns` rules: `skills/ui-patterns/reference/forms-and-mutations.md` → *A form's first validation pass is its submit; the correction pass is on change*, *A failed submit moves focus to the first invalid field*, *A field reads label, hint, control, error*, *An error sits closer to what caused it than to anything else* and *A field's error is the predicate its label completes*. The ARIA wiring this audit checks:

```html
<label for="email">Email</label>
<input
  id="email"
  type="email"
  autocomplete="email"
  aria-invalid="true"
  aria-describedby="email-error"
/>
<p id="email-error">include an @</p>
```

- `aria-invalid="true"` on the failing field, removed once fixed.
- `aria-describedby` links the field to its inline error so screen readers announce it with the field. A hint is tied the same way (`ui-patterns` → *An explanation goes on screen; `aria-describedby` points the control at it*).
- An error is text, never a red border alone, which is a color-only cue (1.4.1). The words are the cue, so the message passes with no icon, and adding one is never the fix (`ui-patterns` → *An error message on a form takes no icon*).
- Put `novalidate` on the `<form>` when you render your own errors. Otherwise native validation blocks the submit event before they run.
- Accept free text and validate after. Never reject or strip keystrokes as the user types. A display mask that keeps the typed value (a thousands separator) is `ui-patterns`' (*A money field formats as it is typed*). Trim values before validating, because autocomplete and text expansion add trailing spaces.

## Autocomplete and input types

A valid `autocomplete` token on fields about the user is a WCAG requirement (1.3.5). Pair it with a descriptive `name` attribute, a real `<form>` and no fake inputs, so password managers and 2FA autofill work. The common tokens:

| Field | `autocomplete` |
| --- | --- |
| Name | `name` (or `given-name` / `family-name`) |
| Email | `email` |
| Phone | `tel` |
| Address | `street-address`, `address-line1`, `postal-code`, `country` |
| Card | `cc-number`, `cc-exp`, `cc-csc`, `cc-name` |
| Login | `username`, `current-password` |
| Signup / reset | `username`, `new-password` |
| 2FA code | `one-time-code` |

Prefix with a section where relevant: `autocomplete="shipping street-address"`.

Correct `type` and `inputmode` pick the right mobile keyboard:

| Input | Use |
| --- | --- |
| Email, URL, phone | `type="email"`, `type="url"`, `type="tel"` |
| OTP / PIN / card number | `type="text" inputmode="numeric"` (keeps text semantics, no spinner) |
| Money, decimals | `type="text" inputmode="decimal"` |
| True numeric quantity | `type="number"` |

Disable spellcheck on emails, codes and usernames: `spellcheck="false"`.

Keep password managers off fields that aren't credentials. A search box, filter or promo-code field never takes a `name` or `id` like `password`, and sets the `autocomplete` token it is, or `off`, so no fill overlay covers it. A recommendation, not a criterion.

Never block paste (no `onPaste` that prevents default, no `autocomplete="off"` on passwords): users paste passwords and one-time codes. A password or code field that blocks paste fails 3.3.8 Accessible Authentication (Minimum); elsewhere it is a recommendation.

## Submit behavior

- Keep submit enabled until the request starts. A pending control is held with `aria-disabled`, never native `disabled`, and its label stays beside the spinner: `ui-patterns` → `reference/forms-and-mutations.md` → *The control that caused the mutation reports its outcome*.
- Announce results through a live region that is rendered while empty: *A live region stays rendered while it is empty* in the same file ([screen-readers.md](screen-readers.md) for the choice of mechanism). On failure, focus the first invalid field, which is itself the announcement. Where the first error is reported at the button, focus stays there (`ui-patterns` → *An error sits closer to what caused it than to anything else*) and a live region, or an inserted `role="alert"` you have tested, announces it. Reserve `role="alert"` for form-level errors not tied to a field.
- Warn on unsaved changes before navigation. A re-render or hydration must never reset a field's typed value or move focus out of it.
