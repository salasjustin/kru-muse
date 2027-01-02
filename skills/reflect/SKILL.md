---
name: reflect
description: Review a working tree, commit, range, branch, PR or entire codebase with its stack owners. Report findings in read-only mode. Otherwise repair them.
disable-model-invocation: true
---

Review landed work against the official sources named by each stack seat. Every seat works in its own context and writes its report outside the checkout. For a read-only or findings-only request, follow steps 1–6 and 10. Otherwise include steps 7–9. Every exit, including an empty target or a stop before dispatch, uses step 10.

## Look back

**Read-only throughout steps 1–6.** Return findings against the same tree you started with. Check that `git status` is unchanged.

1. **Resolve the target** from the invoking task:

   | task names | scope |
   | --- | --- |
   | *(none)* | the working tree — `git diff HEAD`, plus untracked files |
   | a sha | that commit — `git show <sha>` |
   | a range `<a>..<b>` | those commits — `git diff <a>..<b>` |
   | a branch name | `git diff <base>...<branch>` — three dots, the branch's own work |
   | a number | a PR — `gh pr diff <n>`, and `gh pr view <n>` for what it claimed to do |
   | `everything` | **the code as it stands**, not a diff. Every lane the sheet seats, over its own files, sliced by subsystem |

   For the first five targets, review what the change wrote for defects that still stand. Apply `${CLAUDE_PLUGIN_ROOT}/references/first-use.md` before assigning files. Include each file the change first shows or sends and treat those lines as added throughout. Only `everything` covers entire files and splits by subsystem up front.

2. **Read the roster** from the repo's `.agents/rules/kru.md` or legacy `.claude/CLAUDE.md`. Use each seat line's cited stack version. Hand down the line by name per `${CLAUDE_PLUGIN_ROOT}/skills/lead/references/dispatch-brief.md` → *Ambient blocks*.

   Report a missing sheet in step 10 and stop unless asked to proceed without it. In that case derive the lanes from `${CLAUDE_PLUGIN_ROOT}/references/routing.md` and label them derived. Continue with a stale sheet, naming the stamp below `VERSION` or the citation that disagrees with disk. Report each gap, including a stack without an owner, as `Roster: <the gap> — run skills/setup/SKILL.md` in step 10.

3. **Assign every target file** by stack per `dispatch-brief.md` → *Group the change's files by seat*. Dispatch each owner even for a single file. Files without a stack ride with any dispatched seat, or one dispatched reader if none has a stack. Never substitute in-build verification or dispatch `code-reviewer`, `architecture-reviewer`, `accessibility-reviewer` or `visual-reviewer` here.

   **`test-writer` is mandatory whenever the target touches test files or executable production code** (not docs, comments, copy, styles, or static assets alone). Diff size, single-seat ownership, and a passing suite carry no weight: skipping `test-writer` on such a target leaves the look-back incomplete. Assign `test-writer` the target's test files, surviving tests covering changed or removed production subjects (via `git grep` or `Explore` when only production code changed), and changed executable paths as coverage subjects, read-only (runs nothing). `test-writer` loads `testing`, `tdd` and `${CLAUDE_PLUGIN_ROOT}/skills/testing/reference/pruning.md` (*Categories*) and judges each test by one comparison: does the test fail on a real regression of intended behavior, or is it unanchored (*The past*, *Nothing*, *The implementation*, *A copy*), flaky by order or clock, or leaving changed behavior uncovered? Any unanchored test, flake, or coverage gap is a finding to fix. For a styling assertion, name the user impact it proves or flag it for deletion under *The implementation*.

   **Stage-agnosticism and config validation (every stack seat).** Across non-test source and config files in its lane, every stack seat reads for stage awareness (stage env checks, stage-flag booleans, URL/hostname sniffing, hardcoded deployment fallbacks) and env validation defects (build-visible config checked only at runtime, or app checks on test-vs-live keys/URLs instead of presence and format). Compare each candidate against whether the value belongs in opaque deploy config validated only for presence and format; if yes, it is a finding. A flag or setting that keeps an old and a new version of changed behavior both live is a finding too (`brief` → *Cadence is yours*).

   **Screens and email.** Give every UI seat (`react-ui-builder`, `svelte-ui-builder`, `web-components-builder`, `hono-ui-builder`) and every owner of an email template `${CLAUDE_PLUGIN_ROOT}/skills/reflect/surfaces.md` in its brief. Require its checks in that seat's read, including files added by first use. Skip this reference in all other lanes.

   Match the file list against the assignments, including surviving tests and production coverage subjects. Flag every gap in step 10.

4. **Dispatch in waves, parallel inside a wave.** Every seat in a wave goes out in a single message; the next wave waits. Cheap read-only lanes go first; `test-writer` rides that wave when step 3 assigned it. Size each wave to what the session's always-loaded instructions say this machine can take.

   On `everything`, a lane is a wave by itself: one per seat per wave, sliced by subsystem (`apps/api`, `packages/ui`), including `test-writer` over that subsystem's tests.

