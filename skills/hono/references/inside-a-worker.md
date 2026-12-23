<!-- Kru-authored, not upstream. Keep this file when the vendored SKILL.md is re-synced.
     Reproduced on hono 5.0.5 in workerd 1.20261217.1 through local Miniflare 5, compatibility date 2026-12-15 (2026-12-23). Not run on Cloudflare's network, which can normalize a URL before the Worker sees it.
     Sources: hono.dev/docs/api/hono, hono.dev/docs/api/context, hono.dev/docs/getting-started/cloudflare-workers, and src/hono-base.ts and src/middleware/mount at tag v5.0.5. -->

# Hono beside another framework in one Worker

The Worker's own `fetch` chooses by path and hands Hono the whole request:

```ts
// workers/app.ts
export default {
  async fetch(request, env, ctx) {
    const { pathname } = new URL(request.url)
    if (pathname === '/api' || pathname.startsWith('/api/')) {
      const { default: api } = await import('./api') // evaluated on the first /api request
      return await api.fetch(request, env, ctx)
    }
    return framework(request, env, ctx)
  },
} satisfies ExportedHandler<Env>

// workers/api.ts
import { Hono } from 'hono'

const app = new Hono<{ Bindings: Env }>().basePath('/api')
// routes, notFound, onError
export default app
```

## Paths

- **Give the app the prefix with `basePath`.** `app.fetch` passes the full URL and strips nothing, so an app without it answers 404 to everything.
- **Match the bare prefix as well as `/api/`.** `startsWith('/api/')` alone sends `/api` to the other framework.
- **Decide who answers an unknown path under the prefix.** Hono does by default, with its own 404, and the other framework never sees the request. To hand it back: `app.notFound((c) => framework(c.req.raw, c.env, c.executionCtx as ExecutionContext))` (Hono's own type is narrower than Cloudflare's, hence the cast). That fails with "Body has already been used" once a middleware or handler has read the body.
- **Put access checks in Hono middleware.** The Worker compares the raw path and Hono decodes letters before it matches, so a check here on `/api/admin/` is skipped by `/api/%61dmin/`, which still runs the route. The *Guards* section of [`routing.md`](routing.md) covers the encodings a Hono guard can miss. An encoded prefix (`/%61pi/…`) goes to the other framework, so its routes need their own checks.
- **Set `notFound` and `onError` on the app `basePath()` returns, the one you export.** `basePath()` returns a new app, and a `notFound` set later on the original doesn't reach it.

## What reaches the handler

- `c.env` is exactly the second argument and `c.executionCtx` the third. Pass both. Without `ctx`, reading `c.executionCtx` throws and the route returns 500, on the first route that calls `waitUntil`.
- To give the app less than all bindings, pass a smaller object as `env` and type `Bindings` as that object.

## Errors

- **Report from `app.onError`.** Hono turns a thrown error into its own response, so a `try/catch` or an error reporter around `app.fetch` sees a normal 500.
- **`await` the call.** With a synchronous handler `app.fetch` returns a `Response`, not a Promise, so `.catch()` on it throws.
- **Handle a failed `import()` in the Worker.** `onError` can't see it, and later requests fail the same way.

## Loading on demand

- A static import of the API anywhere in the entry's graph loads it at startup again. Import only types from it there.
- Two concurrent first requests evaluate the module once.
- The module's top level still runs as global scope: `fetch`, timers and random values there fail with "Disallowed operation called within global scope". Create them inside a handler.

## The other way round

When Hono is the entry and holds the other app, use `app.all('/legacy/*', mount(handler))` with `mount` from `hono/mount`. `mount` strips the prefix (`/legacy/x` arrives as `/x`), passes `env` and `ctx`, and the mounted app's 404 is final.
