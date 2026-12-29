# File Input

A button and drop area over one native file input. A file that breaks a rule never joins the value or the form; the user only learns why if you show it.

## Example · up to three photos

```tsx
import { Field, FieldError, FieldLabel } from "@ui-sdk/react/field"
import { FileInput, FileInputDropzone, FileInputItem, FileInputItemRemove, FileInputList, FileInputTrigger, formatFileSize } from "@ui-sdk/react/file-input"
import { XIcon } from "lucide-react" // or the project's own icon library
import { useState } from "react"

const why: Record<string, string> = {
  "file-type": "isn't an image",
  "file-too-large": "is over 5 MB",
  "too-many-files": "is over the limit of 3 photos",
}

export function PhotoField() {
  const [problems, setProblems] = useState<string[]>([])
  return <Field name="photos">
    <FieldLabel>Photos</FieldLabel>
    <FileInput
      multiple accept="image/*" maxFiles={3} maxSize={5_000_000}
      onValueChange={() => setProblems([])}
      onReject={(rejected) => setProblems(rejected.map(({ file, reasons }) => `${file.name} ${reasons.map((reason) => why[reason] ?? "can't be added").join(" and ")}.`))}
    >
      <FileInputDropzone>
        <p>Drop photos here</p>
        <FileInputTrigger>Choose photos</FileInputTrigger>
      </FileInputDropzone>
      <FileInputList aria-label="Chosen photos">
        <FileInputItem>
          {({ file }) => <>
            <span>{file.name}</span>
            <span>{formatFileSize(file.size)}</span>
            <FileInputItemRemove><XIcon aria-hidden="true" /></FileInputItemRemove>
          </>}
        </FileInputItem>
      </FileInputList>
    </FileInput>
    {problems.length > 0 && <div role="alert"><ul>{problems.map((problem, i) => <li key={i}>{problem}</li>)}</ul></div>}
    <FieldError />
  </Field>
}
```

`FileInputList` repeats the one `FileInputItem` inside it, so the children function goes on the item. When one pick has both good and bad files, `onValueChange` runs before `onReject`, so clearing the messages in `onValueChange` keeps the new ones.

Only the trigger and the label open the picker. A click on the rest of the drop area does nothing, so keep a trigger inside it.

## Values and forms

- With `multiple`, each pick adds to the list, and picking the same file again adds it twice. To refuse duplicates, compare in `validate` with the files already in the list (your state, or `getValue()` on a controller) and with its `accepted`, the files taken so far from the same pick. Without `multiple`, a new file replaces the old one.
- Over `maxFiles`, the first files that fit are kept and the rest are rejected.
- A native form needs `encType="multipart/form-data"`; without it, only the file names are sent.
- An empty field still submits one file with no name and size 0. Skip it on the server, and check type and size there too.
- `disabled` leaves the files out. Reset returns to `defaultValue`. When the list was already empty it runs no callback, so clear your own messages in the form's `onReset`. A `<form action={fn}>` runs `onReset` after every send, a refused one too: there, clear them when you clear the form.

## Style

The parts ship without a look. `data-dragging` marks the drop area while files are over it, with `data-drag-accept` or `data-drag-reject` beside it. On a page that isn't in English, set `aria-label` on the remove button (`Remove <file name>` by default), `announcement` on `FileInput`, and the page's locale as the second argument of `formatFileSize`.

## Check

Pick two good files, then a wrong type and one that's too large: the form still holds the first two, and the page says why the others were left out. Tab from the trigger: the list is one stop. Arrow keys move through it and Delete removes the current file. Drop a file on the area. Submit, reset and submit again.
