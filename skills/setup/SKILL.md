---
name: setup
description: Derive this repo's kru sheet when `.agents/rules/kru.md` (or legacy `.claude/CLAUDE.md`) has no `<!-- kru v` stamp, or when the task says to derive, re-derive, or run the `prose` pass alone.
---

The plugin is the **fractional CTO**: one practice, carried across every engagement. What it cannot
carry is the engagement itself — this stack, this token file, this gate, this machine. Those are
**answers**, and a session that re-derives them every time pays twice: once reading the repo, and
again in the routing deliberation it spends reaching a conclusion this repo settled long ago.

This skill runs that derivation once and writes the answers into the repo's `.agents/rules/kru.md`
(with thin entry pointers for every harness; `${CLAUDE_PLUGIN_ROOT}/skills/setup/references/layout.md`).
**They arrive as prose in the repo's own voice** — the file belongs to the repo, and a section that reads as a foreign object is one a human
skips and a later hand-edit works around.

Two jobs: **derive this repo's answers**, and **leave its always-loaded file better than you found
it**. That file is what every session in the repo pays for on every turn, team or no team, and a repo
already carrying its own sediment does not get better because a good section was appended to it.

**The second job runs alone.** A file accretes between setups, and re-deriving a whole sheet to prune
it is a bigger hammer than the pruning needs.

| task scope | run |
|---|---|
| *(none named)* | this repo, both jobs — every step below |
| a repo path | both jobs, there |
| `prose` in the task | the pass alone — every step below not marked *full run*. Read the surface, run the bars over every line already in it, propose the cuts. |
| blank repo / greenfield | no manifest, lockfile or source to derive from — step 1b, then 1c–1e and steps 4–6 |

## Do

**A caller's write scope binds every file setup writes**; note each file it stops as you reach it, for
step 6's report.

### 0. Load the standard
**Load `writing-for-agents`.** Every line you write and every line you touch is always-loaded context
in every session in this repo — the strictest tier that standard governs. Its `SKILL-MECHANICS.md` is
skill-only and stays shut.

Completion: the standard is loaded.

### 1. Derive the sheet — *full run*
Read the repo. Every line **cites what it came from**: a line with no derivation is a guess, and a
re-run has no way to check it. On a re-run, read the existing stamp and run *Re-run*'s comparison
before this step writes anything: step 4 overwrites the stamp, and step 6's report uses the result.

| Field | Derive from | What it retires |
|---|---|---|
| seat pointers | the repo's dependency manifests and lockfile, run through **`${CLAUDE_PLUGIN_ROOT}/references/routing.md`** | that table, on every later session |
| project seats | `.agents/skills/*` (or legacy `.claude/skills/*`), `.claude/agents/*` | seats this plugin has no way to know exist |
| `skills` | the same manifests, run through **`${CLAUDE_PLUGIN_ROOT}/references/routing.md`** → *Conditional skills* | a seat reading `package.json` for its libraries on every dispatch — and the silence when a seat that never carried the skill writes against the library anyway |
| `tokens` | the design system's file, and the gate that closes it (hook config, test script) | a builder's hunt for the `## Design system` pointer — and the from-scratch design chain, since a system already exists |
| `screens` | whether this repo renders UI, and what starts its dev server | the screen passes and the PM's design-spec gate |
| `uncovered` | the source tree read against the seats the rows above named — every stack and path none of them owns | a nearby seat pressed into a stack it doesn't own |
| `test` | the runner, its command, and **what a run costs** | rediscovering the repo's testing conventions |
| `verify` | typecheck and lint commands: the whole-project typecheck gate (`typescript` skill → *The typecheck gate*) and the linter (`vp check` in a `vite-plus` repo, whose `vite.config.ts` `lint`/`fmt`/`staged` blocks and `.vite-hooks/` are then its config and hooks) | the behavior gate's generic form |
| `mcp` | the seats' **`${CLAUDE_PLUGIN_ROOT}/SOURCES.md`** rows (project-specific servers only, harness-neutral per `sheet.md`; local wiring checked in step 1c) | a seat reaching mid-run for a server this repo never enabled, and a dispatch spent finding that out |

