# Routing — detected stack to seat and skill

The derivation tables, with three callers. **`skills/setup/SKILL.md`** runs them once over a repo and
writes the answers into that repo's block — that block is then the repo's routing, in prose, and
re-running the tables is what a block exists to retire. **`skills/roster/SKILL.md`** writes this file when
a seat is hired or retired, or a conditional skill authored. **`lead`** runs them where no block has
resolved them, or where a slice reaches a stack the block never covered. A repo whose block already
names the seat and its skills has this question answered — take the answer.

A row added or changed in a release ends with `since vX.Y.Z`, which a `setup` re-run compares with the sheet's stamp.

| Detected / needed | Specialist |
|---|---|
| Svelte, `@sveltejs/kit` — routes, `load`, form actions, hooks, endpoints (network boundary) | `sveltekit-builder` |
| React Router, `@react-router/*` / `react-router` — route modules, loaders, actions, middleware and typed context, fetchers (network boundary); v8, a repo on v7 stays on v7 | `react-router-builder` · since v0.273.0 |
| Next.js, `next` (App Router) — pages/layouts as fetch+compose, Server Actions, route handlers, caching, middleware (network boundary) | `nextjs-builder` |
| TanStack Start, `@tanstack/react-start` — file routes, `createServerFn`, server routes, middleware, loaders/`beforeLoad`, SSR/RSC (network boundary); also `@tanstack/react-router` routing in a Start-less SPA | `tanstack-start-builder` |
| Python — `pyproject.toml` / `.py`: an MCP server (the official `mcp` SDK), a library's public API, a CLI, packaging, or a red `ruff`/`mypy`/`pytest` gate | `python-developer` |
| A Vite plugin (a package exporting a `Plugin` for someone's `vite.config` — dev-server-only code, page script injection, dev endpoints), a stdio MCP server in TypeScript (`@modelcontextprotocol/server` / `@modelcontextprotocol/sdk`) incl. a Claude Code channel (`claude/channel`), or a small Node/TS library — the code and the package's own pnpm/TS/Biome/Vitest scaffold | `extension-builder` |
| A Node program a person, shell or scheduler runs — a CLI and its `bin`, a script, a queue worker, a cron job, a daemon: flags, stdout/stderr/exit codes, `--json`, stdin, env/config precedence, signals and clean shutdown (a worker that also serves HTTP splits at the process, per the Express rule below) | `node-developer` · since v0.244.0 |
| Zig — `build.zig` / `build.zig.zon` / `.zig` files: the build graph, allocators and ownership, error unions, `std.Io`, comptime, a red `zig build test` or `zig fmt --check` gate, cross-compiling | `zig-developer` |
| Hono, `hono` — an API: routes, middleware, validators, `onError`/`notFound`, streaming/SSE, the exported `AppType` + `hc` client (any runtime; the runtime's config, bindings and deploy stay with its platform seat) | `hono-builder` · since v0.195.0 |
| Express, `express` — an HTTP server: the app and `Router`, route paths, middleware order, the four-argument error handler, async errors, body parsing, static files, `trust proxy` (v4 and v5; the platform config around it stays with its platform seat) | `express-builder` · since v0.244.0 |
| UI written in **hono/jsx** — `hono` in `package.json` plus `.tsx` importing `hono/jsx` or `hono/jsx/dom`, or `jsxImportSource: "hono/jsx"`: server-rendered pages and components, client components, their CSS and client bundle | `hono-ui-builder` · since v0.194.0 |
| Go, `go.mod` serving a React SPA — `net/http` handlers/middleware, the JSON contract, embed + serve the built app, **and** the SPA's typed client/query hooks/route glue (whole request path) | `go-fullstack-builder` |
| React **component implementation** — pages/sections/interactive UI as props-in/callbacks-out `.tsx` (React Router, Next, TanStack Start, or Go-served repo) | `react-ui-builder` |
| Svelte **component implementation** — pages/sections/interactive UI as props-in/callbacks-out `.svelte` | `svelte-ui-builder` |
| **Vanilla custom element / shadow DOM** — an embeddable widget for a page the team doesn't control, a design system consumed by more than one stack, or a repo that already defines custom elements | `web-components-builder` |
| **Plain TypeScript DOM app** — UI written straight against the DOM (`document.querySelector`, `createElement`, `addEventListener` in `src/*.ts`, typically Vite), with no framework and no custom elements | `web-components-builder` · since v0.248.0 |
| A **rendered video** — motion graphic, changelog or release video, title card, explainer, kinetic type — built as a canvas film and delivered as an MP4 plus a scrubbable player HTML and poster; motion inside a shipped UI stays with the UI builders, ambient Veo video and p5.js art with the designer library. Planning, storyboarding or reviewing a film without building one is the `cinetic` skill, loaded where you are | `motion-designer` · since v0.329.0 |
| Sanity, `sanity` / `@sanity/*` / `next-sanity` | `sanity-builder` |
| Cloudflare Workers / Pages / `cf` CLI + `cloudflare.config.ts` (Wrangler only mid-migration) / bindings / D1 / KV / R2 / Durable Objects / Queues / framework-on-Workers adapter — the runtime and its config; the app logic running on it (settlement, ledger posting) is the framework builder's and each processor adapter is its rail's | `cloudflare-builder` · since v0.272.0 |
| slow page / CWV / caching / bundle (post-build) | `vercel-perf-optimizer` |
| Vercel platform-ops: deploy/CI-CD, env/secrets, `vercel.json`, Functions/edge runtime, Cron, domains, Firewall/WAF, AI Gateway, storage provisioning | `vercel-platform-engineer` |
| Fly.io platform-ops: `fly deploy` / `fly.toml`, the `Dockerfile`, Machines + scaling, Volumes, `fly secrets`, regions, private networking, MPG/Tigris provisioning | `fly-platform-engineer` |
| Postgres / Drizzle / Prisma / postgres.js | `postgres-architect` |
| Turso / libSQL — `@tursodatabase/*`, `@libsql/client`, `libsql`/`pyturso`/`tursogo`, or a feature needing a Turso Cloud database: driver, schema, migrations, queries, sync, tokens, Cloud databases/branches | `turso-specialist` |
| embedded SQLite — a local `.db` file the app opens directly (`better-sqlite3` / `node:sqlite` / `bun:sqlite`, Drizzle's `sqlite` dialect) | `sqlite-architect` |
| auth / login / signup / sessions / social-OAuth / SSO / `better-auth` · `@neondatabase/auth` — the **server + session** half | `better-auth-specialist` |
| payments / checkout / subscriptions / paywall or plan-gating / refunds / Stripe webhooks / Connect / `stripe` — the **server + money** half | `stripe-specialist` |
| PayPal or Venmo checkout / PayPal subscriptions + billing plans / order capture / refunds / PayPal webhooks / `@paypal/paypal-js` / `@paypal/paypal-server-sdk` — the **server + money** half | `paypal-specialist` |
| DAF gifts / Chariot DAFpay / `<chariot-connect>` / `react-chariot-connect` / `@chariot-giving/typescript-sdk` / Chariot grants / Chariot webhooks + event subscriptions — the **server + grant** half | `chariot-specialist` |
| Crypto payments or donations via NOWPayments / `@nowpaymentsio/nowpayments-sdk-nodejs` / `api.nowpayments.io` / pay-currency minimums + estimates / NOWPayments IPN callbacks — the **server + settlement** half | `nowpayments-specialist` |
| QuickBooks Online / `intuit-oauth` / Intuit OAuth connect / syncing settled payments, gifts or corrections into QuickBooks / reading its chart of accounts — the **adapter** half | `quickbooks-specialist` |
| Zapier integration / `zapier-platform-core` / `zapier-platform-cli` / `.zapierapprc` / Zapier triggers, actions or searches / REST-hook subscribe + unsubscribe endpoints / fanning an app event out to Zapier hooks — the **integration + its app endpoints** half | `zapier-specialist` |
| a **marketing page's words** — landing, home, pricing, feature or about: a new page or a redesign of a live one, before it reaches the designer or build, or one whose copy is placeholder or whose section order doesn't argue | `conversion-copywriter` → its deck goes to the **designer** via the PM, then the approved spec briefs the builder · since v0.330.0 |
| user research / flows / IA / in-product UX copy / brand marks / generated imagery / UI mockups | **not routed** — the **external designer**; arrives in the PM's design spec (`references/design-spec.md`) |
| design/landing/marketing/portfolio UI — **no system yet** | *UI from scratch*, Step 2 — **PM must attach approved design spec** before builders |
| UI feature or screen — **system exists** | PM's **approved design spec** → UI builder (*UI on an existing system*, Step 2) |
| a builder returned a **named gap** | the **PM**, with the token name it would need. No seat fills it, and no seat extends the system |
| correctness/quality review of a diff | `code-reviewer` — **only when the PM names it in the task**; not lead Step 4 |
| module/interface design, refactor with fuzzy boundaries, "where's the seam", coupling/testability | `architecture-reviewer` (design mode) or `skills/codebase-design/SKILL.md` on the main thread — **only when the PM names it**; not lead Step 4 |
| structural-integrity review on a change (boundary erosion, coupling drift) | `architecture-reviewer` (review mode) — **only when the PM names it** |
| rendered UI spec match, screen states, 1440/375 | `visual-reviewer` or `skills/visual-review/SKILL.md` — **only when the PM names it in the task**; not lead Step 4 |
| WCAG structural audit on a built page | `accessibility-reviewer` or `skills/accessibility-review/SKILL.md` — **only when the PM names it** |
| multi-screen UX flow audit | `ux-auditor` or `skills/ux-review/SKILL.md` — **only when the PM names it** |
| coverage sweep or fan-out across many files; repair a red/flaky suite; an exempt seat's logic-dense output; a repo with no testing conventions captured yet | `test-writer` |
| a **test or spec file** the slice's own red-green build writes | the behavior seat (Block D) |
| a standalone sweep, browser or harness **test file** the sheet gives its own lane | the sheet's lane owner, or `test-writer` when the sheet names none |
| repo tooling: pnpm workspaces/catalogs/lockfile · Vite+ (`vite-plus`, `vp`, the `lint`/`fmt`/`check`/`run`/`staged`/`test` blocks of `vite.config.ts`) · `turbo.json` monorepo task graph + caching · Biome/ESLint/Prettier lint+format · moving a repo onto Vite+ · wiring a new package into the graph · a custom loader or plugin kept in the repo, consumed only by the repo's own bundle (one shipped as its own package is `extension-builder`'s) | `toolchain-engineer` · since v0.273.0 |
| repo-wide TypeScript infrastructure: strict migration, monorepo project references, type-perf profiling | a general agent with the `typescript` skill loaded |
| a half-formed idea the PM wants grilled without committing to a record | **`skills/brainstorm/SKILL.md`** — grill like `brief`, write nothing until the user approves it |
| ambiguous or high-blast-radius change the PM wants stress-tested and written down before building | **`skills/brief/SKILL.md`** — load and run; not a seat you spawn |
| something the PM wants but doesn't want done now — "not yet," "remember this for later" | **`skills/todo/SKILL.md`** — load when the task is capture; mid-task it's your Step 4.5 `TODOS.md` capture |
| something *wrong* the PM wants recorded before it evaporates — a bug just hit, not being fixed now | **`skills/issue/SKILL.md`** — same; mid-task it's your Step 4.5 `issues/` capture |
| the PM wants to work what's parked or what's broken — the `TODOS.md` lines, the open defect files | **`skills/todos/SKILL.md`** / **`skills/issues/SKILL.md`** — each reconciles, scores, returns a batch as its result; the next task carries the pick. Mid-task you already read the store directly when a step needs it |
| the PM wants to know where efforts stand, or to pick one back up — the `plan/<effort>/brief.md` files | **`skills/briefs/SKILL.md`** — reconciles every brief's ticks; returns the pick list as its result |
| work too big for one context / needs a durable plan of record / decompose a spec into parallelizable slices | `planner` (Step 2.6) |
| **no specialist matches** | **return to the caller**, naming the seat it would need (*Handling gaps*); the general path only when the task approves it |

**Contested lanes — the tie-breaks the table can't hold.** Each seat's own definition states its half; read that rather than a copy, and reach for these when two rows look plausible:
- **A project seat that is a skill rides the plugin seat for its stack**: a lane the sheet gives to a skill under the repo's `.agents/skills/` (or legacy `.claude/skills/`, such as a `platform-tests` skill) goes to the plugin seat that carries that stack (`test-writer` for a tests skill), and the brief names `.agents/skills/<name>/SKILL.md` (or `.claude/skills/<name>/SKILL.md`) as the lane's rules to load. A project seat under `.claude/agents/` is dispatched by its own name.
- **Hono splits by what a route renders**: the route, middleware, validators and `AppType` = `hono-builder` · the page, layout and component modules it renders with `hono/jsx`, and `hono/jsx/dom` client components = `hono-ui-builder` · a file a route only serves (an image or other static asset, generated bytes — not the stylesheets and client bundle `hono-ui-builder` writes) stays with the route's seat, and the sheet lists such files by path.
- **Bundle config splits from build-tool plugins**: a UI seat that owns its own client bundle (today `hono-ui-builder`, and `web-components-builder` in a plain TypeScript DOM app) owns the client entry and that bundle's config; elsewhere the framework builder keeps the bundler config · a custom loader or plugin kept in the repo and consumed only by the repo's own bundle (an esbuild plugin that handles `?widget` or `?css` imports) = `toolchain-engineer`, and the UI seat consumes it; one shipped as its own package = `extension-builder`.
- **Hono splits like a framework on Workers**: the Hono app = `hono-builder` · Cloudflare config (`cloudflare.config.ts`, Wrangler mid-migration), bindings, D1 and `cf deploy` = `cloudflare-builder` (on Node/Bun, the image and deploy = `fly-platform-engineer`) · the code calling its `hc` client = that consumer's seat.
- **Express splits by what answers the request**: the app, routers, middleware, error handler and wire types = `express-builder` · a Hono app = `hono-builder` · a CLI, queue worker, cron job or daemon with no HTTP surface = `node-developer` (a worker that also serves HTTP splits at the process: the routes are `express-builder`'s, the drain loop and signals `node-developer`'s) · `fly.toml`, `vercel.json` and the image = the platform seat.
- **Client–server shared code goes to the server seat when it is the wire contract**: a `shared/` module of request and response types, schemas and error codes belongs to the seat that owns the server (`express-builder`, `hono-builder`, the framework builder), and the client seat imports it; a client-only helper in the same directory stays with the client seat, split by path on the sheet. A UI change that needs the contract to move goes back to the lead as the delta.
- **SQLite four ways, split by the driver**: an embedded `.db` file on `better-sqlite3`/`node:sqlite`/`bun:sqlite` = `sqlite-architect` · **D1** = `cloudflare-builder` (it's CF's SQLite) · **Turso/libSQL**, local, Cloud or synced = `turso-specialist` · a Postgres server = `postgres-architect`.
- **Vercel two ways**: app code = the framework builder · deploy/env/infra = `vercel-platform-engineer` · speed and caching-for-speed = `vercel-perf-optimizer`.
- **Three platform lanes, split by runtime shape, not by vendor preference**: Vercel = `vercel-platform-engineer` · the Workers runtime = `cloudflare-builder` · a **long-lived VM with a persistent disk** (a container that has to be a container, a background worker, scale-to-zero with state) = `fly-platform-engineer`. App code is the framework builder's in all three.
- **Copy splits by the route's job, not by the file**: a route that persuades someone who has not committed is `conversion-copywriter`'s (the pricing page). Wording and flows on product screens are in the **design spec** from the designer — the lead does not dispatch a copy seat for them. A page that already ships and reads badly → `skills/copy-editing/SKILL.md`; one that converts badly → `skills/cro/SKILL.md`.
- **Anything that renders** crosses *the UI seam* — see below. The domain seats (`stripe-specialist`, `paypal-specialist`, `chariot-specialist`, `nowpayments-specialist`, `better-auth-specialist`, the data seats) each name their handoff in a **Builder owns** line.
- **Payment rails, split by provider**: Stripe = `stripe-specialist` · PayPal/Venmo = `paypal-specialist` · Chariot DAF grants = `chariot-specialist` · NOWPayments crypto = `nowpayments-specialist`. A repo can run several, and a change touching each is one dispatch per rail — no provider's object graph, webhook vocabulary or idempotency mechanism transfers. The record they settle into (the order/donation row, the shared settlement math) is the data seat's and the framework builder's.
- **Accounting sits downstream of every rail**: posting a settled record into QuickBooks is `quickbooks-specialist`'s adapter; the queue, cron and OAuth routes that drive it stay with the platform seat and framework builder.
- **Zapier splits like accounting**: the app's own integration and the endpoints it calls are `zapier-specialist`'s; the queue firing the fan-out stays with the platform seat and the key a user pastes with the identity owner.
- **An email template belongs to the seat that sends it**: a React Email `.tsx` is the framework builder's, beside the `render()` and the send, not `react-ui-builder`'s. It renders once on the server into an inbox, never mounts in the app, and the token file's CSS variables never reach it.
- **Tooling config splits by what ships**: a standalone package's own `package.json`, `tsconfig.json`, `biome.json` (or its own `vite.config.ts` on Vite+) and Vitest config = `extension-builder` (they ship with the package) · a monorepo's workspace graph, Turborepo or Vite+ tasks, or an app repo's lint/format = `toolchain-engineer`. A React UI such a package shows inside an app is `react-ui-builder`'s.
- **Node splits by who calls it**: a person, shell or scheduler (a CLI, script, worker, daemon) = `node-developer` · another program that imports or loads it (a Vite plugin package, an MCP server, a library) = `extension-builder` · an HTTP request = `express-builder`, `hono-builder` or the framework builder. A CLI that wraps a library splits on the same seam: the `bin` and its contract are `node-developer`'s, the library's exports `extension-builder`'s.
- **Zig is the language of the artifact; its tests split by harness.** The Zig sources, `build.zig`, `build.zig.zon` and the `test` blocks = `zig-developer` · Bun suites under `tests/` that spawn the built binary, and TLA+ models checked against its protocol = `test-writer` (it runs whatever runner the repo's tests use; a TLA+ change that needs more than running the checker comes back to the lead as a gap) · the image and deploy that ship the binary = the platform seat. A binary that speaks ACP or acts as an MCP client is `zig-developer`'s code under the `acp`/`mcp` skills; an MCP *server* splits by language (TypeScript = `extension-builder`, Python = `python-developer`).
- **`web-components-builder`'s trigger is the consumer, not the markup**: UI inside a React or Svelte app stays with that stack's UI builder, and `hono/jsx` UI with `hono-ui-builder`. What no framework renders — a custom element, or a plain TypeScript app that drives the DOM itself — is this seat's.

## Conditional skills — the library choice inside a lane

Ambient craft — TypeScript, `tdd` + `testing`, UI patterns, modern CSS/HTML, Ark UI, motion — loads on
every dispatch in every repo, and a skill a seat *always* loads is already carried by that seat's own
line. What earns deriving is the **library choice inside a lane**, and what these skills catch is a
call that *succeeds* and returns wrong data.

**One table, three channels.** The answer reaches a seat in the brief, or on the `skills` line a
`skills/setup/SKILL.md` sheet writes into the repo's always-loaded docs; a seat that gets neither reads
`package.json` against the table below. Past one conditional, a seat carries a single *libraries*
section naming those three channels rather than a section per library, and keeps a named section only
for a library it has something of its own to say about — a seam that library bends
(`svelte-ui-builder` on Superforms), or a playbook with no skill to load (`react-ui-builder` on
TanStack Table). So adding a skill here is a row plus the skill, and the seat files hold still.

| Detected in the repo | Skill |
|---|---|
| `drizzle-orm` | `drizzle` |
| `@neondatabase/serverless` | `neon` — the driver seam beneath whatever ORM sits on it, so a Drizzle-on-Neon repo answers yes twice and the brief names both |
| `vite-plus` | `vite-plus` — carried by `toolchain-engineer`; `cloudflare-builder` loads it where a `cf` project builds on Vite+, and a repo with `turbo.json`/`biome.json` and no `vite-plus` answers no |
| `zod` | `zod` |
| `valibot` | `valibot` |
| `@conform-to/react` | `conform` |
| `react-hook-form` | `react-hook-form` |
| `effect` resolves to v4 in the target workspace | `effect-v4` · since v0.286.0 |
| Effect v4 with imports from `effect/ui` or its subpaths, or a task explicitly adopting Effect UI | `effect-ui` alongside `effect-v4` — Effect's own HTML/DOM UI framework, separate from React, Svelte and `@ui-sdk/*` · since v0.286.0 |
| `@ui-sdk/*` or a task explicitly adopting Vercel Labs UI SDK | `ui-sdk` — the repo has settled its primitive library (brownfield defers to `@ui-sdk/*` over ambient `ark-ui`, and a repo on Ark UI, Base UI or another shadcn base keeps its library unless adopting UI SDK). A shadcn repo on the UI SDK base answers yes here and at `components.json`, and the brief names both `ui-sdk` and `shadcn` · since v0.286.0 |
| Both `@ark-ui/*` and `@ui-sdk/*` in the target workspace, with no `components.json` or one on the UI SDK base | `ui-sdk` for new and moved components, `ark-ui` for the ones not moved yet — the repo is mid-move, so the brief for a move, or for a popup crossing the two libraries, names `skills/ui-sdk/references/migrate-from-ark.md` · since v0.302.0 |
| Binding a UI SDK primitive, replacing a slot or repairing a wrapper over `@ui-sdk/core` | `ui-sdk-primitives` — brief-named alongside `ui-sdk` when extending or repairing primitives/wrappers · since v0.286.0 |
| `xstate` | `xstate` |
| `@xstate/react` | `xstate-react` |
| `react-email` or `@react-email/*` | `react-email` |
| `vitest` | `vitest` — carried by the `testing` skill's discovery step, so every seat that writes a test reaches it |
| `@testing-library/react` or `@testing-library/svelte` | `testing-library` — carried by the same discovery step |
| `msw` | `msw` — carried by the same discovery step |
| `sveltekit-superforms` | `superforms` |
| `panda.config.*` or a `styled-system/` directory | `panda-css` |
| `lism-css` (or a `lism-css` stylesheet link) | `lism-css` |
| `@master/ui` (or a `@master/ui` stylesheet link, or `master-ui.json`) | `master-ui` — native HTML and CSS components for Master CSS; do not introduce it into a repo that already uses another component library · since v0.354.0 |
| `tailwindcss` | `tailwind` — v4, and `v3-lts` is a different product rather than a version behind, so the brief names the installed major |
| `components.json` | `shadcn` — the repo has settled its primitive library, and `ark-ui`'s reach-for section is where that rule lives. On the UI SDK base (`style` starts with `ui-sdk-`, which `npx shadcn@latest info` reports as `base: ui-sdk`) the repo also has `@ui-sdk/react`, so it answers yes twice, and the brief names both `shadcn` and `ui-sdk` |
| `@base-ui/react` | `base-ui` — a shadcn repo that `npx shadcn@latest info` reports as `base: base` answers yes twice, and the brief names both |
| `@tanstack/react-table` | **no kru skill** — the playbook ships in the installed `react-table` and `table-core` packages, and the brief names both `skills/` directories |
| `charm.land/bubbletea/v2` or `charmbracelet/bubbletea` (`go.mod`) · `ratatui` (`Cargo.toml`) · `textual` (`pyproject.toml`) · `ink` (`package.json`) | `tui-design` — the repo draws a terminal screen rather than printing to one |
| an ACP agent — `@agentclientprotocol/*` (`package.json`), `agent-client-protocol` (`pyproject.toml`), the `agent-client-protocol` crate (`Cargo.toml`), or hand-written `session/new` / `session/prompt` / `session/update` handling (a `src/acp/`) | `acp` — carried by `zig-developer`; the brief names it for any other seat building the agent side |
| an MCP client — `@modelcontextprotocol/*` (`package.json`), `mcp` (`pyproject.toml`), or hand-written `tools/list` / `tools/call` / `initialize` code that connects to servers (the repo's own MCP server is `extension-builder`'s or `python-developer`'s) | `mcp` — carried by `zig-developer`; the brief names it for any other seat writing the client |
| `@aws-sdk/client-s3` (or `@aws-sdk/s3-request-presigner`) with a Tigris endpoint (`t3.storage.dev`, `fly.storage.tigris.dev`), or, in a JS/TS repo (a `package.json`), a `fly storage` bucket's `AWS_ENDPOINT_URL_S3` + `BUCKET_NAME` secrets | `tigris` — carried by `fly-platform-engineer`; the brief names it for the seat writing the storage code, and a seat that gets none reads `package.json` and the env names against this row · since v0.241.0 |
| `@tigrisdata/storage` | **no kru skill** — Tigris's official agent skills at `github.com/tigrisdata/skills` cover it, and the brief names that repo; `@aws-sdk/client-s3` (the AWS JS SDK v3) beside it is still `tigris` |
| a surface code the repo doesn't own calls — a versioned `/api/v<n>` route, an `openapi.*` document, API keys the app mints, or webhooks the app sends | `api-design` — a surface rather than a library, so the brief names it for a slice that builds the first one, before any of these exists to detect |

**The TUI frameworks travel in sets**, and it's the framework that answers, not a companion: Bubble Tea brings `lipgloss` + `bubbles` (+ `huh`, `glamour`, `x/ansi`); Ratatui brings `crossterm` + `color-eyre` (+ `tui-textarea`, `ratatui-image`); Textual brings `rich` + `textual-dev`; Ink brings `@inkjs/ui` + `ink-testing-library`. A companion alone is a different answer — `rich` or `lipgloss` on its own is *formatted output* (`ui-patterns` → `reference/terminal-output.md`), `crossterm` on its own is raw terminal control, and neither is this skill.

Which seats carry each: `ROSTER.md` → *Reused, not owned*.

**Answered *yes* only.** The sheet holds what this repo *is*; a library it doesn't have is an absence.

**The answer outruns the seat that owns the conditional**, which is half of why it is written down: a
skill the boundary seats carry reaches a UI builder writing a schema in a component only once the repo
says it is on that library.
