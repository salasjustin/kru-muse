---
name: vite-plus
description: Vite+ (`vite-plus`, the `vp` CLI) — one `vite.config.ts` for dev, build, test, lint, format, tasks and staged checks. Use when a repo has `vite-plus`, `cf init` scaffolded it, or the task adopts or migrates to it. Turborepo's own config is `turborepo`'s.
user-invocable: false
---

From viteplus.dev (`/llms-full.txt`), the release notes and npm `vite-plus` **1.12.0** (latest, MIT, released 2026-12-24), read 2026-12-25; docs only, no command was run. The Cloudflare lines are from its `workers/vite-plugin/vite-plus` and `cf` pages, read 2026-12-12. The package bundles Vite 8 with Rolldown, Vitest 5.1.2, Oxlint, Oxfmt, tsdown and Vite Task; it needs Node `^22.18.0 || ^24.11.0 || >=26.0.0`. A command, flag or field this file does not show: `vp --help` or `vp <cmd> --help`, never a guess.

## Which toolchain is this repo on?

- **Vite+**: `vite-plus` in `package.json`, and a `vite.config.ts` that imports `defineConfig` from `vite-plus` and may carry `lint`, `fmt`, `test`, `run`, `staged` blocks; `.vite-hooks/` holds its Git hooks.
- **Turborepo / Biome**: `turbo.json`, `biome.json`. That repo stays on them until its owner asks to migrate, so a Vite+ change there is a proposal.
- **New project, or a repo on `cf` with no toolchain yet**: Vite+. `cf init` scaffolds it (below).

## One config

Every tool reads `vite.config.ts`. Import `defineConfig` from `vite-plus`, and Vitest APIs from `vite-plus/test`.

| Block | Tool | Notes |
|---|---|---|
| top level (`plugins`, `server`, `build`) | Vite 8 + Rolldown | standard Vite config |
| `test` | Vitest | |
| `lint` | Oxlint | `lint.options.typeAware` and `typeCheck` |
| `fmt` | Oxfmt | Prettier-compatible |
| `check` | `vp check` defaults | `check: { fmt: false }` skips a step |
| `run` | Vite Task | `run.tasks`, `run.cache` |
| `pack` | tsdown | library builds |
| `staged` | `vp staged` | pre-commit |

- The docs recommend against `oxlint.config.ts`, `.oxlintrc.json`, `.oxfmtrc.json` and `vitest.config.ts` beside it. `cf init` writes a `vitest.config.ts` for its Workers-runtime test; leave that one.
- Lint and format settings live in the **workspace-root** config. A package-level `lint`/`fmt` block is not recommended, and `vp check` ignores it. File- and package-specific rules go in `lint.overrides` and `fmt.overrides` (`fmt` options sit under `options`), with globs resolved from the root.
- A heavy plugin imported at the top of `vite.config.ts` loads on every command, `vp lint` included. Wrap it: `plugins: lazyPlugins(() => [plugin()])` (`lazyPlugins` comes from `vite-plus`), with the import inside the callback. The plugins still load whenever Vite actually runs. A dynamic import of a local module (`./vite.plugins.ts`) does not avoid the cost.

## Commands

| Command | Does |
|---|---|
| `vp dev` · `vp build` · `vp preview` | Vite dev server, production build (Vite 8 + Rolldown), preview of the build |
| `vp test` | Vitest, one run. `vp test watch` watches; `vp test run --coverage` |
| `vp check` | format, lint, type-check the linted files in one pass |
| `vp lint` · `vp fmt` | Oxlint (`--fix`, `--type-aware`; `vp lint src --fix`) · Oxfmt (`--check`; `vp fmt . --write` the whole tree; confirm the path form with `vp fmt --help`) |
| `vp pack` | library or standalone-executable build (tsdown). An app uses `vp build` |
| `vp run <task>` · `vpr` | `package.json` scripts and `run.tasks`, with caching and ordering |
| `vp staged` · `vp config` · `vp hooks` | staged-file checks; hook dispatcher setup |
| `vp env` | Node and package-manager versions (global CLI only) |
| `vp install` · `add` · `remove` · `update` · `dlx` · `exec` · `vpx` | package management through the repo's own manager; `vpx` also runs `.ts` files |
| `vp create` · `vp migrate` · `vp toolchain` · `vp cache clean` | scaffold · adopt · bundled versions · clear task cache |

