# Dialog

A focused task over the page. For a yes-or-no question that needs an answer, use Alert Dialog. For a panel that slides in and can be dragged away, use Drawer.

## Example · rename, and keep the dialog open until it's saved

```tsx
import { Dialog, DialogBackdrop, DialogClose, DialogContent, DialogTitle, DialogTrigger } from "@ui-sdk/react/dialog"
import { Field, FieldError, FieldLabel } from "@ui-sdk/react/field"
import { Input } from "@ui-sdk/react/input"
import { useState, type FormEvent } from "react"

export function RenameProject({ name, onRename }: { name: string; onRename: (name: string) => Promise<void> }) {
  const [open, setOpen] = useState(false)
  const [saving, setSaving] = useState(false)
  const [failed, setFailed] = useState(false)

  async function save(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    if (saving) return
    const next = String(new FormData(event.currentTarget).get("name"))
    setSaving(true)
    setFailed(false)
    try {
      await onRename(next)
      setOpen(false)
    } catch {
      setFailed(true)
    } finally {
      setSaving(false)
    }
  }

  return <Dialog
    open={open}
    onOpenChange={(next) => {
      setOpen(next)
      setFailed(false)
    }}
    dismissible={!saving}
  >
    <DialogTrigger>Rename</DialogTrigger>
    <DialogBackdrop className="backdrop" />
    <DialogContent className="dialog">
      <DialogTitle>Rename project</DialogTitle>
      <form onSubmit={save}>
        <Field name="name">
          <FieldLabel>Name (required)</FieldLabel>
          <Input defaultValue={name} required readOnly={saving} />
          <FieldError />
        </Field>
        <div style={{ marginTop: 16, textAlign: "end" }}>
          <DialogClose disabled={saving}>Cancel</DialogClose>
          <button type="submit" aria-disabled={saving} aria-describedby={failed ? "rename-failed" : undefined} style={{ display: "inline-grid" }}>
            <span style={{ gridArea: "1 / 1", visibility: saving ? "hidden" : "visible" }}>Save</span>
            <span style={{ gridArea: "1 / 1", visibility: saving ? "visible" : "hidden" }}>Saving…</span>
          </button>
          {failed && <p id="rename-failed" role="alert">Couldn't rename the project. Try again.</p>}
        </div>
      </form>
    </DialogContent>
  </Dialog>
}
```

To open it from a menu item, move `open` to the parent and leave out `DialogTrigger`. When one dialog serves several records, give it `key={record.id}`. Keep it outside any other form: submitting it also runs the outer form's `onSubmit`, even though the browser draws it elsewhere.

## Closing and what the user typed

- **Closing throws away what was typed.** The content leaves the page, so the next open starts from `defaultValue`. That suits a one-field form. For a longer one, set `dismissible={false}` once something has changed and ask in `onDismissAttempt`: Escape, a press outside and Android's back button then keep it open, while `DialogClose` still closes it. Notice the change with the form's `onInput`, because `onChange` misses a choice in a Select, Combobox or Date Picker.
- **`keepMounted` on `DialogContent` keeps the text between opens.** Without the `key` above, it also carries one record's text into the next record's dialog.
- **Every open and close goes through `onOpenChange`,** except your own `setOpen`. To stop one, call `details.cancel()` and leave `open` as it was.
- **For a single button with no form,** `DialogClose action={fn}` holds the dialog open while `fn` runs and closes it when the promise resolves. A failure only sets the button's `error` state, so call `reportError` and throw again inside `fn`, and show a message under the button when `error` is set.
- **A script that adds its own overlay to the page,** such as a card check or bank login, can't be used over an open modal dialog. Close the dialog before the script starts and open it again after. Use `keepMounted` to keep the form's text.

## Style

```css
.dialog {
  position: fixed;
  inset: 15dvh 0 auto;
  margin: 0 auto;
  width: min(28rem, calc(100vw - 2rem));
  height: fit-content;
  max-height: calc(85dvh - 1rem);
  overflow-y: auto;
}
.backdrop { position: fixed; inset: 0; background: rgb(0 0 0 / 0.4); }
```

For a fade, transition `opacity` and set the starting value on `[data-starting-style]` and `[data-ending-style]`. `--dialog-stack` counts the dialogs open above this one.

## Check

Open it with the keyboard: focus lands on the first field, Tab stays inside, and Escape returns focus to the button. Make the save fail: the dialog stays open with the typed text and the message. While it saves, Escape and a press outside do nothing. Save twice quickly: one request. Open it in a short window: the buttons can still be reached.
