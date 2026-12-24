---
name: reflect
description: Every stack seat on the repo's sheet re-reads its own lane over a target — working tree, commit, branch, PR, or the code as it stands — against official sources, then the lead scopes, slices and partitions fixes and lands them. No separate code-review seats.
disable-model-invocation: true
---

<!-- the UI seats' removed-side, consumer and status reads in *Look back* step 3 are technique adapted from `jakubkrehel/skills` (main, sha 0a657eaee0c43cbc6ec32ccb92abe9a946c972a6) → `skills/interface-review/`, MIT © 2026 Jakub Krehel.
     Left out: its target resolution (step 1 here has its own), its severity scale and hand-off, and its worktree rendering. -->

**Look-back is not in-build review.** Work that already landed gets re-read by the seats that own each stack — against the official sources their definitions name — and then fixed. The seat that wrote a lane knows what it got wrong there: the migration's lock, the session cookie's `sameSite`, the webhook's idempotency key, the loader that fetches on every navigation. Training data is not that source; the sheet's citation is.

Two phases, and the second is why the first is worth running. **Look back** fans the roster out read-only and comes back with findings. **Then fix it** turns that pile into scoped, sliced, partitioned work and lands it. A findings list nobody sliced is a document; the slices are the deliverable.

What keeps the first phase affordable: **every seat runs in its own context**, so the main thread never carries a subsystem it isn't routing, and **every seat writes its record to disk** and returns a ranked shortlist plus a pointer. Run any other way, a look-back spends its whole budget on record the lead reads once and forwards nowhere.

## Look back

**Read-only, all of it.** Every seat in this phase, builders included, returns findings and moves nothing. That's this phase's completion criterion: when it ends, `git status` is what it was when you started, and every file in the target is assigned to a seat.

1. **Resolve the target** from the invoking task:

   | task names | scope |
   | --- | --- |
   | *(none)* | the working tree — `git diff HEAD`, plus untracked files |
   | a sha | that commit — `git show <sha>` |
   | a range `<a>..<b>` | those commits — `git diff <a>..<b>` |
   | a branch name | `git diff <base>...<branch>` — three dots, the branch's own work |
   | a number | a PR — `gh pr diff <n>`, and `gh pr view <n>` for what it claimed to do |
   | `everything` | **the code as it stands**, not a diff. Every lane the sheet seats, over its own files, sliced by subsystem |

   The first five look back **on a change**: what it got wrong that is still standing. A diff target is what that change wrote, and the files it merely grazed are `everything`'s scope. `everything` has no diff to anchor it, and is the only scope that needs slicing up front (step 4).

2. **Read the roster off the repo's sheet** — `.agents/rules/kru.md` (or legacy `.claude/CLAUDE.md`)'s seat lines (`routes`, `ui`, `data`, `skills`, `project`, and whatever else that repo answered). Those are the seats that built this code, and each line's own citation tells you the stack version the seat should be reading against. A brief hands a line down by its name (`routes`), per `lead` Step 3 → *Ambient blocks*.

   **No sheet** → the roster is a guess, and a look-back off a guess reads the wrong lanes. Return that gap to the caller with **`skills/setup/SKILL.md`** named in one line; if the task still asks to proceed without a sheet, derive the lanes from `${CLAUDE_PLUGIN_ROOT}/references/routing.md` and say in the report that the roster was derived, not read. A **stale** sheet — its stamp below the installed `VERSION`, or a cited line that no longer matches disk — gets the same line, and the run continues off it meanwhile.

   **A sheet gap is a `Roster:` line, not a passing remark.** A missing or stale sheet, or a target file whose stack no seat on the sheet owns (`wrangler.toml` with no `cloudflare-builder`), goes at the **top** of the final message (step 10) as `Roster: <the gap> — run skills/setup/SKILL.md`, naming the stamp against `VERSION` or the unowned file. A caller who reads only the last message must see it first.