`vp <cmd> --help` lists the rest; `vp` alone opens an interactive prompt.

**A built-in cannot be overridden.** `vp build` always runs the Vite build and never your `build` script; `vp run build` runs the script. The same holds for `dev`, `test`, `preview`, `lint`, `fmt`, `check` and `pack`. A project with a `test` script that does more than Vitest runs it with `vp run test`.

Without the global CLI, run through the package manager (`pnpm exec vp check`) or `package.json` scripts that call `vp`.

## `vp check`

- Set both `lint.options.typeAware: true` and `typeCheck: true`; `vp create` and `vp migrate` do. Type-aware rules and type checks then run through the bundled tsrs, on the files Oxlint lints. The repo's whole-project gate runs beside it as its own script (`vp run typecheck`): `typescript` skill → *The typecheck gate*. A `tsconfig` with `compilerOptions.baseUrl` is unsupported there; `vp migrate` tries a fix (`@andrewbranch/ts5to6 --fixBaseUrl`) and skips both options when it fails.
- Formatting fails first and stops the run. `vp check --fix` formats and applies lint fixes; `--continue-on-error` reports all three; `--no-fmt`, `--no-lint`, `--deny-warnings`, `--quiet` are the other switches.
- Flags go **before** file paths: `vp check --fix src/index.ts`.
- Config not picked up: `VP_SKIP_STATIC_CONFIG=1 vp check` makes it load the config through Vite.

## Tasks and cache (`vp run`)

- **Tasks in `vite.config.ts` are cached; `package.json` scripts are not.** `vp run --cache <script>` or `run.cache.scripts: true` caches scripts. A task name and a script name cannot overlap.
- A cached run gets a clean environment: only `PATH`, `HOME`, `CI` and a few more pass through; `GITHUB_*`, `*_TOKEN`, `NEXT_*` and color variables such as `FORCE_COLOR` do not. Declare variables the task reads in `cache.env` (they key the cache) or `cache.untrackedEnv` (visible, not keyed). `vp build` and `vp test` report `VITE_*` and `NODE_ENV` themselves, so a standard build task needs neither. A missing one makes the task behave differently from what you tested, and `package.json` scripts cannot declare either.
- `cache.input` and `cache.output` override the automatic file tracking: `input: [{ auto: true }, '!dist/**']`.
- Order: `dependsOn: ['build']`, `['@my/core#build']`, or `[{ task: 'build', from: 'dependencies' }]` for the same task in each workspace dependency.
- Selection: `-r` every package, `-t` a package and its dependencies, `--filter` (pnpm syntax, unions, `!` excludes), `-w` root. Runner flags precede the task name; arguments after it go to the task, with no `--` needed.
- Read a miss with `-v`; plan a run without running it with `--dry-run` (add `--json` for the plan; it shows the graph, not why a task missed). Concurrency is 4; `--concurrency-limit`, `--parallel`. A failing task kills the running ones; `--no-bail` lets the independent ones finish. `--if-present` exits 0 when no package has the task.
- At a workspace root `vp dev`/`build`/`preview`/`pack` ask which package; `vp -C apps/web build` names it, or set `defaultPackage` in the root config.
- CI cache reuse across runs (GitHub Actions cache, a self-hosted remote cache on Workers) is experimental, and the Workers reference deployment supports public GitHub repos only, allows public cache reads by default and caches terminal logs beside outputs (a private repo uses the GitHub Actions cache or a custom HTTP server); set `cache: { remote: false }` on a sensitive task.

## Build-time env validation

