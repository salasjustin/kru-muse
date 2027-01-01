<!-- *Clean up an interrupted drag* is adapted from `pbakaus/impeccable` (main, sha ba1ff6f68a9f5ac8b0ef3275214765a0ec41a83f), Apache-2.0; the rest of this file is credited in `../SKILL.md`'s header. -->
<!-- *Reorder a list* adapts a technique from `Jakubantalik/transitions.dev` (main, sha c9e195088f3d7018d29f859e0e6d1d7d8634355a), in our own words; the `Reorder` API is from motion.dev/docs/react-reorder. -->
# Drag and gestures

Recipes for a drag that snaps, actions revealed by distance, the physics of a gesture and Motion's gesture props. The single-pointer alternative every drag needs belongs to `accessibility-review`.

## A row that snaps

The outer container clips with `overflow: clip`, which hides the overflow without making it scrollable. The row inside carries the drag and one motion value for its offset:

```tsx
const SNAP = { left: -116, center: 0, right: 116 };
const THRESHOLD = 58;
const SPRING = { type: "spring", duration: 0.3, bounce: 0.1 } as const;

function Row({ children }) {
  const x = useMotionValue(0);

  const handleDragEnd = () => {
    const current = x.get();
    if (Math.abs(current) > THRESHOLD) {
      animate(x, current > 0 ? SNAP.right : SNAP.left, SPRING);
    } else {
      animate(x, SNAP.center, SPRING);
    }
  };

  return (
    <div className="overflow-clip">
      <motion.div
        drag="x"
        dragConstraints={{ left: SNAP.left, right: SNAP.right }}
        dragElastic={0.05}
        dragMomentum={false}
        onDragEnd={handleDragEnd}
        style={{ x }}
      >
        {children}
      </motion.div>
    </div>
  );
}
```

| Prop | What it sets |
| --- | --- |
| `drag="x"` | Locks the drag to one axis |
| `dragConstraints` | The farthest the row travels, here the outer snap points |
| `dragElastic` | How far the row stretches past a constraint, where `0.05` allows almost none |
| `dragMomentum={false}` | Removes the fling, so the release position alone decides the snap |

Keep the snap points and the threshold as named pixel constants. They are the values that get tuned by eye.

## Actions revealed by distance

Reveal each action as the row passes its own threshold, never all at once. Store how many actions are showing and never the raw offset, so the row re-renders only as it crosses a threshold:

```tsx
const [revealed, setRevealed] = useState(0);
useMotionValueEvent(x, "change", (latest) => {
  setRevealed(latest > 88 ? 2 : latest > 44 ? 1 : 0);
});

<ActionButton isVisible={revealed >= 1} label="Set reminder" />
<ActionButton isVisible={revealed >= 2} label="Mark as unread" />
```

```tsx
<motion.button
  animate={{ opacity: isVisible ? 1 : 0, scale: isVisible ? 1 : 0.9 }}
  aria-label={label}
  inert={!isVisible}
  initial={{ opacity: 0, scale: 0.9 }}
/>
```

An action at `opacity: 0` still takes focus and clicks, so `inert` removes it from the tab order and the hit area until it shows. React before 19 drops a boolean `inert`, so use `disabled` there.

A status dot that appears after the action completes scales from its own corner:

```tsx
<AnimatePresence>
  {isUnread && (
    <motion.div
      animate={{ opacity: 1, scale: 1 }}
      className="origin-bottom-right"
      exit={{ opacity: 0, scale: 0.9 }}
      initial={{ opacity: 0, scale: 0.9 }}
      key="unread"
      transition={{ duration: 0.2, ease: [0.23, 1, 0.32, 1] }}
    />
  )}
</AnimatePresence>
```

## Reorder a list

Use the library's reorder before hand-rolling one. In Motion, `Reorder.Group` takes `axis`, `values` and `onReorder`, and each row is a `Reorder.Item` with its `value`. It lifts the dragged row with a `z-index`, which a static element ignores, so give rows `position: relative`.

Hand-rolled, move rows with transforms during the drag and change the DOM order once, on drop. Clear the inline transforms in that same frame, or every moved row jumps by its offset a second time. The keyboard path to reorder belongs to `accessibility-review`.

## Gesture physics

A drag that ends in a dismissal, such as a toast swiped away or a drawer pulled down, follows real-world physics instead of a threshold alone.

**Decide at release.** Measure along the exit axis, positive toward the exit. A short outward flick can dismiss. A quick reversal cancels even past the distance threshold. The average over the whole drag hides that reversal. A pause of more than 50ms leaves only distance to decide. A browser cancellation always returns to rest.

For a downward drawer, pass the signed offset and distance threshold in pixels, the last signed speed in px/s and its age in milliseconds. The flick threshold of 110 px/s equals 0.11 px/ms.

```js
function release(offset, threshold, speed, age, cancelled) {
  const velocity = cancelled || age > 50 ? 0 : speed;
  const reverse = velocity < -110;
  const dismiss = !cancelled && !reverse &&
    (offset >= threshold || (offset > 0 && velocity > 110));
  return { dismiss, velocity };
}
```

[Motion drag props](gestures.md#motion-drag-props) shows how to sample the final movement. Carry the dismissed element beyond the viewport edge so it stays visible until it clears the screen.

**Damp at a boundary.** Where the user drags past the natural edge, such as a drawer pulled up when it is already at the top, move the element less the further they go. Real things slow down before they stop. Allow the over-drag with rising friction and never put an invisible wall there. `dragElastic` does this for a Motion drag.

**Capture the pointer.** Once a drag starts, set the element to capture all pointer events, so the drag continues when the pointer leaves the element's bounds.

**Clean up an interrupted drag.** On `pointercancel`, `lostpointercapture` or a window `blur`, clear the drag state and release capture, so the next drag works without a reload.

**Ignore a second touch.** After a drag begins, ignore additional touch points. Without this, switching fingers mid-drag makes the element jump to the new position.

```js
function onPress() {
  if (isDragging) return;
  // Start drag...
}
```

Springs fit the release of a gesture because they keep their velocity when the user reverses mid-flight. The snap recipe above takes `bounce` `0.1`, within the `0.1`–`0.3` that drag allows. Test a drag or swipe on a real device, since a simulator hides the multi-touch and pointer-capture failures.

## Gesture props

| Prop | Fires | Worth knowing |
| --- | --- | --- |
| `whileHover` | While a pointer is over the element | Ignores touch, so it never latches after a tap |
| `whileTap` | From press to release on the same element | Fires on the Enter key too |
| `whileDrag` | While the element is dragged | Needs the `drag` prop |
| `whileFocus` | While the element has focus | Follows the `:focus-visible` rules |
| `whileInView` | While the element is in the viewport | `viewport={{ amount: 0.9 }}` sets how much must show |
| `onPan` | After the pointer moves `3px` while pressed | Has no `while` prop, so set state in `onPanStart` and `onPanEnd` |

Keep a `whileFocus` animation small. It supports the focus indicator `accessibility-review` requires and never replaces it.

A slider thumb, or anything else that follows the pointer and then settles, takes a spring.
