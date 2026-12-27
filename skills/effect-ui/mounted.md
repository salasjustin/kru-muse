# Close the editor during an active save

Compile beside [editor.ts](editor.md) as `mounted.ts` with DOM types. Run in a jsdom test environment with its document and event constructors installed before import. Build the Layer inside the enclosing `Effect.scoped` so scoped resources stay live while mounted and finalize on unmount. The first save waits for the test, the second recovers, and the third blocks until the mount scope closes. The finalizers count actual cleanup.

```ts
import { strict as assert } from "node:assert"
import { Deferred, Effect, Layer } from "effect"
import { BrowserHost } from "effect/ui/html"
import { Editor, Msg, Save } from "./editor.js"

const container = document.createElement("div")
document.body.append(container)
let calls = 0
let released = 0
let layerOpen = false
const waitFor = (test: () => boolean) => Effect.gen(function* () {
  while (!test()) yield* Effect.sleep("5 millis")
})
await Effect.runPromise(Effect.scoped(Effect.gen(function* () {
  const gate = yield* Deferred.make<void>()
  const testSave = Layer.effect(Save, Effect.gen(function* () {
    layerOpen = true
    yield* Effect.addFinalizer(() => Effect.sync(() => { layerOpen = false }))
    return Save.of(({ text }) => Effect.gen(function* () {
      assert.equal(layerOpen, true)
      calls++
      if (calls === 1) {
        yield* Deferred.await(gate)
        return Msg.Failed({ reason: "Offline" })
      }
      if (calls === 2) return Msg.Saved({ text })
      return yield* Effect.never.pipe(Effect.ensuring(Effect.sync(() => { released++ })))
    }))
  }))
  const env = yield* Layer.build(testSave)
  const root = yield* BrowserHost.mountEffect(Editor, {}, container).pipe(Effect.provide(env))
  yield* waitFor(() => !!container.querySelector("input"))
  const input = container.querySelector("input")
  const button = container.querySelector("button")
  assert.ok(input && button)
  input.value = "a"
  input.dispatchEvent(new Event("input", { bubbles: true }))
  yield* waitFor(() => root.model()?.draft === "a")
  button.click()
  yield* waitFor(() => button.getAttribute("aria-disabled") === "true" && calls === 1)
  yield* Deferred.succeed(gate, undefined)
  yield* waitFor(() => !button.hasAttribute("aria-disabled") && container.querySelector('[role="alert"]')?.textContent === "Offline")
  assert.equal(input.value, "a")
  button.click()
  yield* waitFor(() => root.model()?.saved === "a" && !button.hasAttribute("aria-disabled") && !container.querySelector('[role="alert"]'))
  assert.equal(container.querySelector('[role="alert"]'), null)
  button.click()
  yield* waitFor(() => button.getAttribute("aria-disabled") === "true" && calls === 3)
  assert.equal(layerOpen, true)
})).pipe(Effect.timeout("3 seconds")))
assert.equal(layerOpen, false)
assert.equal(released, 1)
assert.equal(container.childElementCount, 0)
console.log("mounted save: pending, failure, recovery, cleanup passed")
```
