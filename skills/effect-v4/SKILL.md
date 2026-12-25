---
name: effect-v4
description: "Effect v4 (effect package, not v3): typed failures, retries, resource cleanup, interruption and tests in TypeScript, and Effect inside a Cloudflare Durable Object. Pair with effect-ui for effect/ui components."
user-invocable: false
---

Reproduced on **`effect@4.2.2`** (npm `latest`, 2026-12-25) with Node 24 and TypeScript 7.0.2. Re-verify after a minor bump.

## Draw the retry boundary around one repeatable operation

Check the target workspace's resolved major against the [v4 guide](https://github.com/Effect-TS/effect/blob/effect@4.2.2/LLMS.md). In a v3 workspace treat migration as separate work. Read the installed `Effect` signatures before borrowing a recipe across majors.

Start with the failure the caller can recover from. Model it as a tagged value in the error channel of `Effect.Effect<A, E, R>`. At a promise boundary use `Effect.tryPromise({ try: (signal) => ..., catch: ... })` so the factory starts the request per attempt and receives the abort signal. Map rejection to a domain error in `catch`. Keep a programming defect visible and let interruption stop the work.

- **Repeat the work.** Constructing a promise once and wrapping it on each retry observes the same rejection. Defer each attempt. For a write with an unknown outcome, establish idempotency or reconcile the result before repeating it.
- **Decide what survives a retry.** Put `Effect.retry` outside `Effect.acquireUseRelease` to release a lease before reacquiring it. Move the retry inside the use phase only if the same lease remains valid. Acquire once per intended lifetime, and run at the boundary that owns cancellation.
- **Bound the policy.** Select transient tags with `while`. Two retries allow three attempts. Give remote retries a delay policy appropriate to the service. The immediate retries in the [executable test](attempts.md) make the order easy to inspect.

## Prove the lifetime

Record acquisition and release in order. A balanced count alone also passes when the previous lease is still held during the next acquisition. Check eventual success, exhaustion, permanent failure and a defect. For interruption, signal from inside use with `Deferred`, interrupt the child fiber only after that signal and inspect the exit and finalizer record. `Fiber.interrupt` succeeds with `void` in v4 (v3 gave the exit), so read the exit with `Fiber.await`. Bound the test from outside so a missing signal fails the run.

## Run Effect in a Durable Object

Read [durable-object.md](durable-object.md) before Effect code goes in a Durable Object class: one runtime per object built from its storage, hibernating WebSockets, and what keeps an idle object awake and billed. It also settles `@effect/platform-cloudflare`: when it fits, and which npm tag to install.
