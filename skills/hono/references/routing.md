<!-- Kru-authored, not upstream. Keep this file when the vendored SKILL.md is re-synced.
     Reproduced on hono 5.0.5 (npm `latest`, 2026-12-23), Node 24, with the default router unless a line names another.
     Sources: hono.dev/docs/api/routing, hono.dev/docs/api/hono, hono.dev/docs/middleware/builtin/method-not-allowed, hono.dev/docs/middleware/builtin/trailing-slash, the 5.0.1 and 5.0.2 release notes, and the router source at tag v5.0.5. -->

# Routing edge cases

Send each path you rely on through `hono batch`, the trailing-slash and percent-encoded forms included. Most failures below return an ordinary 200 or 404, so nothing logs them.

## Guards

- **Guard a subtree with `/admin/*`.** It matches `/admin`, `/admin/` and every path below that is spelled with a real `/`. `app.use('/admin', guard)` matches `/admin` only, so `/admin/` and `/admin/x` reach an `/admin/*` handler with no check.
- **Register a guard with `use`.** `app.post('/api/*', guard)` runs for POST alone, and a GET under `/api` passes.
- **Never decide on the raw URL.** Hono decodes letters before it matches: `/%61dmin/users` runs the `/admin/users` route, while `new URL(c.req.url).pathname` still reads `/%61dmin/users`. A check that compares the raw string is skipped by one encoded letter.
- **When a param route can reach what a guard protects, check the decoded param in the handler.** Beside `/files/:path{.+}`, both `use('/files/private/*', guard)` and a check on `c.req.path` are skipped by `/files/private%2Fx`, and the handler receives `private/x`. *Percent-encoding* below says why.

## Trailing slashes

`strict` is `true` by default, and only the app that receives the request counts: a sub-app's own `strict` is ignored once `route()` mounts it.

| Setup | `/a` | `/a/` |
|---|---|---|
| `get('/a')`, default | 200 | 404 |
| `get('/a')`, `strict: false` | 200 | 200 |
| `get('/a/')`, `strict: false` | 404 | 404 |
| sub-app `get('/')` mounted at `/a`, default | 200 | 404 |

- **With `strict: false`, register every route without a trailing slash.** The option takes one slash off the request and none off the route, so a route written `/a/` can never match. `c.req.path` loses the slash too.
- **To keep one canonical URL, use `trimTrailingSlash()` from `hono/trailing-slash` instead.** It redirects a GET or HEAD that would have been a 404. A POST to `/a/` stays 404, and a wildcard route that already answers `/a/` isn't redirected.

## Percent-encoding

Hono decodes twice. Routing, regex constraints and `c.req.path` see letters, spaces and non-ASCII decoded, with reserved characters (`/ ? # @ + : & = $ , ;` and `%`) still encoded. `c.req.param()` then decodes those too.

- **Write a space or a non-ASCII letter in a route as itself.** `/日本` and `/a b` match their encoded requests, and a route written `/a%20b` never matches. A reserved character matches only the spelling in the route: `/x@y` doesn't match `/x%40y`.
- **Validate the value `c.req.param()` returns** before it becomes a file path, an object key or part of an upstream URL. `/files/:name` receives `a/b` from `/files/a%2Fb` and `../x` from `/files/%2E%2E%2Fx`. A constraint doesn't stop this: `{[^/]+}` accepts `a%2Fb`, and the handler still gets `a/b`.
- **Don't decode a param again.** `%252F` arrives as `%2F`, and a second decode turns it into `/`. Malformed input such as `%ZZ` arrives unchanged.

## HEAD

- **A GET handler also serves HEAD.** It runs in full and Hono drops the body, so a counter, an email or a one-time token in a GET fires for a link checker too. `c.req.method` is `HEAD` there: a branch on `=== 'GET'` skips it.
- **For a cheaper HEAD, branch inside the GET handler.** `app.on('HEAD', …)` registers and never runs, and there is no `app.head`.

## 404 or 405

Hono answers 404 for a known path with the wrong method, OPTIONS included. When callers need the difference, register `app.use(methodNotAllowed({ app }))` from `hono/method-not-allowed` on the top-level app: a known path returns 405 with an `Allow` header, and an unknown one still reaches `notFound`. An OPTIONS request that nothing handles becomes 405 as well. Keep unknown paths in `notFound` rather than a `get('*')` catch-all, which makes every path known, so a POST to a mistyped URL returns 405.

## Route shapes that fail

- **Match a suffix inside the constraint**: `/:file{[^/]+\\.json}`. `/:id{[0-9]+}.json` registers on the default router and never matches.
- **Never name a param `__proto__`, and never put an optional param after a wildcard (`/files/*/:name?`).** The default router accepts both at registration, then rejects every request to the app, unrelated routes included, outside `onError`.
- **When the app picks its own router (`hono/tiny`, `RegExpRouter`), load the app in a test.** A shape that router can't match, such as an anchored constraint (`{^[0-9]+$}`) or a named group, throws `UnsupportedPathError` when the route is added. The default router and `hono/quick` accept those two.
