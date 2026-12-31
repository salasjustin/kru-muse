---
name: ux-copy
description: Microcopy, errors, empty states, and CTAs when the task names in-product strings, button labels, confirmations, or onboarding text to write or review.
user-invocable: false
---

<!-- vendored from `jakubkrehel/skills` (main, sha 0a657eaee0c43cbc6ec32ccb92abe9a946c972a6) → `skills/better-writing/`, adapted.
     Jakub Krehel, MIT © 2026 (`LICENSE` in this directory, verbatim). Replaces the earlier copy of the
     knowledge-work `design` plugin's skill. Keeps the name and folder `ux-copy`, so every pointer to it holds.
     TEAM-ADAPTED, not verbatim:
     - four house rules, each marked *house rule* where it sits: a label says what is needed in a newcomer's words and a
       group label names each member (Labels name what is needed); no prose where the flow already says it (Prose the flow
       already says); a button confirming an errand is named for what the person did, and a button, link or menu label ends on
       its last word, with `…` only for work in progress or text cut to fit (both Verb-first buttons).
     - field errors are `ui-patterns` → `reference/forms-and-mutations.md` → *A field's error is the predicate its label
       completes*: a lowercase instruction in the operator's figures, no full stop, never restating the label. Upstream's
       full-sentence field error is that predicate; system-level errors keep the fix and where, and are written as
       separate strings where they get their own block (`ui-patterns` → `reference/lists-and-rows.md`). Where an error
       goes is `ui-patterns` → *An error sits closer to what caused it than to anything else*.
     - control status follows `ui-patterns` → *The control that caused the mutation reports its outcome*; upstream's status
       table stays for what the control doesn't carry (background saves, partial counts).
     - confirmations follow `ui-patterns` → *A confirm dialog itemises only what the press will touch* and `ux-principles` →
       reversible actions get undo, not a confirm; upstream's verb-plus-object buttons and typed-name confirmation stay,
       with the name marked as code instead of quoted.
     - no em dash or en-dash separator in any UI string, examples included; ranges take a hyphen. Only links are underlined.
     - the empty-state example sets its title by size and colour step, not weight.
     - sibling routes: upstream's `better-*` skills are pointed at this team's owners (`accessibility-review`,
       `composition`, `ui-patterns`, `design-system`) or dropped. Upstream's `agents/openai.yaml` (Codex metadata) is left out.
     - kept from the earlier copy: where the team gets context instead of a connector, and the system-level error structure.
     - `reference/reporting.md` drops upstream's `better-interface` sentence; `reference/patterns.md` takes the same
       adaptations (undo toast, partial counts, field errors and the marked typed name).
     - adapted from `vercel-labs/web-interface-guidelines` (main, sha 434b7f91364665f2f733b310ec54809bf8f37937, MIT © 2025 Vercel Labs), not upstream, so a re-sync keeps them: active voice
       (Plain words), digits for counts (One voice), language from settings never location (`reference/patterns.md` →
       Locale formatting). Its `…` on a menu option that opens a follow-up is turned down: the fourth house rule replaces it.
     - adapted from `Leonxlnx/taste-skill` (main, sha bada7b7, MIT © 2026 Leonxlnx) → upstream `references/writing.md`, `copy.md`,
       `gate.md`, not upstream, so a re-sync keeps them: one form of address (Address the reader directly), the `mailto:`
       label (Verb-first buttons), an unknown cause stays unknown (Errors), and Text that leaves the screen, Summary
       figures name their base, Say what a result is.
     - adapted from `rileycx/better-microcopy` (main, sha f9b2acd00367720aee73ebc77cc2619f1fd75f0e, 0BSD © 2026 Riley Hennigh)
       → upstream folder `better-microcopy/` (`SKILL.md` under its skills root), not upstream, so a re-sync keeps them: checking the handler and state
       changes behind each control (Inventory the existing strings first), the controls-first cover-the-body test (Prose the
       flow already says), Keep the facts that change the decision (Scope, Access, Commitment, State), action-vs-navigation
       verb distinctions (Verb-first buttons), and the source-fact comparison before returning (Reporting).
     re-sync: re-download the pinned folder from https://github.com/jakubkrehel/skills, diff against this copy, re-apply the adaptations above. -->