3. **Assign every file in the target to a stack seat on the sheet**, by the grouping rule at `${CLAUDE_PLUGIN_ROOT}/skills/lead/SKILL.md` → Step 3, *Group the change's files by seat* — a file's seat owns its stack, not the feature it was named after. **Do not dispatch `code-reviewer`, `architecture-reviewer`, `accessibility-reviewer`, or `visual-reviewer` here** — in-build Step 4 in `gates.md` is builder verification and evidence, not review seats; look-back is owning seats re-reading their lanes, not a second review pass.

   **The fan-out happens for every target, whatever its size.** A small diff gets small lanes. The one exception is a target whose files, tests included, all belong to one stack seat: that seat is the only stack seat dispatched, `test-writer` still runs beside it whenever the test-review rule below fires, and the merged report says so.

   **`test-writer` is mandatory whenever the target touches test files or adds, changes, removes, or replaces executable production code** (excluding docs, comments, copy, styles, and static assets where no test file changed). Diff size, single-seat ownership, and a passing suite carry no weight: skipping `test-writer` on such a target leaves the look-back incomplete. Assign `test-writer` the target's test files, any surviving test files covering the changed, removed, or replaced production subjects (locate those surviving test files with `git grep` or `Explore` when the diff touches only production code), and the added or changed executable production paths as coverage subjects, for a read-only pass (it runs nothing). `test-writer` loads `${CLAUDE_PLUGIN_ROOT}/skills/testing/SKILL.md`, `${CLAUDE_PLUGIN_ROOT}/skills/tdd/SKILL.md`, and `${CLAUDE_PLUGIN_ROOT}/skills/testing/reference/pruning.md` (*Categories*) per its own seat prompt and judges every test by one comparison: does the test fail on a real regression of intended behavior, or is it unanchored (*The past*, *Nothing*, *The implementation*, *A copy*), flaky by order or clock, or leaving changed behavior uncovered? Any unanchored test, flake, or coverage gap is a finding to fix. For a styling assertion, name the user impact it proves or flag it for deletion under *The implementation*. Illustration, not the rule: a new test suite asserting that a deleted helper or old file path is absent guards *The past* rather than live behavior and is a finding to delete.

   **Stage-agnosticism and config validation (every stack seat).** Across non-test source and config files in its lane, every stack seat reads for stage awareness — stage env checks, stage-flag booleans, URL/hostname sniffing, hardcoded deployment fallbacks — and for env validation defects: build-visible config deferred to runtime instead of at build time, or app-code checks inspecting test-vs-live keys or URLs rather than presence and structural format only. Compare each candidate against whether the value belongs in opaque deploy config validated only for presence and format; if yes, it is a finding. A flag or setting that keeps an old and a new version of changed behavior both live is a finding too (`${CLAUDE_PLUGIN_ROOT}/skills/brief/SKILL.md` → *Cadence is yours*).

   UI stack seats (`react-ui-builder`, `svelte-ui-builder`, `web-components-builder`, `hono-ui-builder`) include **spec conformance** in their lane read when the PR or brief names mockups: compare shipped UI to `${CLAUDE_PLUGIN_ROOT}/references/design-spec.md` from source and whatever the seat's official chain names — that is the owning builder checking the approved spec, not a separate `visual-reviewer` dispatch.

   The same UI seats read the change four further ways, still inside their own lane and dispatching nothing: this is the owning builder's read, not a new pass.

   - **The removed side.** Search the diff's `-` lines (`git diff -U0`, with additions out of the way) for `aria-*`, `role=`, `alt=`, `<label`, `:focus-visible`, `outline`, `tabindex`, `prefers-*`, `lang=`, `dir=`, logical properties swapped for `left`/`right`, `text-wrap`, `line-clamp`, `tabular-nums`, and a token swapped for a literal. A hit is a lead, read in its hunk. Accept the removal only where the same change puts an equivalent back: `aria-labelledby` pointing at visible text, a native element replacing the `role`, a `box-shadow` ring on the same `:focus-visible`, a token of the same value, a string moved into the translation catalogue. Otherwise it is a finding.
   - **Consumers.** A changed file is evidence; the surfaces it renders in are the lane. Read its direct importers (one hop), and two hops for a token or a shared primitive. Cap it at 5 consumers, ordered routes first, then importer count, then proximity to the changed file, so a second run reads the same five, and say how many went unread.
   - **Screen repeats.** Read each visible line the change adds or edits, and each line beside a heading or figure it adds, against the rest of the rendered screen, by `${CLAUDE_PLUGIN_ROOT}/skills/ui-patterns/reference/text-and-icons.md` → *A line earns its place against the rest of its screen*. A repeat is a wrong to fix, never a wording preference: everyone who reaches that state reads it, so it clears step 6's bar. Approved copy gets the same read, and that finding names the spec line to change.
   - **Status and intent.** Mark each finding **Introduced** (the change created it), **Regression** (it weakened something that was right) or **Pre-existing**, by cause rather than location: an untouched consumer broken by a changed token is Introduced. Check a doubtful line with `git blame -L <n>,<n> <base>..<head> -- <file>` (a `^` prefix is unchanged since the base), and report at most 3 pre-existing, naming how many more. Then hold the change to what its PR body, issue or commits say it does, and look for what is absent: a hover, focus, active, disabled, loading or selected state a new variant skips, a new string with no translation, a new component with no empty, loading, error or narrow layout, a control added to one surface and not to its siblings. Work beyond the stated intent is out of scope, not a finding.

   Every file assigned is checkable: list the target's files (plus any surviving test files assigned to `test-writer`, and its read-only production subjects when checking coverage), list the assignments, and the two match.