Validate build-visible environment variables and deploy config at build time through a Vite plugin during `vp build` rather than waiting until runtime. Check **presence and structural format only** (valid URL, JSON, bare domain, integer, allowed enum) — never inspect whether a key or URL belongs to a test, sandbox, or production environment (no test-key opt-out flags, key-prefix rejections, or `.includes("sandbox")` checks); credential mode is verified once when setting deployment config. Scope the plugin to real builds with `apply: 'build'` (so `buildStart` does not run on `vp dev`) and skip `process.env.VITEST` and framework typegen (`process.argv.includes('typegen')`); on cached `vp run` build tasks, declare every validated non-`VITE_*` variable in `cache.env` so `vp run`'s clean environment passes it through to the plugin at all and keys the cache on it. Reserve runtime fail-hard presence/format checks strictly for secrets bound outside the build shell (such as Worker runtime secrets). Illustration, not the rule: a plugin with `apply: 'build'` and a `buildStart` hook verifying `API_URL` is a valid `https:` URL and `FEATURE_MAP` parses as JSON without inspecting payment key prefixes.

## Hooks

`vp config` (run from `prepare`) installs the hook dispatcher; the project owns `.vite-hooks/pre-commit`, which runs `vp staged`; rules live in the `staged` block: `staged: { '*': 'vp check --fix' }`. `vp hooks status` shows whether the dispatcher is live. `VP_GIT_HOOKS=0` skips every hook for one command and stops `prepare`, `vp config` and `vp hooks enable` from reinstalling them. `vp staged` needs Node 22.22.1+ (or 24.11+) and Git 2.32+.

## Beside `cf` and `cloudflare.config.ts`

Source: Cloudflare's `workers/vite-plugin/vite-plus`, `cf/get-started/first-worker` and `cf/projects` pages.

- `cf init` makes a Vite+ project: `cloudflare.config.ts` (the Worker), `vite.config.ts` with the Cloudflare Vite plugin 2.0, `vitest.config.ts`, and `package.json` scripts `dev`, `build`, `deploy` (the matching `cf` commands) and `check`, `format`, `test`, `typecheck` (Vite+). `typecheck` runs `cf workers types` first, then the Vite+ type check; make its last step the whole-project gate (*`vp check`* above).
- In a `cloudflare.config.ts` project, `cf dev` and `cf build` hand the work to `vite` or `vp` when it uses Vite or Vite+. `cf build` and `cf deploy` run that build command, **not** the `build` script in `package.json`; a script with extra steps chains them itself: `"build": "tsc -b && cf build"`.
- Adopting Vite+ in an existing Workers project changes neither the Cloudflare config format nor the deploy command. A `cloudflare.config.ts` project keeps plugin 2.x and `cf deploy`; a `wrangler.*`-only project keeps `@cloudflare/vite-plugin@1` and its Wrangler scripts (`cf dev`/`cf build` offer `cf migrate` there, and plugin 2.x loads no Wrangler file), and moving it is the owner's call. Keep the repo's framework scripts, use `defineConfig` from `vite-plus`, and keep the `vite` alias and `vitest` override matched to the Vite+ release.
- Bindings, routes and compatibility settings stay in the Cloudflare config (`cloudflare.config.ts`, or `wrangler.*` mid-migration; `cloudflare-builder`'s); build settings (`resolve.alias`, `build.minify`) stay in `vite.config.ts`.

## Migrating

A repo's migration is its owner's call. `vp migrate`, per tool, and the by-hand paths for Turborepo, Biome and the hook tools: `references/migrate.md`. Load it when the task moves a repo onto Vite+, upgrades `vite-plus`, or edits CI around it.

## What it does not replace

- **The package manager**: `vp install` runs the repo's pnpm, npm, Yarn or Bun, detected from the repo. The lockfile and workspace file stay the manager's.
- **Node**: the global CLI manages Node (`vp env`); the project-local `vite-plus` package needs a Node already installed.
- **Deploy and Cloudflare config**: `cf deploy` and `cloudflare.config.ts`.
- **Vite plugins and framework config**: `reactRouter()`, `cloudflare()` and the rest stay in `plugins`.
- **`typescript` itself**: a typecheck gate that runs `tsc`, and code and tools that import it (declaration builds with `generator: 'tsc'`, `knip`, TypeDoc), keep it as a dependency.
- **Turborepo and Biome**: `vp run` covers task graphs and caching, and Oxlint and Oxfmt cover lint and format; moving off them is hand work, in `references/migrate.md`.