# UX copy

This skill writes and reviews interface copy such as labels, errors, empty states and confirmations, along with the terms that run through them. It matches the product's existing voice and flags copy that misleads people or leaves them without a way forward.

A deliberate brand voice is not a defect. Raise a departure from plain language only when it creates inconsistency, ambiguity, translation risk or a tone the stakes don't support. Rewording that merely suits your taste is not a finding.

Other owners on this team: how copy renders, including `text-transform`, truncation and smart punctuation, is `design-system`'s (type). Error markup, announcements and the attributes that carry accessible names are `accessibility-review`'s. Room for translated strings and layout is `composition`'s. How a control behaves, including when its text appears at all, is `ui-patterns`'.

## What I need from you

- **Context**: what screen, flow or feature, and what the person is trying to do.
- **Tone**: from the stakes (the table below), unless the product's voice already says.
- **Constraints**: character limits and platform guidelines.

## Inventory the existing strings first

Before writing or reviewing, find where the copy lives and read the copy around the change:

1. Search for the translation call (`t(`, `i18n.`, `<FormattedMessage`, `$t(`) and the locale files it reads, such as `locales/**/*.json`, `messages/*.json`, `*.po` and `*.strings`. Copy may also come from a CMS or the API.
2. List the noun used for each object and the verb used for each action, as in "project" or "workspace" and "Delete" or "Remove".
3. Note the case used per element type and any voice or content style guide.
4. When code is available, read the handler and state changes behind each control; a screenshot alone cannot establish behavior. If a missing fact would change the user's decision, ask one focused question or flag the gap outside the UI; never guess a policy, deadline or guarantee.

New copy uses the terms on that list. A synonym is a finding only where the same thing is named two ways.

### Where the team gets this instead of a connector

Context comes from the repo and the design:

- **Voice, terminology and existing patterns**: the repo's own strings, which the inventory above reads. A product's vocabulary is already in its components, and matching it beats inventing a better word for something users have already learned.
- **Screen context and the full flow**: the approved design spec's screen inventory and flows, plus the route and component files.
- **Character limits and layout constraints**: the design plan or the returned design. Where neither settles it, say the string is length-sensitive and give a short alternative rather than guessing a cap.

## One voice, one vocabulary

The product has one voice and its existing copy establishes it. A local edit does not get to invent a new one. If it's "Archive" in the menu, it isn't "Move to storage" in the toast.

Counts are digits: "8 deployments", not "eight deployments". Digits scan faster and line up with the other counts on the screen.

A multi-step flow uses one vocabulary throughout: "Get started" to enter, either "Continue" or "Next" to advance, "Done" to finish. Tone flexes with the stakes:

| Context | Tone |
| --- | --- |
| Success, onboarding, empty states | Warm, can be light; a state word (`Saved`) over cheer |
| Routine actions, settings | Neutral, minimal |
| Errors, destructive confirmations | Calm, plain, zero playfulness |
| Data loss, security | Serious, explicit |

## Labels name what is needed

*House rule:* a label says what is needed or what the thing is, in words a newcomer already knows (not `look for`, not `finalize your order`). A label for a group names each member it covers ("Card, wallet and bank transfer"), not a vague umbrella such as a processor's name.

## Prose the flow already says

*House rule:* no prose where the flow already says it. A line describing what the screen already demonstrates, a caption naming what the picture shows and a tooltip restating its label are cut, not reworded: `ui-patterns` → `reference/text-and-icons.md` → *Explanatory prose enters on request*. An empty state, an error, a confirm or a refusal is held to the same test and keeps only what the rest of its screen doesn't say, so where a heading already says what happened, an error's text starts at what to do next: same file → *A line earns its place against the rest of its screen*.

