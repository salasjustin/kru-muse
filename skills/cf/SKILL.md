---
name: cf
description: Run and troubleshoot Cloudflare's `cf` CLI and `cloudflare.config.ts` projects — local dev with the Vite plugin and Vite+, previews, deploy, and resources (DNS, zones, D1, KV, R2) — plus the Wrangler to `cf` command and config map and `cf migrate` for a project moving off Wrangler.
user-invocable: false
---

<!-- vendored from `cloudflare/skills` main:skills/cf-cli @ 04b31ba (Apache-2.0; LICENSE kept; `user-invocable: false` added to frontmatter).
     the Cloudflare CLI skill: backs the `cloudflare-builder` seat's CLI/config surface. `cf` 1.x is GA
     since 2026-12-08.
     deviations, re-applied on re-sync: the `## Skill feedback` section and `references/skill-feedback.md`
     left out (a seat can't get the user's approval for the public issue it drafts), and the lines that tell the user
     to edit their own `AGENTS.md`; the Vite+ docs row added; the intro paragraph and
     `## Choose the CLI for this project` rewritten (a Wrangler project moves with `cf migrate` only when the
     user asks, where upstream advises migrating); `### Command and config map`, `### Wrangler-to-cf migration traps` and `## A command cf does not cover` added; the Node.js requirement line and the description rewritten.
     the rest is verbatim upstream.
     renamed from `skills/wrangler` on 2026-12-10.
     re-sync: re-download skills/cf-cli/ (SKILL.md + references/) from the cloudflare/skills repo. -->

# Cloudflare CLI (`cf`)

`cf` is Cloudflare's command-line interface for the public Cloudflare API (2,900+ commands, most generated from API schemas) and for Workers projects: a typed `cloudflare.config.ts`, Vite 8 with Rolldown through `@cloudflare/vite-plugin` 2.0, and Build Output v1. Version 1 is generally available; commands, configuration, and Build Output can still change between releases, so check the installed version and the docs before relying on an unverified command.

**Prefer retrieval over pre-trained knowledge.** Describe the task to `cf cli search`, inspect the match with `cf schema` or `--help`, and preview with `--dry-run` before running a command you have not verified.

Docs index: https://developers.cloudflare.com/cf/llms.txt

## Documentation

| Topic | Page |
|-------|------|
| Install, sign in, credential and account selection | https://developers.cloudflare.com/cf/get-started/index.md |
| First Worker with `cf init`, `cf dev`, `cf deploy` | https://developers.cloudflare.com/cf/get-started/first-worker/index.md |
| Find, create, and delete resources from the terminal | https://developers.cloudflare.com/cf/get-started/resources/index.md |
| `cf` for Wrangler users | https://developers.cloudflare.com/cf/wrangler/index.md |
| Migrate a Wrangler project with `cf migrate` | https://developers.cloudflare.com/cf/wrangler/migrate/index.md |
| Wrangler-to-`cf` command and config reference | https://developers.cloudflare.com/cf/wrangler/reference/index.md |
| Develop, build, and deploy; modes and previews | https://developers.cloudflare.com/cf/projects/index.md |
| Typed `cloudflare.config.ts` | https://developers.cloudflare.com/cf/projects/cloudflare-config/index.md |
| Vite+ on Workers (Vite, formatting, lint, type check, tests) | https://developers.cloudflare.com/workers/vite-plugin/vite-plus/index.md |
| Using `cf` with coding agents (safety rules) | https://developers.cloudflare.com/cf/agents/index.md |
| CI, API tokens, unattended authentication | https://developers.cloudflare.com/cf/ci/index.md |
| Environment variables | https://developers.cloudflare.com/cf/environment-variables/index.md |
| Find slow or expensive D1 databases and queries with `cf sql query` | https://developers.cloudflare.com/d1/observability/find-expensive-queries/index.md |

## FIRST: check installation and sign in

```bash
npm install --global cf@latest   # installs two equivalent commands: `cf` and `cloudflare`
cf --version
cf auth whoami
```