4. **Dispatch in waves, parallel inside a wave.** Every seat in a wave goes out in a single message; the next wave waits. Cheap read-only lanes go first; `test-writer` rides that wave when step 3 assigned it. There is no browser-only wave — no `visual-reviewer` or `accessibility-reviewer` in look-back. The session's own always-loaded instructions set what a wave may cost on this machine — read them and size the wave to it.

   On `everything`, a lane is a wave's worth of work by itself: one lane per seat per wave, sliced by subsystem (`apps/api`, `packages/ui`), including `test-writer` over that subsystem's tests. A seat handed a whole repo returns a survey; a seat handed a subsystem returns findings.

5. **Brief each seat.** The handoff contract's seven items are `lead` Step 3's and the report path is `gates.md`'s. Three things are this phase's own, and a seat that doesn't get them reads the wrong thing:

   - **The lane, and only the lane** — the files assigned in step 3. The seat's own definition already pins its official source, so the brief names the lane and leaves the source rule to the prompt. A finding outside its lane is one line in its report and is not pursued, because the seat that owns those files is already in the batch.
   - **Read-only, stated.** A builder seat has write tools and a bias toward using them, so the brief names findings as the deliverable and the working tree as not to move.
   - **What the work was for.** A seat still re-derives intent from code that may have gotten it wrong, which catches *built wrong* and never *built the wrong thing*. Hand down the behaviors: the PR body on a PR target, `brief.md`'s `Done when` where the store has one, the commit messages otherwise. On `everything` with none of those, the intent is the seat's sheet line, and it rides by name like the rest of the sheet.

   Every brief ends with this line, so the trace and the report path come back in a form the lead can paste: `End your return with Look-back: <what you read> · <sources you loaded> · <what you found, or clean>, then the path of your report.`

   What comes back is four things:

   - **The findings** — ranked by severity, ten at most, each with `file:line`. A finding that adds or hardens a guard for a rare case, second layer behind a working check, fallback, retry, failover or reconciliation also carries its path (what must already have gone wrong, how likely, the harm), evidence (or `evidence: not counted`) and existing cover (`${CLAUDE_PLUGIN_ROOT}/skills/lead/references/gates.md` → *Edge-case guards and backup paths*).
   - **The trace** — `Look-back: <what it read> · <the sources it loaded> · <what it found, or `clean`>`, on the contract and for the reasons at `${CLAUDE_PLUGIN_ROOT}/skills/roster/shared-blocks.md` → Block O. The **sources** field is this phase's addition: a seat auditing its lane from training data rather than the source its definition pins it to returns confident findings about a framework version this repo doesn't run.
   - **What it couldn't run** — a seat that couldn't run something its lane needed (a test, a build, a lint), because of permissions or a missing tool, ends its trace with `unverified: <what> couldn't run, <why>` in place of `clean`. It is a gap, never clean. `test-writer` runs nothing in this phase, so that is not a gap for it.
   - **The pointer to its report**, which is uncapped and holds the passing rules, the tables and the coverage matrices. Leave the reports closed — their existence is the record, and reading one into the main thread is the balloon waves and shortlists exist to avoid. Open one only when a returned finding is too thin to act on.