Write the controls first, then cover the body and read only the title, current values and controls. Restore only the facts someone could still misunderstand; omit a whole text slot when it adds nothing, and leave good copy unchanged.

## Keep the facts that change the decision

Help someone predict what happens next; a shorter version that changes the answer fails. Check only the points relevant to the screen:

- **Scope.** Name the affected object, account or count. In a table, distinguish selected rows, the page, all matches and the workspace, and state the real scope when an action includes more than the selection. For exports, keep the file format, unexpected fields, recipient, delivery method and expiry.
- **Access.** Separate role, seat cost and sign-in status. State who gains which rights, what stays restricted and when sharing starts. Split rules by trigger when powers change, combine time periods when the rule stays the same, and keep the qualifying noun when shortening would broaden access.
- **Commitment.** For cancellations, state when access ends, whether renewal stops, what is refunded and what is still due, with dates and amounts. Distinguish removing, moving to trash and permanent loss, and say who can recover what and until when.
- **State.** Distinguish first use, no matches, loading and failure. In an error, name what survived if known. Match feedback to pending, sent or delivered, keep a real undo window explicit, and never invent a retry, timer or control.

## Address the reader directly

In instructional copy, write "you", not "the user". In errors, "we" reads as deflection, so prefer "Unable to load content. Check your connection and try again." An established first-person voice can stay in low-stakes copy where it still reads clearly.

Use possessives sparingly: "Favorites" beats "Your favorites". Never mix perspectives in one flow, such as "My account" beside "Your settings".

In a language with a formal and an informal *you* (du and Sie, tu and vous), the product picks one and keeps it on every screen, errors and emails included. A switch reads as two authors.

## Plain words over clever ones

Choose words a tired reader gets on the first pass, and delete every word that does no work. Write in the active voice, action first: "Install the CLI", not "The CLI will be installed". No idioms, no colloquialisms and no humor that won't translate.

Skip unnecessary gender: "Subscribers can post recipes", not "each subscriber can post his or her recipes". Match the input device: "tap" on touch, "click" with a pointer, "select" when both are possible.

No em dash and no en dash used as a separator in any UI string, examples in this skill included. Restructure with a period, a comma, a colon or two strings; a range takes a hyphen (`Mon-Fri`, `$40-80`).

## Build strings whole

Never assemble a sentence from fragments around a variable (`"You have " + n + " new messages"`), because word order changes per language. Write one message with placeholders, and use the locale's plural rules rather than `n === 1 ? "" : "s"`. Many languages have more than two plural forms. Format numbers, dates and lists through `Intl`. Recipes are in [reference/patterns.md](reference/patterns.md) under [plurals](reference/patterns.md#plurals-and-placeholders) and [locale formatting](reference/patterns.md#locale-formatting).

## Verb-first buttons

A button label starts with a verb naming the action: "Send", "Save draft", "Delete project". Never "OK!" or "Let's go!". Separate requesting from joining, opening a picker from executing a command, and closing from declining.

*House rule, the stated exception:* a button that confirms an errand the person did is named for what they just did ("I've messaged them"), not for the next state.

*House rule:* a button, link or menu label ends on its last word, even when a question, dialog or menu follows: "Export", not "Export…" or "Export...". Its accessible name does the same. `…` stays for work in progress ("Saving…"), text cut to fit and the hint inside an empty field, whose words follow *Placeholders show an example*.

A `mailto:` link opens a draft in the person's mail app, so its label says that: "Email us", never "Send request" or "Submit". A send verb makes them think the request has gone when only a draft has opened.

An icon-only button's accessible name follows the verb rule. It names the action, "Delete project", never the glyph, "Trash icon". The attribute that carries it is `accessibility-review`'s.

## Links describe their destination