5. **Brief each seat.** Use the seven items in `dispatch-brief.md` and a separate report path per `${CLAUDE_PLUGIN_ROOT}/skills/roster/shared-blocks.md` → Block C.1. Include:

   - The assigned files, applicable step 3 checks and reference paths, and the exact first-use lines. Report anything outside the lane in one line without pursuing it.
   - Read-only scope. Return findings and leave the tree untouched.
   - Intended behavior from the PR body, the stored brief's `Done when`, or the commit messages. For `everything` without those, name the seat's sheet line.

   Every brief ends with this line, so the trace and the report path come back in a form the lead can paste: `End your return with Look-back: <what you read> · <sources you loaded> · <what you found, or clean>, then the path of your report.`

   Each reader returns these four things in place of its build summary:

   - **The findings** — ranked by severity, ten at most, each with `file:line`. A finding that adds or hardens a guard for a rare case, second layer behind a working check, fallback, retry, failover or reconciliation also carries its path (what must already have gone wrong, how likely, the harm), evidence (or `evidence: not counted`) and existing cover (`${CLAUDE_PLUGIN_ROOT}/skills/lead/references/gates.md` → *Edge-case guards and backup paths*).
   - **The trace** — the `Look-back:` line above. Name the official sources actually loaded for the version on the sheet.
   - **What it couldn't run** — a seat that couldn't run something its lane needed (a test, a build, a lint), because of permissions or a missing tool, ends its trace with `unverified: <what> couldn't run, <why>` in place of `clean`. It is a gap, except for `test-writer`, which runs nothing in this phase.
   - **The pointer to its report**, which is uncapped and holds the passing rules, the tables and the coverage matrices. Open one only when a returned finding is too thin to act on.

6. **Merge and rank.** Ask for any missing `Look-back:` line. Exclude untraced findings and mark the pass incomplete if the trace never comes. Deduplicate by defect and location, credit every reporting seat and rank across seats by severity. Apply the normal-use threshold in `${CLAUDE_PLUGIN_ROOT}/skills/lead/references/gates.md` and its *Edge-case guards and backup paths* check for backup work or severe-harm exceptions. Keep any underlying defect separate from a rejected backup.

   **Read-only** → report dispositions, including no-build decisions and questions for the user, without filing, editing or committing. If the task also requests a text pass, apply `${CLAUDE_PLUGIN_ROOT}/skills/text-fix/SKILL.md` read-only to the same target and first-use lines. Then skip to step 10.

## Then fix it

For runs that include fixes, read `${CLAUDE_PLUGIN_ROOT}/skills/reflect/repair.md` and complete steps 7–9. Return here for the verdict.

## Report

10. **Report to the PM.** Include every `unverified:` gap. After repair include the `lead` Step 5 package (`${CLAUDE_PLUGIN_ROOT}/skills/lead/references/acceptance-package.md`) with builder evidence or unproven criteria, derived file outcomes, links, CI status and PM checks. Only run the app or dispatch screen or journey reviewers when expressly requested. Leave acceptance to the PM.

   **Final message.** This binds however reflect is invoked: a `claude -p` caller has only the last message, as `.result`. It always carries, in this order:

   1. the **pass line**, first in the message and in plain text, its words up to `·` exactly as here because a merge gate matches them:
      - `Reflect: full pass · ran: <seat>, <seat>` for a nonempty target when every file with a stack went to its owning seat, a dispatched seat or reader read every target file, and every seat or reader step 3 requires, `test-writer` included, ran as its own dispatch, read its whole lane, applied the required checks and returned its `Look-back:` line. List a dispatched reader by its name when no stack owns the file. If a check was attempted but unavailable, list its reader as `<seat> (unverified: <what>)`.
      - `Reflect: incomplete pass · missing: <what> (<why>), <what> (<why>)` for anything less. `<what>` is a seat, `reader of <file>` when no dispatched seat or reader read a file no stack owns, `owner of <file>` when no seat owns its stack, `target` when it was empty, or `every seat` when the run stopped before dispatch. A lane the main thread read itself is still missing its seat: its findings say so, and a `clean` names the lanes it covers.

      When step 9 ran the text pass or the task asked for one, `text-fix`'s own pass line is the second line, or `Text-fix: incomplete pass · missing: every pass (<why>)` when it didn't run;
   2. the `Roster:` line from step 2, when there is one;
   3. every seat's `Look-back:` line verbatim, or `untraced` for a seat that never gave one after being asked;
   4. the merged ranked findings, each with severity, `file:line`, one line of effect and its disposition: reported for review, fixed in `<sha>`, filed at `<path>`, held for a product call, or below the line;
   5. each seat's report path;
   6. then the gaps and any Step 5 package above.

   *Talk to a PM* governs what a person is shown right after the pass lines; the rest of the list rides below it. When the stop is blocked for the dispatch audit, or another turn starts after the report, restate this whole message as the last one.
