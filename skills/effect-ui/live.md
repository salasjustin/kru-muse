# Keep live data and a third-party player mounted

A page that follows a server over a WebSocket and drives a widget it doesn't own. The server sends its whole state as the first frame and after each change. `effect-v4`'s [Durable Object recipe](../effect-v4/durable-object.md) is such a server.

## Hold the connection in a stream query

- **One `Query.StreamService` per live value.** Watchers in one mount with the same arguments share one socket. It stays open five minutes after the last one leaves unless `idleTimeToLive` says otherwise, and closes with the mount.
- **Fail the stream when the socket closes.** Then `Stream.tapError(() => Query.reconnecting)` keeps the last value on screen with `waiting: true`, and `Stream.retry` opens a new socket. Keep that order, on the query's own stream: `reconnecting` does nothing before the first element or from a connection shared through a Layer.
- **Let the next element clear `waiting`.** A server that resumes from a cursor has to resend its current value even when nothing changed.
- **Cap and spread the retry.** `Schedule.min` caps the exponential delay, and `Schedule.jittered` varies each delay by up to 20% either way. That spreads a 200 ms first retry over only 80 ms, so start higher when a server restart drops many clients at once. The schedule starts over after the first element.
- **Decode after the retry, into the query's `error`.** A frame that doesn't match the Schema is a bug on one side, and retrying it only loops. As a typed failure it ends the stream and the last value stays readable. The query opens again when the tab becomes visible or the browser comes back online, unless `refetchOnVisibility` and `refetchOnConnectivity` are `false`. As a defect, from `Stream.orDie` after the decode, it takes the whole component off the page.

A connection can also die with no close event. If the page has to notice, use a server that answers `"ping"`, as the linked recipe does with `"pong"`. Inside `frames`, send it on a timer once the socket is open, because `send` throws before that. Keep the replies out of the queue, and fail the queue when nothing arrives in time. Start that deadline when you create the socket and count the opening as an answer, so a socket that never opens is retried.

## Hand the widget its changes

- **Create the widget once, inside the mount's scope**, with `Mount.makeStream`. The body runs once per element, so changed arguments arrive on `changes` and the widget survives them.
- **Load only from `changes`.** It starts with the arguments current when you begin reading, so creating the widget empty avoids loading the first clip twice. A slow load skips to the latest arguments.
- **Send identity in the arguments.** `changes` stays quiet when the arguments are equal. With only `video`, the same video queued twice in a row never restarts.
- **Keep the element.** The widget is destroyed when its element goes, so read the list with `AsyncResult.value`, which still holds it while `waiting` and after a failure, and match on the result only for the status line. Renders leave the children the widget adds alone.
- **Give the widget a child you append**, never the mount's own element. YouTube's IFrame API, for one, replaces the node it gets, and the view then fails when it removes the player.
- **Plan for a widget that loads asynchronously.** Its promise can't be cancelled, so wrap it in `Effect.acquireRelease`: a closing scope waits for the load, then destroys the widget. Make the promise reject on a script error or after a deadline, because an unmount waits for it. The mount's stream has no error channel: catch a failed load and emit it as a value the component maps to a message.

## Mount with a Layer

`BrowserHost.mount` is a Layer: provide the services to it, and `Layer.launch` holds the page until its fiber is interrupted. Use `BrowserHost.mountEffect` when the caller needs the root. Give each mount of the same component its own `key` (`node.id` below only works when the ids are set and unique), and pass `head: false` when another page owns the document head.

Mounting adds to the container and leaves what it already held, so use an empty element. To embed in a page you don't own, publish the component with `BrowserHost.defineElement` instead: the page writes a tag, and removing that element closes its scope.