Link text makes sense out of context, because screen-reader users navigate by a list of the page's links. Write "Read the billing docs", never "Click here".

A bare "Learn more" breaks down as soon as two appear on one page. Suffix each one: "Learn more about exports". Only links are underlined, so link text is the one text that carries an underline, and nothing else does.

## One capitalization policy

Pick title case or sentence case per element type, then apply it to every instance of that type. Sentence case is the default where the project has no policy. "Save Changes" beside "Discard changes" reads as sloppiness.

## Settings describe the ON state

Label a toggle for what happens when it is on. "Send read receipts" lets users infer the off state; "Don't send read receipts" turns the toggle into a double negative.

Link straight to a referenced setting rather than describing the path to it: a "Notification settings" link, not "Go to Settings > Notifications > Email".

## Errors say how to fix, next to where it broke

An error is an instruction. Where it goes is `ui-patterns` → `reference/forms-and-mutations.md` → *An error sits closer to what caused it than to anything else*. There are two kinds.

**A field's error** is the predicate its label completes (`ui-patterns` → `reference/forms-and-mutations.md` → *A field's error is the predicate its label completes*): a lowercase instruction in the operator's own figures, no full stop, never restating the label.

| Bad | Good |
| --- | --- |
| Password is too short | `at least 8 characters` |
| Invalid date | `use DD/MM/YYYY` |
| Amount out of range. | `between $10 and $50,000` |

**A system-level error** stands alone, so it carries the structure: what happened, why, and what to do next, with the fix and where.

| Bad | Good |
| --- | --- |
| Oops! Something went wrong. | Unable to save. Check your connection and try again. |
| Payment failed | Payment declined. Your bank declined the card. Try a different card or contact your bank. |

Where such an error gets its own block on the screen, write what happened and why, what to do next, and any code or quoted words as separate strings, each drawn in its own style: `ui-patterns` → `reference/lists-and-rows.md` → *Each fact about an item gets its own place*.

Give the why only when the code knows it. When the cause or the result is unknown, say so ("Unable to save. The cause isn't known yet. Try again or contact support."); never write a guessed cause as fact, because a confident wrong cause sends the person down the wrong fix.

No blame, no "oops" and no exclamation marks. Phrase hints positively, as in "Use at least 8 characters" rather than "Don't use fewer than 8". Show a known requirement as helper text before input, not only in the error, where the flow doesn't already say it. When the same error keeps firing, redesign the interaction so it cannot happen.

## Undo beats confirmation

Prefer undo when the action can be reversed and people perform it often, such as archiving, moving or deleting into a trash (`ux-principles` → *Reversible actions get undo, not a confirmation dialog*). Act at once and offer undo in the result: "Project archived. Undo".

Confirm before acting when the action cannot be reversed, affects other people or destroys many items at once. The confirmation repeats the consequence, so the dialog is answerable without reading the body, and it itemises only what the press will touch (`ui-patterns` → `reference/forms-and-mutations.md` → *A confirm dialog itemises only what the press will touch*):

- The title names the action and the object, "Delete 'Q3 report'?", never "Are you sure?".
- The body says what is lost and what cannot be recovered, with counts where they apply.
- The buttons are verb plus object, `Delete project` and `Cancel`, never `Yes` and `No`.
- For an account, a workspace or a repository, ask the person to type the object's name.

