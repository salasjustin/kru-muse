# Menu

A list of actions behind a button. For choosing a value in a form, use Select.

## Example · a row's actions

```tsx
import { Menu, MenuContent, MenuItem, MenuSeparator, MenuTrigger } from "@ui-sdk/react/menu"
import { EllipsisIcon } from "lucide-react" // or the project's own icon library
import { useState } from "react"

type Project = { id: string; name: string }

export function ProjectActions({ project, onRename, onArchive }: { project: Project; onRename: () => void; onArchive: (id: string) => Promise<void> }) {
  const [archiving, setArchiving] = useState(false)
  const [failed, setFailed] = useState(false)

  async function archive() {
    setArchiving(true)
    setFailed(false)
    try {
      await onArchive(project.id)
    } catch (error) {
      reportError(error)
      setFailed(true)
    } finally {
      setArchiving(false)
    }
  }

  return <>
    <Menu>
      <MenuTrigger aria-label={`Actions for ${project.name}`}><EllipsisIcon aria-hidden="true" /></MenuTrigger>
      <MenuContent align="end">
        <MenuItem render={<a href={`/projects/${project.id}`} />}>Open</MenuItem>
        <MenuItem onSelect={onRename}>Rename</MenuItem>
        <MenuSeparator />
        <MenuItem onSelect={() => { void archive() }} disabled={archiving}>Archive</MenuItem>
      </MenuContent>
    </Menu>
    <span role="status">{archiving && "Archiving…"}</span>
    {failed && <span role="alert">Couldn't archive {project.name}. Try again.</span>}
  </>
}
```

`onRename` opens a [Dialog](dialog.md) that sits outside the menu, with its `open` in state. Focus moves into the dialog, and back to the menu's button when it closes.

## Actions that take time

- **Don't return the promise from `onSelect` or `onAction`.** A returned promise keeps the menu open and marks the item `data-pending`, but the user can still close the menu. The reopened item looks ready, a second press runs the action again, and a failure is never seen. An `async` function returns one too, so call it with `void`, as above.
- **Keep progress and failure in the row,** and disable the item while the action runs. The menu closes at once.
- **For an action that can't be undone,** open a confirmation from the item.

## Other items

- `MenuCheckboxItem` and `MenuRadioItem` keep the menu open when chosen. Add `closeOnSelect` to close it.
- With several plain actions, give each a `value` and handle them in one `onAction` on `Menu`. It also receives items from submenus.
- `MenuContextTrigger` renders a `div`. Add `tabIndex={0}` so the keyboard can reach it, and offer the same actions behind a visible button.

## Style

Style `data-highlighted`, `data-disabled`, and `data-checked` on checkbox and radio items. Style `MenuSeparator` as space between the sections, with no line: `@ui-sdk/core/web.css` draws a 1px-high `background` with 4px above and below, so set `background: none` and a wider `margin-block` (`ui-patterns` → `reference/lists-and-rows.md` → *A rule between neighbours needs a reason spacing can't give*). A link item is your `a`, so reset the page's link color and underline there. Set `max-height: var(--available-height)` with `overflow-y: auto` on a long menu.

## Check

Open it with Enter: the first item is highlighted. Down stops on disabled items, which don't run, and wraps at the end. Escape returns focus to the button. Make the async action fail: the menu is already closed, the row shows the message, and one error reaches the console. Press a button elsewhere on the page while the menu is open: the menu closes and the button doesn't run. Open the link item with Enter and in a new tab.
