# Running `.ts` with `node`

`node file.ts` erases type annotations and runs what's left — no flag on Node 24 or 26, no warning printed, no type check, and no `tsconfig.json` read (so no `paths`, no `target`). Anything that needs *code generated* rather than erased is a `SyntaxError` at load. Reproduced on **Node v24.24.0** and **Node v26.15.1** with **tsc 7.1.2** (`linux/x64`, 2026-12-25); the symlinked workspace package on 24.22.2 only. Docs: `typescript.html#type-stripping`.

## Rejected at load
| Source | Error |
|---|---|
| `enum Color { Red }` | `ERR_UNSUPPORTED_TYPESCRIPT_SYNTAX` — enum |
| `namespace N { export const a = 1 }` | same — namespace (a `declare namespace` is erased and runs) |
| `constructor(private x: number)` | same — parameter property |
| `c.tsx` | `SyntaxError: Unexpected token '<'` — no JSX |
| a `.ts` file under `node_modules` | `ERR_UNSUPPORTED_NODE_MODULES_TYPE_STRIPPING`, judged on the real path: a workspace package symlinked into `node_modules` runs, while one copied there (or run with `--preserve-symlinks`) needs a build step. From 26.14, `--experimental-strip-private-modules` lifts it for packages with `"private": true`, for local development only; Node 24 rejects the flag (`bad option`) |

`--experimental-transform-types` accepts enums and the rest on Node 24, with an `ExperimentalWarning`; Node 26 removed it (`bad option`), so a file that needs it doesn't run there at all. Replacing the enum with an `as const` object keeps the file strip-only on both.

## Rejected at link
- **A type imported without `type` is a missing export.** `import { User, make } from './types.ts'` where `User` is an interface: `SyntaxError: The requested module './types.ts' does not provide an export named 'User'`. `import { type User, make }` runs.
- **The specifier carries `.ts`.** `import './types'` is `ERR_MODULE_NOT_FOUND`; `import './types.ts'` loads.

## Move all of it to `tsc`
`erasableSyntaxOnly` + `verbatimModuleSyntax` + `allowImportingTsExtensions` (needs `noEmit`) under `module: "nodenext"` make the typecheck gate report the strip-only rows before `node` does — verified, each file got its error: `TS1294` for enum, namespace and parameter property, `TS1484` for the untyped import, `TS2835` for a specifier with no extension. Where they sit among the rest of the tsconfig is the `typescript` skill's.
