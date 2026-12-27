# Image Cropper

The cropper only picks a region. It has no form value: cut the file yourself with `cropImage` and add it to the form data.

## Example · save a round avatar

```tsx
import { cropImage } from "@ui-sdk/react/image"
import { ImageCropper, ImageCropperHandle, ImageCropperImage, ImageCropperSelection, ImageCropperViewport, ImageCropperZoom, type ImageCrop } from "@ui-sdk/react/image-cropper"
import { useState, type FormEvent } from "react"

const corners = ["nw", "ne", "sw", "se"] as const

export function AvatarForm({ src, onSave }: { src: string; onSave: (data: FormData) => Promise<void> }) {
  const [crop, setCrop] = useState<ImageCrop | null>(null)
  const [saving, setSaving] = useState(false)
  const [failed, setFailed] = useState(false)
  async function save(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    if (!crop || saving) return
    const data = new FormData(event.currentTarget)
    setSaving(true)
    setFailed(false)
    try {
      data.set("avatar", await cropImage(src, crop, { width: 256, shape: "circle", type: "image/webp" }))
      await onSave(data)
    } catch (error) {
      reportError(error)
      setFailed(true)
    } finally {
      setSaving(false)
    }
  }
  return <form onSubmit={save}>
    <ImageCropper src={src} aria-label="Crop your photo" aspectRatio={1} shape="circle" onCropChange={(next) => setCrop(next)}>
      {({ error }) => <>
        <ImageCropperViewport style={{ width: "100%", maxWidth: 400, aspectRatio: "var(--image-cropper-aspect-ratio, 1)" }}>
          <ImageCropperImage alt="Your photo" />
          <ImageCropperSelection style={{ borderRadius: "50%", boxShadow: "0 0 0 9999px rgb(0 0 0 / 50%)" }} />
          {corners.map((corner) => <ImageCropperHandle key={corner} position={corner} style={{ width: 16, height: 16, background: "white", translate: "-50% -50%" }} />)}
        </ImageCropperViewport>
        {error
          ? <p role="alert" style={{ margin: "4px 0 24px" }}>This photo didn't load. Choose another one.</p>
          : <ImageCropperZoom aria-label="Zoom" />}
      </>}
    </ImageCropper>
    <button type="submit" disabled={!crop} aria-disabled={saving || undefined} aria-describedby={failed ? "photo-failed" : undefined} style={{ display: "inline-grid" }}>
      <span style={{ gridArea: "1 / 1", visibility: saving ? "hidden" : "visible" }}>Save photo</span>
      <span style={{ gridArea: "1 / 1", visibility: saving ? "visible" : "hidden" }}>Saving…</span>
    </button>
    {failed && <p id="photo-failed" role="alert">Couldn't save the photo. Try again.</p>}
  </form>
}
```

`shape="circle"` on the cropper only sets `data-shape`. The `borderRadius` on the selection is what draws it round. The crop is still a square, so `cropImage` needs `shape` too, with PNG or WebP for the clear corners. Without `saving`, a double click uploads the photo twice.

Render it as `<AvatarForm key={src} src={src} onSave={…} />`. Without the `key`, the old photo's crop stays while a new one loads, and for good when it fails to load.

## The crop

- It's in the photo's own pixels, after turning and flipping. Resizing the page doesn't change it, and `cropImage` keeps full resolution unless you pass `width` or `height`. A phone photo's stored rotation is already applied.
- With no `defaultCrop`, `onCropChange` and `onCropCommit` run once when the photo loads. With one, they stay silent until the user moves something: start your state from the same crop.
- Use a stored crop only with the photo it was made on. On a smaller photo, `cropImage` returns an empty or partly empty image with no error. The crop is also set before the photo loads, so move the save button inside the children function, take `loading` beside `error`, and use `disabled={loading || error || !crop}`.
- `onCropChange` runs through a drag, and `onCropCommit` once at the end. To save as the user crops, without a button, use `onCropCommit` and skip the reason `image-load`: that one is the photo loading. A new photo's starting crop is then never saved, so when the photo changes, clear the crop you saved for the old one and treat a photo with no saved crop as uncropped.
- Moving the photo under a fixed selection is `mode="frame"`. It has no handles, so keep the zoom input.
- For a file the user picked, pass `src` a `URL.createObjectURL(file)` and revoke it when the file changes. Leave `name` off that file input, or the uncropped photo is submitted too.
- A photo from another origin needs CORS headers, or `cropImage` can't read it.

## Style

Give the viewport a width and each handle a size, as in the example. Handles go beside the selection, inside the viewport; inside the selection they land in the wrong place. On a page that isn't in English, set `aria-label`, `aria-roledescription` and `aria-valuetext` (built from the current crop) on the selection and each handle, and `aria-label` on the zoom. Until the photo loads the selection and handles are hidden and the root has `data-loading`.

## Check

Tab through the selection and each handle, and move them with the arrows, then Shift with an arrow. Press `+`, `-` and `r`. Save, open the file and compare it with the selection: same region, right size, clear corners. Narrow the window and save again: same file. Load a photo that doesn't exist: the page says so and saving is off. Make the upload fail: the page says so, and saving again works.