**Cost is a field.** A runner that spawns a browser per test file, a suite that takes ten minutes, a
machine that swaps under a fan-out — none of it is knowable from the plugin, and it decides whether a
coverage sweep is a scoped run or a stalled one. Where a cost binds, write the bound. Under vitest
the per-file figure is already on disk: `node_modules/.vite/vitest/<hash>/results.json` holds
`{ results: [["<project>:<path>", { duration, failed }]] }` from the last run — test time only, no
startup, and files deleted since are still listed, so read it as a lower bound per file and an upper
bound on the file count.

Prefer a **project seat** over a plugin seat wherever the two overlap: a repo that wrote its own skill
for its own subsystem knows something the plugin does not.

**`${CLAUDE_PLUGIN_ROOT}/skills/setup/references/upstream-and-todos.md`** holds the lockfile-vs-pin comparison, the `pnpm outdated` run, and the inbox and todo lines with their fields. Open it when you run the derivation, before Completion.

Completion: every field carries a value with its derivation, or is absent — because this repo has no
answer for it, or because the repo's own docs already are the answer (step 2); every repo-held recipe a
plugin skill lacks has an inbox line; every package a major behind its skill's pin has a todo line, and
every other outdated one is on the catch-up line or its own major's. A line the write scope stopped
meets the criterion once it is named as a gap for step 6.

### 1b. Blank repo — grill, then deploy — *full run*
Nothing on disk answers step 1, so the PM's task carries the subject and stack, or setup grills one
round and **returns the frontier** for the next invocation. Load **`grilling`**; each round is one
numbered frontier with recommended answers — do not wait mid-run for replies that are not in the task.

When the task already settled all three — **what we are building**, **stack lanes**, **finalize** —
skip grilling and cite those decisions. Otherwise run **one round** per invocation, then return until
the task carries the answers.

When grilling is complete, **deploy the team**: 1c–1e and steps 4–6 as on a full run, each line citing
the decision it came from (shape in `sheet.md`).

Completion: the sheet holds the decided stack with its seats.

### 1c. Wire what the seats reach for — *full run*
A seat's source chain names an MCP server or a plugin, and both are enabled **per project** — so a repo
that never enabled one leaves that seat holding the tool names and none of the tools. Run
`claude mcp list` and `claude plugin list`, diff against what the step-1 seats reach for
(**`${CLAUDE_PLUGIN_ROOT}/SOURCES.md`**), and wire the gap.

**Scope is the server's blast radius, not habit.** A server encoding a fact about *this* project —
Sentry, Stripe, an auth provider, a queue — is project-scoped: `claude mcp add --scope local`, and
`claude plugin enable --scope project` (`--scope local` in a shared repo, so it stays out of the
commit). The cache is one shared copy, so a per-project entry costs a line of JSON rather than disk.
User scope is for a server genuinely reached from every engagement, and that set stays small — today
`kru`, `context7`, `typescript-lsp`, `chrome-devtools`. **Count the footprint before promoting one**:
a config byte-identical across twenty repos is the duplication the project rule prevents, not an
instance of it, and a server sitting in one repo's list out of twenty is a project fact wearing a
user-scope coat.

**The lead's board is user-scoped too.** The task tools it tracks work in ship off on newer models,
and their one switch is `CLAUDE_CODE_ENABLE_TODO_TOOLS=1` in `~/.claude/settings.json` → `env`. Check
`env`; unset, hand the user the line `${CLAUDE_PLUGIN_ROOT}/hooks/check-task-tools.sh` prints — it
lands on their next restart.

**`${CLAUDE_PLUGIN_ROOT}/skills/setup/references/mcp-wiring.md`** holds the three wirings that fail with no error — the bare server name a seat's tool list resolves, the allowlist entry tied to that prefix, the language server that ships no binary — and which transport to take. Open it before you register, move or enable a server or plugin.

Completion: every seat the derivation named can reach the source its row names, or the user has been
told which one it can't and what enabling it would cost.

