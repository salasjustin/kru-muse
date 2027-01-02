---
name: text-fix
description: Run every text pass a target earns — comments, rendered strings, human docs, agent docs — in one go, each under its own standard.
disable-model-invocation: true
---

Four classes of text, four standards, and a real target almost always carries more than one. **One target, one read, every class that fires — each still under its own standard, none of them restated here.**

**Every hunk in the resulting diff is text** — a comment line, a string the user reads, human doc prose, or agent-doc prose — or what a cut string leaves empty (`prose-fix` step 3). No other code moves, nothing reformats, no imports churn, and no frontmatter `name` or invocation changes. Compare against the tree just before the text pass so earlier uncommitted fixes stay intact. In a writable run, revert only unrelated changes the passes or a formatter made.

**On a read-only request**, use the same standards and verdicts without applying fixes or changing the checkout. Use the supplied diff or `gh pr diff <n>` for a PR. Report required edits as missing in step 6, even when every file was read.

## Do

1. **Resolve the target** from the invoking task, by the table at `${CLAUDE_PLUGIN_ROOT}/skills/comment-fix/SKILL.md` → step 1 — the four-row one, and the bound under it that a *diff* target audits what the change wrote while a *path* target means whole files. That bound is what keeps four passes from becoming four sweeps. A diff target also takes in what the change is the first to show or send (apply `${CLAUDE_PLUGIN_ROOT}/references/first-use.md`). The task picks the target, and what it leaves out stays out. It can't lower a standard: inside the target, a fix a pass's own file calls required stays required even where the task calls it optional.

2. **Classify every file the target resolved to.** A file firing more than one pass is the normal case, not an edge:

   | what the file carries | pass | canonical text |
   | --- | --- | --- |
   | comment lines, in any language | comments | `${CLAUDE_PLUGIN_ROOT}/skills/comment-fix/SKILL.md` |
   | strings the user reads or hears — JSX text, `placeholder`/`aria-label`/`alt`/`title`, i18n source locale, form-action errors, toasts, email templates | rendered copy | `${CLAUDE_PLUGIN_ROOT}/skills/prose-fix/SKILL.md` |
   | `README*`, `CONTRIBUTING*`, `DEPLOY*`, `docs/**`, root-level `*.md` | doc prose | `${CLAUDE_PLUGIN_ROOT}/skills/doc-fix/SKILL.md` |
   | `CLAUDE.md`, `AGENTS.md`, `.agents/rules/*.md`, `.claude/CLAUDE.md` | agent docs, always-loaded | `${CLAUDE_PLUGIN_ROOT}/skills/setup/SKILL.md` → *3. The bars, and the pass* |
   | `skills/*/SKILL.md` and the reference files beside them, `agents/*.md`, any doc a pointer names | agent docs, reached by a pointer | `${CLAUDE_PLUGIN_ROOT}/skills/writing-for-agents/SKILL.md` — plus `SKILL-MECHANICS.md` when the file is a skill, `REFUSALS.md` when the line is a gate's block message |

   A `.ts`/`.tsx`/`.svelte`/`.go`/`.py` file fires **comments**, and also **rendered copy** when it holds a string a user reads. A file added only by *First use* fires rendered copy alone if it exposes new visible or audible strings. Otherwise skip it. A marketing route's copy is `copy-editing`'s and stays out, as does everything each pass's own file excludes.

3. **Run pass by pass, not file by file.** Load one standard, run it over every file that fired it, then move to the next — each pass's classes are a lens, and two cut-lists read at once blur both. A pass no file fired is skipped, and step 6 says so.

4. **The three `-fix` standards carry their own bounds. The agent-doc rows are a standard rather than a pass, so the bounds are here.** Cut what the bars and the levers name: no-ops, duplication, a re-authored rule whose home is elsewhere, cheap caches of what the environment already answers, stale lines, self-description, a prohibition where the positive target reads better, a pointer whose wording is too weak to fire it. Two things stay: **frontmatter `name` and `disable-model-invocation`**, which are API rather than prose — a `description` is prose and in scope — and a **vendored body**, upstream's text, whose disclosed deviations are the only part that is ours.

   **Fixed wording stays fixed.** In an always-loaded agent doc, a line matching a block under `${CLAUDE_PLUGIN_ROOT}/skills/setup/sheet.md` → *Fixed wording* is left as written, and the report names each one.

   A **sprawl** call — a document simply too long, whose cure is splitting by branch or disclosing reference behind a pointer — goes in the report. Restructuring a document the whole repo reads is a design call, and this pass changes wording.

5. **Each standard's own "only thing that moves" line is scoped to its class here, and the union above is the bound.** `comment-fix` run directly also lands its step 5 code and test fixes; here it stays a comments-only pass, so every hunk *it* writes is a comment line and each such fix goes in its report section as an offer. Where two passes meet in one file, both are yours and each edit answers to its own standard — the hand-off notes those files carry (*a hit inside a comment is `comment-fix`'s; leave it and say so*) resolve to *fix it under the other pass* rather than to a line in the report.

   One conflict has a winner: `doc-fix` and `prose-fix` ban `—` binary because a human reads that text, and an agent doc is not that text. **The file's class decides**, so a `—` in `README.md` goes and the same character in `CLAUDE.md` stays.

6. **Open the report with the pass line**, first in the message and in plain text, its words up to `·` exactly as here because a merge gate matches them:
   - `Text-fix: full pass · ran: <pass>, <pass>` when every pass step 2 fired read every file that fired it under its own standard, every fix its standard requires landed, and this context wrote none of the target's text before the pass. A fix the standard only wants reported isn't missing, text a dispatched seat wrote counts as another context's, and one context may run every pass. A pass no file fired isn't missing (`ran: none, no text in the target` when none fired).
   - `Text-fix: incomplete pass · missing: <what> (<why>), <what> (<why>)` for anything less. `<what>` is a pass and the files it left unread or unfixed, `separate reader` when this context wrote any of the target's text before the pass (a writer reads its own wording as settled; the fixes still land), or `target` when it resolved to no files. A `clean` in the report then names the passes it covers.

   **Then one section per pass that ran**, each a counted summary with its notable changes, as its own standard specifies; the per-edit lists with `file:line` on request. Then the passes that were skipped, step 4's fixed-wording lines and sprawl calls, and the code or test fixes `comment-fix` offered under its step 5. Last, the union diff check from the top of this file, in a line: what moved, and that it was text only.

## Don't

- Don't loop on rewording: take each real fix once, and end the pass when the next edit would only reword text the standard already accepts.
- Don't run the formatter, the linter, or the build afterwards. The test literals `prose-fix` carried are the only thing that could go red, and the diff already shows them; a formatter's diff hides all four passes at once.
