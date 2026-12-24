# Drawer

A panel that slides in from an edge and can be dragged away. It behaves like a [Dialog](dialog.md) otherwise: the same focus, `open`, `dismissible` and form rules apply.

## Example · filters

```tsx
import { Drawer, DrawerBackdrop, DrawerClose, DrawerContent, DrawerDescription, DrawerTitle, DrawerTrigger } from "@ui-sdk/react/drawer"

export function Filters({ statuses, chosen, onChange }: { statuses: string[]; chosen: string[]; onChange: (chosen: string[]) => void }) {
  return <Drawer>
    <DrawerTrigger>Filters</DrawerTrigger>
    <DrawerBackdrop className="backdrop" />
    <DrawerContent className="sheet">
      <div className="grip" aria-hidden="true" />
      <DrawerTitle>Filters</DrawerTitle>
      <DrawerDescription>Show projects with these statuses.</DrawerDescription>
      <div className="sheet-body">
        {statuses.map((status) => <label key={status}>
          <input
            type="checkbox"
            checked={chosen.includes(status)}
            onChange={(event) => onChange(event.target.checked ? [...chosen, status] : chosen.filter((item) => item !== status))}
          />
          {status}
        </label>)}
      </div>
      <DrawerClose>Done</DrawerClose>
    </DrawerContent>
  </Drawer>
}
```

```css
.sheet {
  display: flex;
  flex-direction: column;
  width: 100%;
  max-height: calc(100dvh - 3rem);
  padding-bottom: env(safe-area-inset-bottom);
  border-radius: 1rem 1rem 0 0;
  background: white;
}
.sheet-body { flex: 1; min-height: 0; overflow-y: auto; }
.sheet-body label { display: block; }
.grip { width: 2.5rem; height: 0.25rem; margin: 0.5rem auto; border-radius: 1rem; background: lightgray; }
.backdrop { background: rgb(0 0 0 / 0.3); }
```

The page owns the choices, so a swipe that closes the drawer loses nothing. A field that keeps its own text is emptied when the drawer closes, unless `DrawerContent` has `keepMounted`. If the drawer then serves several records, give it `key={record.id}`.

## Sides and resting points

- `side` is `bottom` by default. For `start` and `end`, set a width and `height: 100%`.
- `snapPoints={[0.5, 1]}` are the places it rests, as shares of the screen; a number above 1 is pixels. It opens at the first. The drawer can't grow past its CSS size, so give it a height near the full screen when the last point is `1`.
- With more than one point, use `DrawerHandle` with an `aria-label` in place of the bar. It's a button: a press or the arrow keys move between the points. With one point it does nothing, so keep the plain bar.

## Style

Set the size, surface and corners. Leave `position` and `translate` on the content and `opacity` on the backdrop alone: the drawer moves and dims them. For something inside that needs its own drag, such as a map, add `data-drawer-no-drag`.

## Check

Open it, choose something and swipe it away: the choice stays. Scroll a long list inside: the drawer moves only once the list is at its top. Close it with Escape and with a press on the backdrop: focus returns to the button. With snap points, move the handle with the arrow keys. Try the drag, the on-screen keyboard and the safe area on a real phone.
