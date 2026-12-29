# Move inputs from Ark UI

Password Input, Date Input, File Input and Image Cropper, compared on `@ark-ui/react@5.37.2` and `@ui-sdk/react@0.1.0-beta.26`. Read [migrate-from-ark.md](migrate-from-ark.md) first: its order of work and *What changes everywhere* apply to these parts too. Ark's `translations` prop has no single replacement: see *Write the text for the page's language* in [SKILL.md](../SKILL.md).

Both libraries put every input in the server's HTML, with its starting value if it has one. The cropper shows the photo there, and UI SDK keeps its selection, handles and buttons hidden or disabled until the photo loads.

## Password Input

```tsx
// Ark UI
<PasswordInput.Root name="password" autoComplete="new-password" required>
  <PasswordInput.Label>New password</PasswordInput.Label>
  <PasswordInput.Control>
    <PasswordInput.Input />
    <PasswordInput.VisibilityTrigger>
      <PasswordInput.Indicator fallback="Show">Hide</PasswordInput.Indicator>
    </PasswordInput.VisibilityTrigger>
  </PasswordInput.Control>
</PasswordInput.Root>

// UI SDK
<Field>
  <FieldLabel>New password</FieldLabel>
  <PasswordInput name="password" autoComplete="new-password" required>
    <PasswordInputControl />
    <PasswordInputToggle aria-label="Show password">Show</PasswordInputToggle>
  </PasswordInput>
</Field>
```

| Ark UI | UI SDK |
|---|---|
| `value`, `defaultValue`, `onChange` on `PasswordInput.Input` | `value`, `defaultValue`, `onValueChange` on `PasswordInput` |
| `onVisibilityChange({ visible })` | `onVisibleChange(visible, details)` |
| `PasswordInput.Indicator` with `fallback` | The constant word `Show`, or an icon that changes: the toggle's children function gets `visible` |
| `translations.visibilityTrigger` | One fixed `aria-label` on the toggle, which you now have to write |
| `invalid` | The `Field` around it |
| `ignorePasswordManagers` | No matching prop: put the managers' own attributes, such as `data-1p-ignore`, on `PasswordInputControl` |

Form data is the same. Three behaviors change without a type error:

- **The toggle joins the Tab order.** Ark's trigger has `tabindex="-1"` and answers only a pointer, so Tab now takes one more stop.
- **The toggle's name stays fixed** and `aria-pressed` carries the state. Tests that look for `Hide password` find nothing.
- **A read-only password can be shown.** Ark's trigger does nothing there.

## Date Input

```tsx
// Ark UI
<DateInput.Root name="due" locale="en-GB" defaultValue={[parseDate("2026-11-02")]} onValueChange={({ value }) => setDue(value[0]?.toString() ?? null)}>
  <DateInput.Label>Due date</DateInput.Label>
  <DateInput.Control>
    <DateInput.SegmentGroup>
      <DateInput.Context>
        {(api) => api.getSegments().map((segment, i) => <DateInput.Segment key={i} segment={segment} />)}
      </DateInput.Context>
    </DateInput.SegmentGroup>
  </DateInput.Control>
  <DateInput.HiddenInput />
</DateInput.Root>

// UI SDK
<Field>
  <FieldLabel>Due date</FieldLabel>
  <DateInput name="due" locale="en-GB" defaultValue="2026-11-02" min="2000-01-01" onValueChange={setDue} />
  <FieldError />
</Field>
```

| Ark UI | UI SDK |
|---|---|
| `value` as an array of `DateValue` | One ISO string or `null` |
| `min`, `max` as `DateValue` | ISO strings |
| `isDateUnavailable(date, locale)` | `unavailable`: ISO dates, ranges, weekdays or a function of the ISO date |
| `selectionMode="range"` | Two inputs, as in the [Date Input example](date-input.md) |
| `DateInput.HiddenInput`, `format` | Gone: `name` on `DateInput` submits the ISO date |
| `granularity`, `hourCycle` | The same |
| `timeZone`, `createCalendar`, `placeholderValue`, `shouldForceLeadingZeros` | No matching prop: values are Gregorian with no time zone |

Form data changes, so change the code that reads it in the same pull request:

| Date | Ark UI submits | UI SDK submits |
|---|---|---|
| One date, `en-US` | `due=11/2/2026` | `due=2026-11-02` |
| The same date, `de-DE` | `due=2.11.2026` | `due=2026-11-02` |
| Range, both set | `due[0]=11/2/2026` and `due[1]=11/9/2026` | Two inputs, two names |
| Empty, or half typed | `due=`, but still a date when only part of a saved one was erased | `due=` when empty; a date with only some segments filled stops the submit |
| Year typed as `26`, `en-US` | `due=11/2/26` | `due=0026-11-02`, unless a `min` stops the submit |
| Disabled | nothing | nothing |