Templates are in [reference/patterns.md](reference/patterns.md#destructive-flows). The destructive button's color belongs to the design (`design-system`).

## Empty states point forward

An empty state says what this place is and how to fill it, and offers one clear next action:

```html
<!-- Bad: a shrug -->
<p>No results.</p>

<!-- Good: orientation plus a next step -->
<p class="text-base text-zinc-900">No projects yet</p>
<p class="text-sm text-zinc-500">Projects keep your tasks and files together.</p>
<button class="mt-4">Create a project</button>
```

A filtered empty state names the query and offers an exit: "No results for 'quarterly'. Clear filters". Never park persistent information in an empty state. It disappears the moment content exists.

## Loading, saving and success

The control the person pressed reports its own outcome in place: `Save`, then `Saving…`, then `Saved`, and a toast only for an outcome on another screen (`ui-patterns` → `reference/forms-and-mutations.md` → *The control that caused the mutation reports its outcome*). The status table in [reference/patterns.md](reference/patterns.md#status-copy) covers what the control doesn't carry: background saves, partial counts, a locked action the reader can unlock and a failure away from its control.

## Text that leaves the screen stands alone

Text the person copies, shares or exports (a booking summary, a share line, a calendar entry) is read with none of the screen around it. It carries who, when, where, the price terms and what happens next, in words; never "see above" or "this one".

## Summary figures name their base

A summary states its main finding first. Every rate names its base ("12% of 340 orders"), and where a count and its rate move apart, the same line says why. Round once, from the raw counts; a total under a filter is `ui-patterns` → `reference/lists-and-rows.md` → *A total under a filter is the sum of the filtered rows, rounded once*. A rate without its base misleads, and rounding twice changes the total.

## Say what a result is

A related match is labelled as related, never shown as the answer. A scripted demo says it is scripted. A query the product couldn't read gets an example of wording that works. Sample data in a first working view carries one `Example` label, not one per row. The flag behind each label is `ui-patterns` → `reference/ai-surfaces.md` → *A reply says when it is a near match or a script*. Unlabelled, the reader trusts a guess or a script as their own result.

## Placeholders show an example

A placeholder shows a realistic example in the format the field accepts, `name@example.com` or `DD/MM/YYYY`, never an instruction. Whether the field also needs a visible label is `accessibility-review`'s.

## Before you finish

| Detection pattern | Fix |
| --- | --- |
| `Click here`, a link reading `here` or two identical `Learn more` links | Name the destination |
| `Oops`, `Something went wrong` or `!` in an error string | Say what failed and the next step |
| `" + n + "`, a template literal holding a sentence fragment, or `=== 1 ? "" : "s"` | One message with a plural argument |
| `>OK<`, `>Yes<` or `>No<` on a dialog button | Verb plus object |
| `Are you sure` | Name the action and the object |
| `successfully` | Cut it: "Changes saved" |
| `Please` in a routine instruction | Cut it |
| A toggle label starting `Don't`, `Disable` or `Hide` | Describe the ON state |
| `aria-label="Trash"`, `"Close icon"` or `"X"` | Name the action: "Delete project", "Close dialog" |
| `toLocaleDateString()` with no locale, or a date built from `getMonth()` | `Intl.DateTimeFormat` with the user's locale |
| `Save Changes` beside `Discard changes` | One case per element type |
| A field error that restates its label or ends with a full stop | The predicate: `required`, `at least 8 characters` |
| `—` or `–` inside a string | Restructure; a range takes a hyphen |
| `…` or `...` ending a button, link or menu label, except for work in progress or text cut to fit | Cut it: "Export" |
| `→`, `->`, `›`, `✓`, `•`, an emoji or another character typed as an icon, a menu path joined by `>` included | The word, or the project's icon: "API keys, under Developers" (`ui-patterns` → `reference/text-and-icons.md` → *An icon is drawn from the icon set, never typed as a character*) |
| A `mailto:` link labelled `Send`, `Submit` or `Request` | Name the draft: "Email us" |
| A rate or percentage with no count beside it | Name the base: "12% of 340 orders" |

## Reporting

**Verification.** Check every label against the action it invokes, every error for a stated fix and every term against the inventory. Compare the finished copy against the source facts (every actor, restriction, amount, time and recovery path), restore any missing consequence at the point of choice, and cut duplicate statements of the same fact. Read locale files as well as components. Report strings supplied by the server or a CMS that you could not see as `Not verified`.

A standalone review takes its severity ladder and format from [reference/reporting.md](reference/reporting.md).