### 1d. Grant what the team does on every run — *full run*
Two sets of actions repeat in every project, and each prompts until something grants it — with no
error and no log line, so the gap survives by being answered rather than noticed.

**`${CLAUDE_PLUGIN_ROOT}/skills/setup/references/grants.md`** holds the store grants at user scope (`additionalDirectories`, `Read`/`Edit`, the Bash `rm` rule), the cloud-session and `KRU_STORE_REPO` halves, the repo's gate commands in `.claude/settings.local.json`, the project `verify` skill's template, and the `.gitignore` line for `.claude/agent-memory-local/`. Open it before you write a grant, the `verify` skill or the `.gitignore` line.

Completion: every grant traces to evidence the derivation already produced, the `verify` skill
matches the sheet's line, is the repo's own or is named as a gap for step 6, the memory path is
ignored or named as a gap for step 6, and the report names what the team may now do unasked (step 6).

### 1e. Encode what the seats would otherwise be told — *full run*
**`${CLAUDE_PLUGIN_ROOT}/references/lint-rules.md`** is the catalog of seat rules a check can hold. Take the rows whose stack
step 1 found, diff each against the repo's own config (`biome.json` rules and `plugins`, or the `lint`
block of a Vite+ `vite.config.ts`, the `tsconfig`, `pyproject.toml`'s `[tool.ruff]`/`[tool.mypy]`, `.golangci.yml`, `vite.config.ts`'s `sveltekit({...})`),
and file each unwired row as a slice for its owner — a lint rule is the team's call, not the
user's, and setup's part ends at the filing. The report counts them in one clause.

Completion: every catalog row for this stack is wired, filed as a slice for its owner, or named as a
gap for step 6.

### 2. Read what the repo already says
Open the repo's `AGENTS.md`, `.agents/rules/*`, `CLAUDE.md`, `.claude/CLAUDE.md`, `.claude/rules/*`, nested member
`AGENTS.md`/`CLAUDE.md`, and `.agents/skills/*` (or legacy `.claude/skills/*`). That is the whole repo instruction surface, and reading it in one pass is the vantage
step 3 works from.

Completion: every repo instruction file and project skill is read.

### 3. The bars, and the pass
Seven bars. They govern **the line you add and the line already there alike** — which is what makes
this a pass over the file rather than an append to it.

1. **Only this repo could produce it.** A line that would read the same in any repo is a no-op paying
   rent: it changes no behavior against the default, and the model already had it from the plugin.
   The team's own identity is the standing example — `kru:lead` carries it, so a sentence
   introducing the team is a sentence the pointer already spent. **Keep the operative test and drop
   the frame around it**: a file describing itself or the surface it sits on — "everything here is
   loaded into every session", "this file holds X" — tells the reader what reading it already told
   them, and the operative test it wraps is the whole line.
2. **A meaning lives in one place.** Everything on this surface is loaded together, so a line
   repeated across two of these files is paid for twice and drifts from whichever copy is edited
   first. It binds *inside* a section as well as across files. A closing paragraph summarising the
   section's own bullets is the second copy — a charter section attracts three passes of it (the
   principle, the instruction, the rule of thumb), each reading load-bearing alone while only the
   bullets carry a distinct test. And prose beside a derived table stops where the table starts: a
   seats/stack table names the stack with versions and the manifest each came from, so the intro
   above it keeps only the product premise nothing else states.
3. **The environment is a source of truth; a line restating it is a cache.** A cache earns its load
   only when the lookup is expensive. `pnpm test` sitting in `package.json` is a one-file lookup and
   stays there — unless the line is adding what the file can't say (what the run *costs*). A **seat
   pointer** earns its line for the opposite reason: reaching it means running a routing table over
   the manifest, which is exactly the expensive lookup a cache is for.
4. **A pointer's wording is what fires it.** Front-load the leading word, name one trigger per
   branch, and cut identity the target already carries.
5. **Every line cites its derivation** — what makes it checkable on a re-run, and what makes a line
   that has gone stale findable at all. It binds every line *you* write; for a line already there,
   the test is whether it still matches disk.
6. **Reference only some branches reach sits behind a pointer**, so the lines every session needs
   stay legible.
