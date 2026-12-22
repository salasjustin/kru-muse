<!-- the keyboard-layout shortcut line in *Keyboard patterns* is technique adapted from `vercel-labs/web-interface-guidelines` (main, sha 434b7f91364665f2f733b310ec54809bf8f37937) → `README.md`, MIT © 2025 Vercel Labs. -->
# Focus and keyboard

Focus rings, skip links, tabindex, focus trapping and the APG keyboard patterns.

## Focus rings

The browser shows `:focus-visible` for keyboard and assistive-tech focus. It suppresses it for mouse clicks on buttons and links but still shows it in text inputs. An `outline: none`, `focus:outline-none` or `focus:outline-hidden` with no visible replacement leaves sighted keyboard users with no way to see where they are.

The browser's unmodified indicator adapts to platform and forced-color settings without the author predicting every background. Adding only `outline-offset` preserves it. A custom `outline: 2px solid` with no color renders `currentColor`, which is no focus token. The preference order, where the design defines no ring (its focus token wins where it does):

```css
/* Best: keep the browser ring, just give it breathing room */
:focus-visible {
  outline-offset: 2px;
}

/* Custom ring when the design requires one: use the design's focus token (Radix step 8) */
:focus-visible {
  outline: 2px solid var(--focus-ring);
  outline-offset: 2px;
}
```

```tsx
// Tailwind: use the design's focus token or established focus-ring utility
<button className="focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[var(--focus-ring)]">
  Save
</button>
```

Judge a custom indicator present and visible in every state: default, hover, selected, over an image or gradient. Nothing may suppress, clip or cover it. How its colour compares with what it crosses is the design's, judged in APCA Lc where the design records it, never a ratio this audit computes.

In `forced-colors: active` (Windows High Contrast), keep the default color adjustment or name a system color such as `Highlight`. `forced-color-adjust: none` freezes the authored color, so use it only where you have checked the control stays perceivable.

Group focus styles with `:focus-within` when a wrapper should light up while an inner input has focus, such as a search box with an icon inside the border.

## Focus not obscured

Pad the scroll container on the edge where something is pinned: `scroll-padding-block-start` for a sticky header or a card pinned under it, `scroll-padding-block-end` for a sticky footer or cookie banner, `scroll-padding-inline-start` for a sticky first column. The recipe is `modern-css` → `reference/defensive.md` → *A scroller pads by whatever is pinned in it*. Focus moving backwards is where a pinned header or card hides it, so walk the page with Shift+Tab too, at phone size.

## Skip link

Target `<main id="main">` and visually hide the link until focused:

```css
.skip-link {
  position: absolute;
  inset-inline-start: -999px;
}
.skip-link:focus {
  inset-inline-start: 16px;
  inset-block-start: 16px;
}
```

```html
<body>
  <a class="skip-link" href="#main">Skip to content</a>
  <header>…</header>
  <main id="main">…</main>
</body>
```

Where the scroller sets no `scroll-padding-block-start`, give in-page anchor targets `scroll-margin-block-start`, such as `80px` under a sticky header. The two add up, so never set both for one header.

## tabindex rules

`tabindex="0"` is only for custom interactive elements that aren't natively focusable. `tabindex="-1"` suits headings you move focus to, modal containers and roving-tabindex members. Where a positive value was patching the order, fix the DOM order instead.

A container that scrolls (its `overflow`, `overflow-x` or `overflow-y` is `auto` or `scroll` and its content overflows) with no focusable content is the one static element that takes `tabindex="0"`, so the keyboard can scroll it (2.1.1). Give it `role="region"` and an accessible name. Not every browser focuses a scroller on its own.

### Roving tabindex

Tabs, menus, toolbars and radio groups each occupy one Tab stop. Arrow keys move both focus and the `0`:

```tsx
<div role="tablist">
  {tabs.map((tab, i) => (
    <button
      role="tab"
      tabIndex={i === activeIndex ? 0 : -1}
      aria-selected={i === activeIndex}
      onKeyDown={handleArrowKeys} // ArrowLeft/ArrowRight move activeIndex, wrapping
    >
      {tab.label}
    </button>
  ))}
</div>
```

A combobox keeps DOM focus in its input instead. Point `aria-activedescendant` on the input at the `id` of the highlighted option and update it on arrow keys.

## Focus trapping and restoration

Native `<dialog>` with `showModal()` makes everything behind it inert and closes on Escape:

```tsx
dialogRef.current.showModal(); // on open
dialogRef.current.close(); // on close
triggerRef.current?.focus(); // return focus to the element that opened it
```

A custom overlay that can't use `<dialog>` needs `role="dialog"`, `aria-modal="true"` and an accessible name via `aria-labelledby`. Put `inert` on everything behind it, which removes background content from the tab order and from assistive tech in one move. Render the overlay outside the inert container, in a portal or a sibling element, because `inert` on an ancestor disables the dialog too:

```tsx
// On open
document.getElementById("app-content").inert = true;
const dialog = dialogRef.current;
(dialog.querySelector("[autofocus]") ??
  dialog.querySelector("button, [href], input, select, textarea"))?.focus();

// On close
document.getElementById("app-content").inert = false;
triggerRef.current?.focus();
```

Either way:

- On open, focus the first focusable element. For destructive confirmations, focus the least destructive action instead.
- On close, return focus to the trigger, or to the nearest logical container if the trigger is gone.

## Keyboard patterns (ARIA APG)

Native elements come with these behaviors; custom widgets must implement them.

| Widget | Keys |
| --- | --- |
| Dialog | Tab and Shift+Tab stay inside; Escape closes |
| Tabs | Arrow keys move between tabs (wrapping); Tab exits to the panel; Home/End jump to first/last |
| Menu button | Enter/Space/ArrowDown opens and focuses first item; ArrowUp opens and focuses last; arrows navigate; Escape closes and refocuses the button |
| Disclosure / accordion | Header is a `<button aria-expanded>`; Enter and Space toggle |
| Combobox | ArrowDown opens/moves into the list; Enter accepts; Escape closes and returns to the input; typing filters |
| Listbox / radio group | Arrow keys move selection; one Tab stop for the whole group |

Universal rules:

- Escape dismisses whatever opened last: tooltip, then menu, then dialog.
- Tabs choose activation mode: automatic (panel switches on arrow focus) when panels render instantly, manual (Enter/Space to activate) when switching is expensive.
- A single-character shortcut with no modifier can be turned off or remapped, or fires only while its control has focus (2.1.4).
- Bind a letter shortcut by the character it produces (`event.key`); `event.code` (`KeyZ`) names a key position, which sits elsewhere on AZERTY or QWERTZ. Fall back to `event.code` only where a modifier changes the character, as ⌥ does on a Mac.
- Show ⌘ and ⌥ on Apple platforms and Ctrl and Alt elsewhere.
- Enter in a single-line text input submits its form natively. In `<textarea>`, Enter inserts a newline, and ⌘/Ctrl+Enter submits only if you implement it.

## SPA route changes

Client-side navigation doesn't reset focus or announce anything. On route change, update `document.title` to match the new context, then move focus to the new view's `<h1>` or to `<main>`, either given `tabindex="-1"`. Restore scroll position on history traversal with back and forward, and scroll to top on a new navigation.
