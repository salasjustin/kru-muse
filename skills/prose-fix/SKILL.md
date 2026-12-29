---
name: prose-fix
description: Audit the strings a target renders to the user — labels, helper text, errors, empty states, CTAs, confirms, catalogs — and fix them in place.
disable-model-invocation: true
---

<!-- the over-correction pointer in *AI tells* is adapted from `Leonxlnx/taste-skill` (main, sha bada7b7) → upstream `references/copy-tells.md`, MIT © 2026 Leonxlnx. -->

The rendered string is the deliverable and the only thing that moves. The house standard, in one line: **copy says what the UI cannot show, and promises only what the code holds.** The rules behind it live in `ux-copy` and `ui-patterns` (`SKILL.md` → *Different things look different*, `reference/text-and-icons.md`, `reference/forms-and-mutations.md` and `reference/lists-and-rows.md` → *Each fact about an item gets its own place*); load `ux-copy` and those four files before reading a hunk, and take the reasoning from there — this file carries the classes to look for, not the why.

**Every hunk in the resulting diff is a string the user reads or hears** — JSX text, `placeholder` / `aria-label` / `alt` / `title` values, i18n catalog entries, form-action error strings, toasts, email templates, and the test literal that pins one of those — or the element, condition or component that held only a cut string, with what pointed at it. That's the completion criterion, and it's checkable: read `git diff` at the end, and revert anything else the pass touched.

## Do

