# Migrating to Vite+

Source: viteplus.dev `/guide/migrate`, `/guide/migrate-rules`, `/guide/upgrade-project`, `/guide/commit-hooks`, `/guide/ci`, `/guide/cache`, `/guide/github-actions-cache`, `/guide/monorepo` and `/guide/troubleshooting`, read 2026-12-25 against `vite-plus` 1.12.0. The repo's owner asks for a migration; a repo on Turborepo or Biome stays there until then.

## `vp migrate`

```bash
vp migrate                    # interactive, current directory
vp migrate <path>             # a target directory
vp migrate --no-interactive   # CI and agents; --strict exits 1 when the report has warnings
vp migrate --hooks --agent claude --editor zed   # one setup action each; --no-hooks, --no-agent, --no-editor skip
```

- **Before**: Vite 7+ and Vitest 4+ already (upgrade them first). It stops with no file changed when the repo uses `@cloudflare/vitest-pool-workers`, which has no Vitest 5 support (move to its successor, `@cloudflare/vitest-plugin` `^1.6.1`, with Cloudflare's codemod `@cloudflare/codemods vitest:pool-workers-to-vitest-plugin`), that plugin below 1.4.3, or electron-vite before 6. Run from the **workspace root**; a monorepo cannot migrate one member. `vp upgrade` first, so the global CLI has the current rules.
- **It does**: updates dependencies, rewrites imports (`vitest` → `vite-plus/test`), merges tool config into `vite.config.ts`, rewrites `package.json` scripts to `vp` commands, optionally sets up hooks and agent/editor files, and formats the result. It is idempotent: a second run on a migrated repo makes no diff.
- **After**: `vp install`, `vp check`, the repo's typecheck script, `vp test`, `vp build` (`vp pack` for a library), then review every changed manifest, config and lockfile. Most projects need manual fixes.
- **An existing Vite+ repo**: `vp migrate` upgrades the toolchain only. `--full` also redoes setup (hooks, editor, agent files, ESLint, Prettier, tsup, tsx).
- `vp migrate` pins `vite-plus`, aliases `vite` to `@voidzero-dev/vite-plus-core`, and pins `vitest` to the bundled version (`vp toolchain vitest`) in the package manager's overrides. A bot that bumps one without the others splits Vitest or Vite into two copies; keep the three together. Renovate has a `group:vitePlus` preset.

## Per tool

| Replaced tool | Path |
|---|---|
| ESLint, Prettier | `vp migrate` (optional migration) moves them to `vp lint` and `vp fmt`; `.oxlintrc*` and `.oxfmtrc*` merge into the `lint` and `fmt` blocks. Oxlint can keep a few critical ESLint JS plugins through `lint.jsPlugins`. |
| tsup, tsdown, tsx, ts-node, oxnode | `tsup`/`tsdown` → `vp pack` (options move into the `pack` block); `tsx` and friends → `vpx`. |
| lint-staged | rules move to the `staged` block; `vp migrate` converts them when no other hook policy owns the workflow. |
| Husky | **not converted**; `vp migrate` warns and leaves it. By hand, below. |
| lefthook, simple-git-hooks, yorkie | **left alone** with a warning, even with `--hooks`. By hand, below. |
| `tsc --noEmit` / type-check script | **stays**, in `package.json` and in CI: it is the repo's whole-project gate (`typescript` skill → *The typecheck gate*). `vp check` with `lint.options.typeAware` and `typeCheck` on joins it as the fast check. `tsc-files` has no entry in the docs; read `vp check --help` before replacing it. |
| Turborepo | the docs show **no migration command**. By hand, below. |
| Biome | the docs show **no migration command**. By hand, below. |

### Hook tools, by hand

1. Move the staged-file commands into `staged` in `vite.config.ts`.
2. Make the lifecycle script (`prepare`) run `vp config`.
3. Create `.vite-hooks/pre-commit` containing `vp staged`.
4. `vp hooks enable` (or `vp config`) installs the dispatcher and sets `core.hooksPath`; `vp hooks status` confirms.
5. Once it works, remove the old tool's config and dependency.

From Husky, an existing clone may keep `core.hooksPath` at `.husky`. When Husky files remain, `vp hooks enable --replace-husky` switches that clone, and the old hooks stop running; keep that flag out of lifecycle scripts.

### Turborepo, by hand

Read `vp run` against `turbo.json` task by task, and prove each with `vp run --dry-run -r <task>` (`--json` for the plan) before deleting anything.

| `turbo.json` | Vite+ |
|---|---|
| `tasks.<name>` | `run.tasks.<name>` with an explicit `command` |
| `dependsOn` | `dependsOn`: `'build'`, `'@pkg#build'`, or `{ task: 'build', from: 'dependencies' }` for the workspace dependencies' task |
| `inputs`, `outputs` | `cache.input`, `cache.output` |
| `env`, `globalEnv` | `cache.env`; `untrackedEnv` for variables the task needs but the cache ignores |
| `cache: false` | `cache: false` on the task |
| `turbo run build --filter=…` | `vp run -r build`, `vp run --filter '…' build` (pnpm filter syntax) |

A cached task runs in a clean environment (`vp build` and `vp test` report `VITE_*` and `NODE_ENV` themselves, so a plain build task needs no `cache.env` for them), so a variable the turbo task listed in `env` or passed through that does not reach `cache.env` or `cache.untrackedEnv` goes missing. `vp run` evaluates every workspace member's `vite.config.ts` to build the task graph, so a config factory that throws on missing env fails the entire `vp run -r` in CI. When wrapping a Next.js or Vercel build in a cached task, declare `VERCEL_*`, `NEXT_*`, `NOW_BUILDER`, and `*_TOKEN` in `cache.untrackedEnv` explicitly (Vite+'s default untracked list omits them). Remote caching: Vite+ has an experimental self-hosted remote cache (a Cloudflare Worker with D1 and R2, or a custom HTTP server) and a GitHub Actions cache; neither shares entries with developer machines yet. The reference Worker deployment supports public GitHub repos only, allows public cache reads and caches terminal logs with outputs (a private repo uses the GitHub Actions cache or a custom HTTP server); set `cache: { remote: false }` on a sensitive task. The docs name no equivalent for turbo's `boundaries`; check `vp run --help` before promising one.