## Then fix it

6. **Merge and rank.** **A return carrying no `Look-back:` line is untraced** — ask that seat for it before its findings enter the list, as `gates.md` does for a build return missing its `Return pass:`.

   Then one list, deduplicated, past the trigger bar (`${CLAUDE_PLUGIN_ROOT}/skills/lead/references/gates.md` → *A finding enters the fix list only when its trigger happens in normal use*) — two seats finding the same thing in the same file is one finding, credited to both — ranked by severity **across** seats rather than within them. A finding that adds or hardens backup code, or that only severe harm kept past that bar, then takes the check beside that bar (`gates.md` → *Edge-case guards and backup paths*). One its verdict drops stays on the list only as its main-path or data fix, restated to name the defect or the bad data rather than the backup, so step 9's brief carries that fix and not the backup the seat's report proposed; with neither, it leaves the list. A no-build verdict is filed in `notes/` with its answers either way. Every finding awaiting the user's yes leaves the list for step 8's message and is filed in `notes/` the same way. Then split by `${CLAUDE_PLUGIN_ROOT}/TRACKER.md` → **wrong → `issues/`, wanted → `TODOS.md`, unformed → `notes/`**. Behavior nothing tests and an unanchored test are wrongs. A look-back produces all three, and the split is what keeps this phase honest: **only the wrongs are candidates to fix now.** A want dressed as a fix is how a reflection becomes a refactor nobody scoped.

7. **Scope, slice, partition** — the three cuts, in that order, over the wrongs:

   - **Scope** — what this remediation includes. Severity ranks the list; scope draws the line across it, and everything below the line is filed, not dropped. A finding whose fix is a redesign, or whose blast radius exceeds the defect, is filed with that reason.
   - **Slice** — coherent units, each one a tracer bullet that lands on its own: a slice is something you could commit and ship by itself, not "all the auth findings." Order them by dependency, because one finding's fix is often another's precondition.
   - **Partition** — each slice to **one seat**, by the same grouping rule as step 3. A slice spanning two seats is two slices; the seat a finding was *reported* by is not always the seat that fixes it, because the file decides. A coverage or test-cleanup slice — adding missing tests for working behavior, or deleting and rewriting unanchored tests flagged in look-back — goes to `test-writer`. Delete or rewrite clearly unanchored tests introduced or orphaned by the target directly in the same change; any close call (whether pre-existing or introduced, such as a suspected pin or subtle copy) takes `${CLAUDE_PLUGIN_ROOT}/skills/testing/reference/pruning.md`'s step-4 break-it evidence before deletion.

   **When the sliced work won't fit one context** — many slices, many sessions, or a dependency graph worth surviving a reset — that is `planner`'s job, not yours to improvise: `lead` Step 2.6. Point it at the filed `issues/` and let it write the plan of record; then dispatch the frontier. Below that bar, the slices live on your worklist and this step is the whole plan.

8. **Gate — only on what's theirs.** A fix lands as an edit nothing has pushed yet — a two-way door — so the slices above the line dispatch now; only a slice that turns on a product call or crosses a one-way door waits for its answer (`lead` → *A question never parks work it doesn't touch*). What they see is `lead` → *Talk to a PM*, not the ranked list: the wrongs someone using the product would notice, each in one plain line of effect; everything else above the line as one counted clause ("plus 6 internal fixes: tests, duplication, comments"); and the product calls the fixes contain, each with your recommendation. Each finding step 6 left awaiting the user's yes is one of those calls: its path, evidence and existing cover, its cost, and your recommendation, or the two-line question from step 6's check when severe harm is what kept it. It is not dispatched until the user says yes. The ranked list, the line you drew, what fell below it and the slice order stay on your worklist and in the seats' reports — show them when asked. The message says what's already running; they can pull any line out or promote a filed one, and that answer amends the run rather than starting it. File what fell below the line, each reference anchored `file:line`.

   **Text pass:** when the invoking task already asked for a text pass (or names `text-fix`), plan to run it after slices land — step 9. Otherwise return whether a text pass is recommended and let the next task approve it. The builders in step 9 write comments and strings alongside the code; full cleanup is `${CLAUDE_PLUGIN_ROOT}/skills/text-fix/SKILL.md`.