```ts
// src/live.ts
import { Cause, Context, Data, Effect, Layer, Option, Queue, Schedule, Schema, Stream } from "effect"
import { AsyncResult } from "effect/reactivity"
import { Component, Mount, Query, UiSchema } from "effect/ui"
import { BrowserHost, Html } from "effect/ui/html"

const Clip = Schema.Struct({ id: Schema.Number, video: Schema.String })
const Push = Schema.fromJsonString(Schema.Struct({ clips: Schema.Array(Clip) }))

export class Server extends Context.Service<Server, { readonly ws: string }>()("app/Server") {}
class Dropped extends Data.TaggedError("Dropped") {}

const frames = (url: string) => Stream.callback<string, Dropped>((queue) =>
  Effect.acquireRelease(
    Effect.sync(() => {
      const socket = new WebSocket(url)
      socket.onmessage = (event) => { Queue.offerUnsafe(queue, String(event.data)) }
      socket.onclose = () => { Queue.failCauseUnsafe(queue, Cause.fail(new Dropped())) }
      return socket
    }),
    (socket) => Effect.sync(() => { socket.onclose = null; socket.close() })
  ))

class Unreadable extends Schema.TaggedError<Unreadable>()("Unreadable", {}) {}

export class LiveClips extends Query.StreamService<LiveClips>()("app/LiveClips", {
  args: { room: Schema.String },
  success: Schema.Array(Clip),
  error: Unreadable
}) {
  static readonly layer = this.toLayer(Effect.gen(function*() {
    const { ws } = yield* Server
    return ({ room }) => frames(`${ws}/live?room=${encodeURIComponent(room)}`).pipe(
      Stream.tapError(() => Query.reconnecting),
      Stream.retry(Schedule.min([Schedule.exponential("200 millis"), Schedule.spaced("10 seconds")]).pipe(
        Schedule.jittered
      )),
      Stream.orDie, // The schedule never ends, so no Dropped gets here.
      Stream.mapEffect((text) => Schema.decodeEffect(Push)(text).pipe(Effect.mapError(() => new Unreadable()))),
      Stream.map(({ clips }) => clips)
    )
  }))
}

export interface Widget {
  readonly load: (video: string) => void
  readonly destroy: () => void
}
export class Widgets extends Context.Service<Widgets, {
  readonly create: (host: HTMLElement, onEnded: () => void) => Widget
}>()("app/Widgets") {}

const Player = Mount.makeStream(
  "Player",
  { args: { id: Schema.Number, video: Schema.String } },
  (node: HTMLElement, _args, changes) => Stream.callback<number, never, Widgets>(Effect.fnUntraced(function*(queue) {
    const widgets = yield* Widgets
    let playing = 0
    const widget = yield* Effect.acquireRelease(
      Effect.sync(() => {
        const host = node.appendChild(node.ownerDocument.createElement("div"))
        return widgets.create(host, () => { Queue.offerUnsafe(queue, playing) })
      }),
      (widget) => Effect.sync(() => widget.destroy())
    )
    yield* Stream.runForEach(changes, ({ id, video }) => Effect.sync(() => {
      playing = id
      widget.load(video)
    })).pipe(Effect.forkScoped)
  }))
)

const Msg = UiSchema.TaggedEnum({ Ended: { id: Schema.Number } })

export const Page = Html.component({
  name: "Page",
  props: Schema.Struct({ room: Schema.String }),
  model: Schema.Struct({ ended: Schema.Number }),
  message: Msg,
  queries: { clips: { query: LiveClips, args: ({ props }) => ({ room: props.room }) } }
}).make({
  init: () => ({ ended: 0 }),
  update: { Ended: ($, { id }) => $.evolve({ ended: id }) },
  view: (h, model) => {
    const clips = Option.getOrElse(AsyncResult.value(h.queries.clips), (): ReadonlyArray<typeof Clip.Type> => [])
    const now = clips.find((clip) => clip.id > model.ended)
    return h.section(
      h.p.key("status").attr("role", "status").children(AsyncResult.match(h.queries.clips, {
        onInitial: () => "Connecting",
        onFailure: () => "Live updates stopped. Reload the page.",
        onSuccess: ({ waiting }) => waiting ? "Reconnecting" : "Live"
      })),
      now && h.div.key("player").onMount(Player(now).pipe(Mount.map((id) => Msg.Ended({ id })))),
      h.ul.key("clips").children(clips.map((clip) => h.li.key(String(clip.id)).children(clip.video)))
    )
  }
}).pipe(Component.provide(LiveClips.layer))

export const start = (node: Element, room: string, services: Layer.Layer<Server | Widgets>) =>
  Effect.runFork(Layer.launch(
    BrowserHost.mount(Page, { room }, node, { key: node.id }).pipe(Layer.provide(services))
  ))
```

`ended` belongs to one room, whose ids start at 1. If the room can change while the page is mounted, as a property on a custom element can, store the room beside `ended`, count from 0 when they differ, and set `dropPrevious: true` on the `clips` entry. Without it the old room's list stays until the new one answers, and its first clip plays again.