An Ark field with its own `format` may already send ISO: read what it submits before changing the server.

Six behaviors change without a type error:

- **Rules now stop the form.** Ark's `required` never does, and on blur Ark changes a date outside `min` and `max` to a different one, with no message. UI SDK keeps the typed date, marks it invalid and refuses to submit. Add a `FieldError` so the user sees why. The example's `min` is new: set it to the earliest day you accept.
- **A half-erased date is `null` at once.** Ark waits until every segment is erased. In both, `onValueChange` also runs with the dates in between while the user types over one, and `min` doesn't stop it. If the Ark code saves from that callback, move the save to the form's submit, as in [Date Input](date-input.md#example--change-one-date-and-save-it).
- **The language follows the page.** With no `locale`, Ark uses its `LocaleProvider`, or a US date without one. UI SDK takes the page's `lang` once it hydrates, and its server HTML still shows a US date, so pass `locale`: the provider's, if the app has one.
- **Reset works.** Ark's segments ignore it; UI SDK goes back to `defaultValue`.
- **Enter submits the form** from a segment. In Ark it does nothing.
- **Segments are `input` elements.** Ark's are editable spans, so tests that read a segment's text now read its `value`, and global `input` styles now reach the segments.

## File Input

Ark calls it `FileUpload`.

```tsx
// Ark UI
<FileUpload.Root name="photos" accept="image/*" maxFiles={3} maxFileSize={5_000_000} onFileChange={({ acceptedFiles }) => save(acceptedFiles)}>
  <FileUpload.Label>Photos</FileUpload.Label>
  <FileUpload.Dropzone>
    <FileUpload.Trigger>Choose photos</FileUpload.Trigger>
  </FileUpload.Dropzone>
  <FileUpload.ItemGroup>
    <FileUpload.Context>
      {({ acceptedFiles }) => acceptedFiles.map((file) => <FileUpload.Item key={file.name} file={file}>
        <FileUpload.ItemName /> <FileUpload.ItemSizeText />
        <FileUpload.ItemDeleteTrigger><XIcon aria-hidden="true" /></FileUpload.ItemDeleteTrigger>
      </FileUpload.Item>)}
    </FileUpload.Context>
  </FileUpload.ItemGroup>
  <FileUpload.HiddenInput />
</FileUpload.Root>

// UI SDK
<Field>
  <FieldLabel>Photos</FieldLabel>
  <FileInput name="photos" accept="image/*" multiple maxFiles={3} maxSize={5_000_000} onValueChange={(files) => save(files)}>
    <FileInputDropzone>
      <FileInputTrigger>Choose photos</FileInputTrigger>
    </FileInputDropzone>
    <FileInputList aria-label="Chosen photos">
      <FileInputItem>
        {({ file }) => <><span>{file.name}</span> <span>{formatFileSize(file.size)}</span> <FileInputItemRemove><XIcon aria-hidden="true" /></FileInputItemRemove></>}
      </FileInputItem>
    </FileInputList>
  </FileInput>
</Field>
```

| Ark UI | UI SDK |
|---|---|
| `maxFiles` above 1 | `multiple` with `maxFiles`; without `multiple`, one file |
| `maxFileSize`, `minFileSize` | `maxSize`, `minSize` |
| `acceptedFiles`, `defaultAcceptedFiles` | `value`, `defaultValue` |
| `onFileChange`, `onFileAccept` | `onValueChange(files, details)` |
| `onFileReject({ files })` | `onReject(rejected, details)`, each with `file` and `reasons` |
| Errors `TOO_MANY_FILES`, `FILE_INVALID_TYPE`, `FILE_TOO_LARGE`, `FILE_TOO_SMALL` | Reasons `too-many-files`, `file-type`, `file-too-large`, `file-too-small` |
| Error `FILE_EXISTS` | No built-in check: in `validate`, compare with the files already in the list and with `accepted`, and return your own reason |
| `validate` returns an array of errors | Returns one reason or `null` |
| `FileUpload.ItemPreviewImage` | An `img` with an object URL you create and revoke |
| `FileUpload.ClearTrigger`, `clearFiles()` | `clear()` on a controller |
| `transformFiles` | No matching prop: change the files before you upload them |

The field name and file entries stay the same, but Ark can submit files the page doesn't show. In Ark, a pick where every file is rejected leaves those files in the native input, in place of the listed ones; after a reset the native input is empty while the list stays. UI SDK submits exactly the listed files, except after a reset of a controlled field with no `defaultValue`. A server that filtered out bad files still has to.

Four more behaviors change without a type error:

- **The drop area is no longer a button.** Ark's is focusable and opens the picker with a click or Enter. UI SDK's takes dropped and pasted files, but a click or Enter does nothing there, so keep a trigger inside it.
- **A pick over the limit is partly kept.** Ark rejects the whole pick; UI SDK keeps the first files that fit.
- **Duplicates are accepted.** Ark rejects a file already in the list.
- **Remove buttons leave the Tab order.** The list is one stop, with arrows and Delete inside it.

## Image Cropper

```tsx
// Ark UI
<ImageCropper.Root aspectRatio={1} cropShape="circle">
  <ImageCropper.Viewport>
    <ImageCropper.Image src={src} />
    <ImageCropper.Selection>
      {ImageCropper.handles.map((position) => <ImageCropper.Handle key={position} position={position}><div /></ImageCropper.Handle>)}
    </ImageCropper.Selection>
  </ImageCropper.Viewport>
</ImageCropper.Root>

// UI SDK
<ImageCropper src={src} aria-label="Crop your photo" aspectRatio={1} shape="circle" onCropCommit={(crop, { reason }) => { if (reason !== "image-load") save(crop) }}>
  <ImageCropperViewport className="crop-view">
    <ImageCropperImage alt="Your photo" />
    <ImageCropperSelection />
    {(["nw", "ne", "sw", "se"] as const).map((position) => <ImageCropperHandle key={position} position={position} className="crop-handle" />)}
  </ImageCropperViewport>
</ImageCropper>
```

| Ark UI | UI SDK |
|---|---|
| `src` on `ImageCropper.Image` | `src` on `ImageCropper` |
| Handles inside `ImageCropper.Selection` | Handles beside the selection, in the viewport |
| `cropShape="circle"`, which also locks the crop to a square | `shape="circle"` with `aspectRatio={1}`; alone, it can be an oval |
| `fixedCropArea` | `mode="frame"` |
| `initialCrop` in screen pixels | `defaultCrop` in the photo's own pixels |
| `onCropChange({ crop })` in screen pixels, `api.getCropData()` in photo pixels | `onCropChange(crop, details)` in photo pixels, with `rotation`, `flipX` and `flipY` |
| `api.getCroppedImage({ type, quality })` | `cropImage(src, crop, { type, quality, width })` |
| `rotation` in any degrees | Quarter turns only |
| `zoom`, `onZoomChange`, `minZoom` | No zoom value to control: `setZoom()` on a controller, `maxZoom`, or `ImageCropperZoom` |
| `minWidth`, `minHeight` in screen pixels | The same names, in the photo's own pixels |
| `maxWidth`, `maxHeight`, `nudgeStep` | No matching prop |

Neither one submits a form value. Convert saved crops: Ark's `onCropChange` numbers depend on how wide the cropper was on that screen, so only values from `getCropData()` carry over. Ark measures them on the photo before it's turned or flipped, UI SDK after:

- **Not turned or flipped:** pass `x`, `y`, `width` and `height` as they are.
- **Flipped:** keep `flipX` or `flipY` and mirror the box. For `flipX`, `x` becomes the photo's width minus `x` minus `width`; for `flipY`, do the same with `y` and the heights. This gives the region of the file Ark exported, which can differ from the one it outlined on screen.
- **Turned:** ask the user for a new crop.

Four behaviors change without a type error:

- **The file gets bigger.** Ark's `getCroppedImage()` is the size of the selection on screen: 200 by 100 for a region of 600 by 300 in the photo. `cropImage` returns 600 by 300. Pass `width` to keep the upload small.
- **You get a named `File`**, where Ark returns a `Blob` with no name. It's `image` when you pass a URL and the picked file's name when you pass that `File`, with the output type's extension: `photo.png` cut as WebP is `photo.webp`. Set `name` when the server keeps it.
- **You write the names.** Ark names the cropper itself and hides the image from screen readers. UI SDK needs `aria-label` on the cropper and `alt` on the image.
- **Each handle is a Tab stop** that the arrows resize. Ark resizes with Alt and an arrow on the selection. `+` and `-` now call `onCropChange`; in Ark they change the saved region without calling it.