1. **Resolve the target** from the invoking task:

   | task names | scope |
   | --- | --- |
   | *(none)* | the working tree — `git diff HEAD`, plus untracked files |
   | a path or glob | those files, whole |
   | a branch name | `git diff <base>...<branch>` — three dots, the branch's own work |
   | a number | a PR: `gh pr checkout <n>` first (fixing needs a working tree), then its three-dot diff |

   **A diff target audits what the change wrote and what it is the first to use (below), not every string in the files it grazed**; what it is read against is the whole screen, and an older line that a heading, figure or control the change added now repeats is in scope too (step 3, *A screen repeat*). Out of the target regardless: log lines, developer-facing `Error` messages, fixtures, `README`/`docs/` (`doc-fix`'s), marketing routes (`copy-editing`'s), and whether a mark has an `alt` or `aria-label` at all (`accessibility-reviewer`'s — its wording is yours).

   **First use.** When a diff is the first to show or send something already in the repo (an email template, a screen, a component), what the reader gets from it counts as written by the change, though its file didn't change. For each call, route, import, schedule or switched-on flag the diff adds, or guard it removes, search the code as it was just before the change (`git grep <name> <old>`: `HEAD` for a working tree, a commit's parent, a range's start, a branch's or PR's merge base; for a merged PR, the base branch's commit just before the PR's first commit landed) for another way a reader reached the same thing. A test, story or preview isn't one, and neither is an export or a catalog entry nothing used, except in a package other repos install. Take only the strings this use puts in front of the reader, and only from parts first shown with it: a part already in use elsewhere stays out.

2. **Match the repo's vocabulary.** Grep the existing strings before rewording one: a term users have already learned beats a better word for it. In a catalog, the **source locale is the target**; a reworded `en.json` beside an untouched `fr.json` is a stale-translation line in the report, not a second edit.

3. **Cut or reword** — each is a class, not a phrasing:
   - **A screen repeat** — a line, of any kind, whose fact the rest of its screen already says. The string alone never shows it, so open what renders around each visible string in scope, parents and siblings outside the diff included: the heading, figures, fields, buttons and step marks shown in the same state. `ui-patterns` → `reference/text-and-icons.md` → *A line earns its place against the rest of its screen* is the test. A repeat is a required fix, and no instruction in the invoking task makes it optional. A field's own error is the class below, reworded in place; for any other repeat, take the first case that fits:
     - *Shown on several screens* (a shared component, a catalog or server string), *and one of them doesn't repeat it* — leave it and report the code fix as required, naming the screen that repeats it.
     - *Read aloud on its own* (`role="alert"`, `role="status"`, `aria-live`, the target of an `aria-describedby`), *and nothing read with it says the repeated part* — leave it and report the code fix as required: the visible line is cut or shortened, and the full text stays, visually hidden. A heading in the same live region, a dialog's title and a control's own label are read with it, so a line repeating one of those takes the next cases.
     - *All of it repeated* — cut it, and what it leaves empty: the element, or a component that held only the line, with its import and any `aria-describedby` that named it.
     - *Part of it new, and the new part is words* (what to do next, when it arrives) — shorten the line to that part.
     - *Part of it new, and the UI could show it* (an old value beside the new one) — leave the line, since it is the only place the fact appears, and report the code fix as required: the `file:line`, what to show there, and that the line goes with it.
   - **Narration** — a line describing what the screen already demonstrates: *use the form below to update your profile*, *enter your email* under Email, a caption naming what the picture shows, a tooltip restating the label. Cut it. `ui-patterns` reads such a line as a defect report on the control; the control is code, so it goes in the report, not the diff.
   - **Outcome claims** — copy promising the side of a number the product doesn't fix (*100% reaches the recipient* from a rule that only sets the sender's fee). Reword to the side the rule holds.
   - **A stored name leading a sentence** or in the possessive — `{name} removed this`, `{name}'s changes` → `removed by {name}`, `changes by {name}`.
   - **A vague action** — *Submit*, *OK*, *Are you sure?* → the verb and its object: *Create account*, *Delete 3 files?* / *Delete files* · *Keep files*.
   - **A field error restating its label** — *Email is required* under Email → *required*; a full sentence or a trailing full stop → the lowercase predicate (*at least 8 characters*). A system-level error whose screen doesn't say what happened, why, or what to do next gets the missing part; where that part is a separate fact and plain text isn't allowed there (*Strung facts* below settles both), report it as a string to add instead of lengthening the one there.
   - **A status word that only parses relative to its column** — *Ready*, *Not yet*, *None yet* → one that reads alone (*Configured* / *Incomplete*), spelled the same in every section.
   - **AI tells** — filler verbs (*elevate*, *seamless*, *unleash*, *effortless*) and fake-perfect numbers, from `${CLAUDE_PLUGIN_ROOT}/references/ai-tells-design.md` → *Content*; and copy's own: exclamation cheer (*Great job!*, *You're all set!*) where a state word says it (*Saved*), *oops* / *uh-oh* / *whoops* leading an error, and mock-warm asides (*we're here to help*, *don't worry*) that carry no instruction. After the pass, check for the habit that replaced each fix (*rather than* everywhere, everything in pairs): `${CLAUDE_PLUGIN_ROOT}/skills/copywriting/references/ai-tells.md` → *Over-Correction* (tone and humour in product strings stay `ux-copy`'s).
   - **A row of `ux-copy` → *Before you finish*** — *Click here* or two bare *Learn more* links, *successfully* or *Please*, an `OK` / `Yes` / `No` dialog button, a toggle label starting *Don't*, *Disable* or *Hide*, an `aria-label` of `Trash`, `Close icon` or `X`, `toLocaleDateString()` with no locale, a string built as `"You have " + n + " messages"` or `n === 1 ? "" : "s"`; each fix is in that table. Whether a mark has a name at all stays `accessibility-reviewer`'s. Where the fix is code beyond the string (`Intl`, a plural rule), the catalog entry moves and the code rewrite is reported with its `file:line`.
   - **Strung facts** — `Ends 3 Dec · 41 supporters`: facts joined by `·`, `•`, `|`, `/` or a dash, a second fact in parentheses in a row or meta line, or an error, notice or help text holding separate facts told apart only by quote marks, parentheses or full stops, sample and example text included. What counts as separate, the search and what it leaves alone: `ui-patterns` → `reference/lists-and-rows.md` → *Each fact about an item gets its own place*. No allowance, and swapping the separator is no fix. Where the facts make one phrase, or that entry allows plain text, write it in words (*41 supporters, ends 3 Dec*); otherwise leave the string and report the code fix as required, each fact in the place that entry gives it.
   - **A character typed as an icon** — `→`, `->`, `›`, `✓`, `•`, `★`, an emoji, a menu path joined by `>`, inside a sentence too, sample text included. Its search and the characters that stay: `ui-patterns` → `reference/text-and-icons.md` → *An icon is drawn from the icon set, never typed as a character*. A bullet typed to start a list item is a code fix to report, a real list, wherever markup can carry one. In a sentence, an email or a project with no icon library, or where only plain text fits, write the word (*API keys, under Developers*), or cut a mark the words already say; a breadcrumb's separator there is a plain `/`. Anywhere else leave it and report the code fix as required: the icon from the project's library, or no mark where nothing is lost without it.
   - **One thing taken for another** — read each string cold, with what renders around it: could any part be taken for something else? The test, its limit and where the details are: `ui-patterns` → `SKILL.md` → *Different things look different*. A place, a size, a color, a typeface or a tint is code, so leave the string and report the code fix as required. Reword only where words settle it or only plain text fits; an email sentence that also makes its text version takes both the rewording and the code fix. A detail the string has no value for is reported too.
   - **Em-dashes** — binary, no *sparingly* allowance: no `—` survives, and no `–` used as a separator. Restructure instead — a period, a comma, a colon, or two strings; ranges take a hyphen (`Mon-Fri`, `$40-80`); a title-and-subtitle pair takes two elements. It's checkable: at the end, `grep -n '—\|–' <touched files>` hits nothing inside a rendered string. A hit inside a comment is `comment-fix`'s; leave it and say so.

4. **Keep, always:**
   - **What the rest of the screen doesn't say** — what happened, what to do next, in an empty state, an error, a confirm or a refusal. Its kind alone doesn't keep a line (step 3, *A screen repeat*).
   - **Text only a screen reader gets** — an announcement or a visually hidden label is no visible repeat. Its wording is still in scope.
   - **A consequence the UI cannot show** — *this can't be undone*, a fee, an errand elsewhere.
   - **Vendored and generated strings** — a library's default messages are not yours to restyle.

5. **Carry the edit to its shadow.** A test that pins the old string by literal (`getByText`, `toHaveTextContent`, a snapshot) gets the same edit — it's the same string, and the diff shows both halves.

6. **Report.** A count per group — *cut* · *reworded* · *carried* — and a line for each string a user would notice changed; the per-edit list with `file:line` on request; then the code fixes step 3 surfaced, each with its `file:line`, the required ones first. Then the diff check from the top of this file, in a line: what moved, and that it was rendered strings and the elements they emptied.

## Don't

- Don't run the formatter or the build afterwards. The literals step 5 carried are the only thing that could go red, and the diff already shows them.