## Prove the drop and the kept player

The fake socket drops on command, and the fake widget replaces the node it gets. In the DOM, check that the last list stays up while reconnecting, that the player is the same element with one creation across a clip change, a drop and an unreadable frame, and that unmounting destroys it. Then mount again: the page must outlive its last clip, and unmounting must close a socket that is still live.

```ts
// src/live.check.ts
import { strict as assert } from "node:assert"
import { Effect, Fiber, Layer } from "effect"
import { Server, start, Widgets } from "./live.js"

class FakeSocket {
  static readonly all: Array<FakeSocket> = []
  onmessage: ((event: { data: string }) => void) | null = null
  onclose: (() => void) | null = null
  closed = false
  readonly at = performance.now()
  readonly url: string
  constructor(url: string) { this.url = url; FakeSocket.all.push(this) }
  push(...videos: Array<string>) {
    this.onmessage?.({ data: JSON.stringify({ clips: videos.map((video, i) => ({ id: i + 1, video })) }) })
  }
  close() { this.closed = true }
}
Object.assign(globalThis, { WebSocket: FakeSocket })

const log: Array<string> = []
let end = () => {}
const services = Layer.merge(
  Layer.succeed(Server, Server.of({ ws: "ws://test" })),
  Layer.succeed(Widgets, Widgets.of({
    create: (host, onEnded) => {
      log.push("create")
      host.outerHTML = "<b>widget</b>"
      end = onEnded
      return { load: (video) => { log.push(video) }, destroy: () => { log.push("destroy") } }
    }
  }))
)
const until = async (test: () => boolean) => {
  const stop = Date.now() + 5000
  while (!test()) {
    assert.ok(Date.now() < stop, `timed out: ${log.join()} ${document.body.innerHTML}`)
    await new Promise((resolve) => setTimeout(resolve, 5))
  }
}
const node = document.body.appendChild(document.createElement("div"))
node.id = "page"
const list = () => [...node.querySelectorAll("li")].map((li) => li.textContent).join()
const status = () => node.querySelector("[role=status]")?.textContent

const page = start(node, "a b", services)
await until(() => FakeSocket.all.length === 1)
assert.equal(FakeSocket.all[0]!.url, "ws://test/live?room=a%20b")
FakeSocket.all[0]!.push("one", "one", "two")
await until(() => log.length === 2)
const player = node.querySelector("section > div")
assert.ok(player)

end()
await until(() => log.length === 3)
const dropped = performance.now()
FakeSocket.all[0]!.onclose?.()
await until(() => status() === "Reconnecting")
assert.equal(list(), "one,one,two")
await until(() => FakeSocket.all.length === 2)
assert.ok(FakeSocket.all[1]!.at - dropped > 150, "the retry must back off")
FakeSocket.all[1]!.push("one", "one", "two", "three")
await until(() => status() === "Live" && list() === "one,one,two,three")
end()
await until(() => log.length === 4)
assert.equal(node.querySelector("section > div"), player)
FakeSocket.all[1]!.onmessage?.({ data: "not json" })
await until(() => status() === "Live updates stopped. Reload the page.")
assert.equal(list(), "one,one,two,three")
assert.equal(node.querySelector("section > div"), player)
assert.equal(player.innerHTML, "<b>widget</b>")
assert.deepEqual(log, ["create", "one", "one", "two"])

await Effect.runPromise(Fiber.interrupt(page))
assert.equal(log.at(-1), "destroy")
assert.equal(node.childElementCount, 0)

const again = start(node, "a b", services)
await until(() => FakeSocket.all.length === 3)
FakeSocket.all[2]!.push("one")
await until(() => log.at(-1) === "one")
end()
await until(() => log.at(-1) === "destroy")
assert.deepEqual([status(), list()], ["Live", "one"])
assert.equal(FakeSocket.all[2]!.closed, false)
await Effect.runPromise(Fiber.interrupt(again))
assert.deepEqual(FakeSocket.all.map((socket) => socket.closed), [true, true, true])
console.log("ok: list and player kept through a drop and a bad frame, all released")
```

Compile both files with DOM types under strict NodeNext settings and `exactOptionalPropertyTypes`, then run the check in the jsdom environment [mounted.md](mounted.md) describes. The fake proves the client's half. Before release, also drop a real connection in a browser, and load the real widget there: jsdom runs neither.