### Biome, by hand

1. `vp lint` runs Oxlint (core ESLint rules and many community rules); port rule severities into `lint.rules` and per-area settings into `lint.overrides`. Rule names are Oxlint's, so map each by reading its docs (oxc.rs). Setting `lint.plugins` explicitly replaces Oxlint's default plugin set, so omitting `unicorn` silently disables every unicorn correctness rule (such as `no-thenable`, Biome's `noThenProperty` twin). Biome-recommended `noDangerouslySetInnerHtml` and `noDocumentCookie` map to Oxlint Restriction rules (`react/no-danger`, `unicorn/no-document-cookie`) that stay off until enabled explicitly.
2. `vp fmt` runs Oxfmt, a Prettier-compatible formatter. Expect a formatting diff against Biome's output; land the reformat as its own commit, with `fmt` options set first.
3. Biome GritQL plugins have no documented Oxlint counterpart. A custom rule is a JS plugin (`lint.jsPlugins`, written with `defineRule` from `vite-plus/lint/plugins`); until it is ported, keep the Biome rule the team relies on.
4. Remove `biome.json` and the `@biomejs/biome` dependency once `vp check` is green in CI.

## Upgrading `vite-plus`

`vp migrate` re-pins `vite-plus`, the `vite` alias and the `vitest` pin together. A manual bump reads the alias with `npm view vite-plus@<version> dependencies.vite`. The global CLI updates with `vp upgrade`; a local-only install updates through the package manager. The Vitest 5 breaking changes are in `/guide/vitest-v5`; read it before a bump that changes the bundled Vitest major.

A minor bump also moves Oxlint and Oxfmt, so `vp check` can report or reformat code that passed before: run `vp check --fix --continue-on-error` in the same change. Oxfmt now formats `.astro` and `.svelte` files itself; keep some out with `fmt.ignorePatterns`.

## CI

- GitHub Actions: `voidzero-dev/setup-vp@<exact version or commit SHA>` with `node-version` and `cache: true`, then `vp check` and the typecheck gate (`vp run typecheck`). Run the build and tests as `vp run <task>` where results should be reused: only `vp run` uses the task cache, a bare `vp build` or `vp test` never does. The `v1` tag no longer updates, and `vp migrate` rewrites exact `@v1` references.
- GitLab CI/CD and Azure Pipelines have `setup-vp` templates (pin the same ref twice).
- Reusing task results across runs is experimental (remote-cache caveats under *Turborepo, by hand*): the GitHub Actions cache saves `node_modules/.vite/task-cache` once per job; the remote cache fetches single entries and works on any CI provider.
- A registry mirror for the package manager that Vite+ downloads goes in `VP_PM_REGISTRY` or the user's `.npmrc`; `NPM_CONFIG_REGISTRY` and the project's `.npmrc` are ignored for that download.
- A fully offline CI installs `vite-plus` from a private registry through `.npmrc`; `/guide/ci` → *Offline CI* has the rest.

## Manual install, when `vp migrate` is not an option

`npm install -D vite-plus` (or the repo's manager), then the overrides: `vite` → `npm:@voidzero-dev/vite-plus-core@<core-version>` (the version `vp toolchain vite-plus-core` shows) and `vitest` → the version `vp toolchain vitest` shows, in `overrides` (npm, Bun), `resolutions` (Yarn) or `pnpm-workspace.yaml` (`vite@*`, `vitest@*`). With npm, a direct `vite` dependency takes the same alias or install fails with `EOVERRIDE`.