9. **Land the slices.** Dispatch each to its partitioned seat as an ordinary build — `lead` Step 3 and 4 handoff contract, test posture, and 2-round fix cap — **without** the review-only seats or fix→re-review loop in `${CLAUDE_PLUGIN_ROOT}/skills/lead/references/gates.md` (no `code-reviewer`, `architecture-reviewer`, `accessibility-reviewer`, or `visual-reviewer` on remediation slices). Two things this origin adds: each slice's brief names **the finding it closes** and the seat's report path so the builder can read the full write-up, and a fix that lands **deletes its `issues/` file** in the same change (`lead` Step 4.5). Builders report tests and CI evidence; **no seat declares remediation accepted for the PM.**

   **Derived files land with the fixes.** A fix that edits a source leaves its derived files stale (a lockfile hash, a registry or manifest lock, generated types or code, a snapshot), and the next check fails on reflect's own commit, which costs an extra round. Before reporting, find the derived files the edits touch and the command that regenerates or checks each: look in the repo's `AGENTS.md`, `.agents/rules/kru.md` (or `CLAUDE.md`), its verify skill, the `package.json` scripts and the CI workflow (for example a `registry:lock` or `*:hash` script that CI runs in check mode).

   - **The session may run commands** → run it and commit the result alone, as `chore: regenerate <file> after reflect fixes` (or the repo's own commit format), so the fixes and their derived files land in the same pass.
   - **It may not** (a headless run barred from builds and installs) → put one line in the report: the derived file, why it is stale, and the exact command that refreshes it. A follow-up commit whose diff touches only derived files needs no new reflect round; the line says so.

   **Then the text pass when step 8 committed to it or the task already asked** — once every slice has landed, not between them. Read `${CLAUDE_PLUGIN_ROOT}/skills/text-fix/SKILL.md` and run it. Hand it **what the slices landed on** — the branch where Step 4.5 committed them, or the working tree where they are still uncommitted.

10. **Hand to PM for acceptance.** After slices land, return the **`lead` Step 5** package to the caller: each closed finding's behavior criterion with **builder evidence** (what a user could not verify from the product alone) or **unproven**; PR and preview links and CI status; **PM acceptance checks** (screens vs the design spec, a11y a user hits, multi-screen flows, running the app on the preview) — the team does not boot the app or dispatch screen/journey reviewers unless the task named them. Do not declare remediation accepted or done. Every `unverified:` a seat returned goes in the package as a gap. When a fix touched a source with derived files, the package names step 9's outcome: the commit that regenerated them, or the stale file with the command that refreshes it.

   **Final message.** This binds however reflect is invoked, `claude -p` included: a headless caller has no record but the last message, and reads `.result` from it. The last message always carries, in this order:

   1. the `Roster:` line from step 2, when there is one;
   2. every seat's `Look-back:` line verbatim, or `untraced` for a seat that never gave one after being asked — including `test-writer`'s `Look-back:` line whenever step 3 required it (any target touching test files or adding, changing, removing, or replacing executable production code); omitting `test-writer` on such a target is reported here as `unverified: test-writer look-back not run`, never as clean;
   3. the merged ranked findings, each with severity, `file:line`, one line of effect and its disposition: fixed in `<sha>`, filed at `<path>`, held for a product call, or below the line;
   4. each seat's report path;
   5. then the `lead` Step 5 package above.

   *Talk to a PM* still governs what a person is shown first; the full list rides below it. When the stop is blocked for the dispatch audit, restate this whole message as the last one.

## Don't

- Don't fix during the look-back. A seat that edits while auditing gives you a diff and a findings list that no longer describe the same code, and phase one's `git status` check is what catches it.