7. **A gate is the statement; prose carries what nothing checks.** Where a type error, a lint rule, a
   resolve-time refusal or a tree-sweeping spec already enforces a boundary, that enforcement *is*
   the rule, and the line here is a second copy of it. Bar 3's twin one rung over: that one asks
   whether a **value** is cheap to look up, this one whether a **rule** is already enforced. Read it
   the other way too: a rule that is prose names what enforces it — the gate, the spec, the compile
   error — or says plainly that nothing does.

An always-loaded file is added to far more often than it is cut from, so its default state is
**sediment** — layers that settled because adding felt safe and removing felt risky. Run the bars
over every line already in it:

| Fails | Edit |
|---|---|
| reads the same in any repo (1) | delete the sentence whole |
| describes itself or the surface it sits on (1) | keep the operative test, cut the frame |
| states what another always-loaded file states (2) | keep the copy nearest the work, cut the rest |
| closes a section by summarising its own bullets (2) | cut the closer; the bullets carry the tests |
| narrates what a derived table beside it states (2) | cut back to the premise the table can't state |
| caches a one-file, one-command lookup (3) | cut it, unless it adds what the file can't say |
| names a doc without the branch that reaches it (4) | front-load the leading word, one trigger per branch |
| no longer matches disk (5) | re-derive it, or cut it |
| in-file reference burying the steps around it (6) | disclose it behind a pointer |
| restates what a gate, lint rule or compile error binds (7) | cut it; the enforcement is the statement |
| states a rule, names nothing that enforces it (7) | name the gate, or say plainly nothing checks it |

**What you keep is the whole point of the file**: the unwritten convention, the reason behind a
choice, the gotcha no config confesses, the one-way door, the ban whose cost is invisible at the call
site. Those are load-bearing however long they run — a paragraph earning its length is not sprawl,
and the repo's voice is not noise. This pass exists to make room for them.

**Every proposed cut names the file that already answers it.** A cut with no such file is not a
duplication finding — it is a rule you are asking the user to drop, and it reaches them as that
question, in their words, with what it would cost. **Open that file and verify it carries the
answer** before cutting toward it: a pointer can lead back here — a header citing this file — and the
reasoning behind one of those is the only copy, so it stays. Verify the same way afterwards. Extract
the rule phrases from before and after and diff those; a rule that lost its sentence leaves its
gate's header citing a doc that no longer states it, and re-reading the file whole is how that
survives the pass.

Completion: every line, added or already there, clears all seven bars; every line proposed for
cutting is named with the file that answers it, and that file was opened and found to carry it.

### 4. Blend — *full run*
The answers land in `.agents/rules/kru.md` in the **repo's own idiom** — matching `AGENTS.md` (or existing repo docs) the way the content is derived from the repo:
`${CLAUDE_PLUGIN_ROOT}/skills/setup/sheet.md` carries the fields, the lines whose wording is
fixed, and one sheet rendered in two idioms.

**Placement splits sheet from repo prose.** The pointer opens `.agents/rules/kru.md` above the seats
and derived answers. Repo-owned sections (`## Design system`, commands, conventions) live in
`AGENTS.md` and stay there — cite them rather than duplicating them into `.agents/rules/kru.md`.

**The stamp** is one HTML comment directly above the sheet:

```
<!-- kru vX.Y.Z · derived YYYY-MM-DD · `skills/setup/SKILL.md` to re-derive -->
```

It renders as nothing and does two jobs no prose does: it tells a later session the team was set up
here, and it carries the plugin version the answers came from — which is what makes them a cache
rather than a fork.

Completion: the section reads as though the file's own author wrote it, and the stamp carries the
installed `VERSION`.

### 5. Write, returning product cuts to the PM
**`${CLAUDE_PLUGIN_ROOT}/skills/setup/references/layout.md`** defines the committed layout (`.agents/rules/kru.md`, `.agents/skills/`, `AGENTS.md` pointer, thin `.claude/CLAUDE.md`, `.claude/skills` symlink, optional `.codex/config.toml`), the 24,000-byte cap, and all three setup paths (fresh repo, migrated re-run, and lossless legacy `.claude/CLAUDE.md` migration). Open it before writing.