- Requires a current Node.js release (the latest LTS releases and the latest active release). Bun is not supported, and a `cloudflare.config.ts` project fails to load there.
- If `cf` is already installed, update it in place with `cf self-update`.
- If another tool named `cf` is on your `PATH`, use `cloudflare` instead — the package installs both commands.
- `cf auth login` prints a link and a one-time code, then opens the browser. On a remote machine, over SSH, or in a container, add `--no-browser` so `cf` only prints the link; approve it from another device. Add `--force` to sign in again.
- `cf` keeps its own credentials and does not reuse a Wrangler login.
- Unattended agents and CI cannot complete `cf auth login` — set `CLOUDFLARE_API_TOKEN` instead (see https://developers.cloudflare.com/cf/ci/index.md).

## Find commands

```bash
cf cli search "create a DNS record"   # local, no credentials; quote the whole task; up to 5 JSON matches
cf schema d1 create                   # API request shape: method, path, params, body fields
cf docs search "proxy a DNS record"   # search live Cloudflare docs (no login required)
cf <command> --help                   # arguments and options (e.g. cf deploy --help)
```

`cf cli search` takes the task as one argument — unquoted words after the first are parsed as unknown commands. `cf schema` covers generated API commands; for command arguments and options use `--help`.

## Read output

- Results are JSON on standard output; status messages and errors go to standard error, so piping to `jq` or redirecting needs no extra flags.
- Lists print one JSON array page; paging options differ per command — check `--help`.
- A failed command exits non-zero and prints the error to standard error.

## Run commands safely

- **Preview first.** `--dry-run` prints the request as JSON without sending it, and needs no credentials.
- **Check for aborted deletes.** In a non-interactive session, a destructive command without `--force` prints `Aborted.` to standard error, makes no change, and exits with status `1`.
- **Review Worker delete flags.** For `cf workers delete`, `--force` only skips the confirmation prompt; `--delete-with-references` allows deleting a Worker that other Workers still reference. Pass `--delete-containers --force` non-interactively to also remove owned Container applications.
- **`--local` is limited.** It works for KV keys, D1 databases (`cf d1 raw`, `cf d1 migrations list|apply`), and R2 objects; other commands (including `cf d1 query`) return an error instead of calling the API.

## Choose the CLI for this project

A Cloudflare-deployed product uses `cf` and Vite+ for new work. Wrangler stays supported for a project that already uses it, and the migration below is how it moves.

- **`cloudflare.config.ts` exists:** use `cf`.
- **No Cloudflare configuration file:** use `cf`. Run `cf init` for a new Worker (it generates the Vite+ toolchain: `vp` scripts for checks, formatting, and tests alongside `cf dev`, `cf build`, and `cf deploy`); in an existing app with no Cloudflare configuration, `cf init .` detects supported frameworks and configures them. Do not install Wrangler or create a Wrangler configuration file.
  - For a new JavaScript or TypeScript Worker on Vite+ 1.7.0 or later, inspect `package.json` and `vite.config.ts` and complete only missing steps in the [`@cloudflare/oxlint-config` setup](https://github.com/cloudflare/oxlint-config#vite). Preserve existing lint setups, Workers logging, and the generated entrypoint. Run the generated `check` script.
- **`wrangler.jsonc`, `wrangler.json`, or `wrangler.toml` exists, and no `cloudflare.config.ts`:** the project is mid-migration, which is not a defect. Keep its Wrangler `dev`/`build`/`deploy` working. Run `cf migrate` only when the user asks to move the project; then follow the [migration guide](https://developers.cloudflare.com/cf/wrangler/migrate/index.md): `cf migrate --dry-run`, then commit or stash everything, then `cf migrate`, then resolve every `TODO(@cloudflare)` comment in the generated `cloudflare.config.ts`, move `package.json` scripts and CI steps that call `wrangler dev`, `wrangler deploy` or `wrangler types` to `cf`, and verify with `cf build` and `cf deploy --dry-run`. Do not run `cf init .`, `cf dev`, `cf build`, or `cf deploy` there before migrating: they offer to run `cf migrate` (in a non-interactive session they stop without changing files), and accepting that prompt migrates the project unasked. `cf` resource commands (DNS, zones, storage) are fine alongside it. Never add Wrangler to a new project.
- **A legacy project the user is not ready to migrate:** use the project's installed Wrangler version for its commands, and find the `cf` equivalent for anything new through the [Wrangler to cf reference](https://developers.cloudflare.com/cf/wrangler/reference/index.md).

Product documentation often shows only Wrangler commands and `wrangler.jsonc` configuration. In a `cf` project, treat those as tasks to translate, not commands to run. Use one CLI per project; the only exceptions are the one-off commands covered under [A command `cf` does not cover](#a-command-cf-does-not-cover). For Wrangler equivalents, use the [Wrangler to cf reference](https://developers.cloudflare.com/cf/wrangler/reference/index.md) or `cf cli search`.

### Command and config map

`cf migrate` writes `cloudflare.config.ts` from the Wrangler file. The mappings a task most often needs:

| Wrangler | `cf` |
| --- | --- |
| `wrangler dev` / `wrangler deploy` | `cf dev` / `cf deploy` (build runs through `cf build`) |
| `wrangler secret put NAME` | `cf workers secrets update NAME --worker <WORKER_NAME>` (interactive; in CI add `--type secret_text` and pipe the value on stdin); for several at once, `--secrets-file` on `cf deploy`, `cf previews deploy` or `cf workers versions create` |
| `wrangler tail <WORKER>` | `cf observability tail --worker <WORKER>` (Workers Logs must be on) |
| `wrangler versions` / `wrangler deployments` | `cf workers versions` / `cf workers deployments` |
| `name`, `main`, `compatibility_date`, `compatibility_flags` | `worker.name`, `worker.entrypoint`, `worker.compatibilityDate`, `worker.compatibilityFlags` |
| `vars` / `secrets.required` | `bindings.text()` or `bindings.json()` / `bindings.secret()` |
| `d1_databases`, `kv_namespaces`, `r2_buckets`, Hyperdrive and other bindings | the matching `bindings` builder |
| `triggers.crons` / routes | `triggers.scheduled({ schedule })` / `triggers.fetch({ pattern, zone })` |
| `durable_objects.bindings` | `bindings.durableObject({ worker, exportName })` (review each binding) |
| `migrations` | `worker.exports` (not converted; convert by hand) |
| `observability`, `limits`, `placement`, `workers_dev`, `preview_urls` | the same field on `worker`, camelCase |
| `env.<NAME>` | a `case` in `switch (ctx.mode)` (no environment merging) |

Build settings live in `vite.config.ts` for a Vite project (`resolve.alias`, `build.minify`, `publicDir`), not in `cloudflare.config.ts`. `site` is not supported: move it to Workers Static Assets. For every field, read the [Wrangler to cf reference](https://developers.cloudflare.com/cf/wrangler/reference/index.md) and the [programmatic configuration](https://developers.cloudflare.com/cf/projects/cloudflare-config/index.md) page; where a mapping is unclear, run `cf --help` or ask `cf cli search` rather than guess.

### Wrangler-to-cf migration traps

- **`keep_vars` has no `cf` equivalent:** `cf deploy` preserves secrets but drops dashboard-only `plain_text` and `json` vars. Declare non-secret vars in `cloudflare.config.ts` or move them to secrets.
- **No `--var K:V` on `cf deploy`:** compute per-deploy values (such as a release SHA) through `bindings.text()` in `cloudflare.config.ts` at build time.
- **Source maps and `cf build`:** `cf build` leaves `.map` files out of the partial manifest; `cf deploy` scans them in from Build Output.
- **`@cloudflare/vite-plugin` 2.x overrides `build.outDir`:** in a `cloudflare.config.ts` project, each Vite environment writes to `.cloudflare/output/v1/workers/<w>/{assets,bundle}`. Read the Vite environment's `build.outDir` rather than hardcoding `build/client` or `build/server`.
- **Disabling `observability.traces` does not keep path credentials out of Workers Logs:** `logs.invocationLogs` defaults to `true` and records `request.url` and `path` on every fetch, redacted only by the Tail ID heuristic (which a 32-byte base64url token can miss). Keep credentials out of request paths.

## A command `cf` does not cover

`cf` does not cover every Wrangler command. Search first (`cf cli search "<task>"`, then `cf <group> --help`); when no equivalent exists, run that one command with `npx wrangler`, passing the Worker name because Wrangler does not read `cloudflare.config.ts`. Do not add Wrangler to the project, and do not read the project's Wrangler credentials — `cf` keeps its own.

In a `cf` project, Worker versions, deployments, secrets, logs, and tail all have a `cf` form; see the [Wrangler to cf reference](https://developers.cloudflare.com/cf/wrangler/reference/index.md) before reaching for `npx wrangler`.