These files are checked in and read by everyone who clones the repo — teammates without this
plugin included, and the hand that wrote whatever you are proposing to cut. The sheet's lines, layout
pointers, and the pass's edits that cut a copy another file answers are the team's: write them. Before
cutting a rule a human authored whose only copy is here, **return one question** — in their words, with
what dropping it would cost — and apply only when the invoking task approves that cut. Everything else
is written without waiting.

Completion: the committed layout matches `layout.md`, every rule file and repo skill was checked
against the 24,000-byte cap, and no human-authored rule left without explicit approval in the task.

### 6. Report
On a full re-run, the report opens with *Re-run*'s `since` lines. Then a short paragraph, in the user's vocabulary: what the team now knows about this project and what it
will do differently for it — the seats this repo runs, anything the derivation turned up that the
repo had never written down, and what the team may now do without asking (step 1d) in one line.
The pass's edits, filed lint slices and inbox lines ride as one counted
clause ("plus 6 cleanups to the project notes"); the diff is there if asked.

**Every file setup would write but was told not to is a gap, named in the return** with its path and
the limit that stopped it (`.gitignore`: write scope limited to `.claude/`). A skipped `verify` skill,
seat or skill file counts the same, each named on its own line.

Completion: before you send it, check yourself — every line that went in traces to a derivation, and
every line that came out to the file that answers it. That accounting is your check, not the report's
content.

## Re-run — the full update path
The file is a function of *(plugin version × repo state)*, so re-deriving from scratch settles both
directions it goes stale from. One release's patch to what setup wrote, carried across every repo at
once, is `skills/propagate/SKILL.md`'s; a change that needs the file re-derived comes here.

- **The repo moved** — a dependency swap, a new gate, a design system where there was none. The
  citations are the signal: a derived line that no longer matches disk is a line to re-derive.
- **The plugin moved** — `skills/roster/learn.md` (PM or lead loads) promoted a preference, a seat was hired or renamed. The
  stamp is the signal: a stamp below the installed `VERSION` is behind — report that to the caller; re-derive only when the task says to.

**First output of a re-run: the seats that changed since the stamp.**
Compare the sheet's stamp (`<!-- kru vX.Y.Z`, step 4) with the installed `VERSION`. For each
`${CLAUDE_PLUGIN_ROOT}/references/routing.md` row ending `since vX.Y.Z` with that version above the stamp,
and whose detection signal matches this repo — the same check step 1 runs — write one line for step 6's
report: "since vX.Y.Z: new seat `<name>` matches `<signal>`" when the sheet's seat lines don't name it
yet, "since vX.Y.Z: changed seat `<name>` matches `<signal>`" when they do.

**A new seat match moves only what that seat claims.** Take the paths and stacks the seat owns off the
`uncovered` line and leave every other entry; a shared directory is re-listed by path, as `sheet.md` →
*The answers* says.

**The citations are what make a re-run an edit rather than a second copy.** Each derived line carries
what it came from, so a re-run reads the repo's docs (`AGENTS.md`, `.agents/rules/kru.md`, or legacy `.claude/CLAUDE.md`), re-derives, and edits the lines it can account for.
Everything outside the stamped sheet is the repo's, whoever wrote it: an answer already stated in someone
else's words is theirs — cite it and move on. That includes a `## Design system` section a product wrote, such as a registry or reference-canvas pointer: a re-run keeps its lines.

## The line between the plugin and the repo
The repo's file holds the **engagement**; the plugin holds the **practice**. A rule that would still
be true in the next repo belongs upstream — `skills/remember/SKILL.md` files it and `skills/roster/learn.md` (PM or lead loads)
gates it (`${CLAUDE_PLUGIN_ROOT}/PREFERENCES.md`). A rule true only here stays in the repo.

The plan store stays outside the working repo, its pointer included
(`${CLAUDE_PLUGIN_ROOT}/TRACKER.md`): the file describes the repo, never where the repo's plans live.
