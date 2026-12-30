#!/bin/bash
# table tests for check-handoff.sh: each case is a brief, the seat it goes to,
# and whether the gate refuses it. run: bash hooks/check-handoff.test.sh
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
hook="$here/check-handoff.sh"

# a sandboxed home so refusals log nowhere real, and a cwd holding no files the
# verbatim check could treat as canon.
sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
mkdir -p "$sandbox/home/.claude" "$sandbox/cwd"
printf '# machine\n- MacBook Air — **8 cores, 8 GB RAM**.\n' > "$sandbox/home/.claude/CLAUDE.md"

pass=0 fail=0
# expect: refuse | allow | supply. needle: text the refusal reason must contain,
# or on supply, the text the hook appends to the brief instead of refusing.
check() {
  local expect=$1 seat=$2 prompt=$3 needle=${4:-}
  local input out code
  # inbox.md keeps the channel injection out of the allow path's output
  input=$(jq -nc --arg s "$seat" --arg p "$prompt inbox.md" \
    '{session_id:"test", cwd:"/x", tool_input:{subagent_type:$s, prompt:$p, description:"t"}}')
  out=$(cd "$sandbox/cwd" && printf '%s' "$input" | env -u KRU_HOME -u KRU_PROJECT_STORE -u KRU_STORE_URL -u KRU_NO_GATE -u CLAUDE_PLUGIN_OPTION_KRU_NO_GATE -u CLAUDE_PLUGIN_ROOT HOME="$sandbox/home" bash "$hook" "$root" 2>&1)
  code=$?
  local ok=true
  if [ "$expect" = refuse ]; then
    [ "$code" -eq 2 ] || ok=false
    [ -n "$needle" ] && ! printf '%s' "$out" | grep -qF "$needle" && ok=false
  elif [ "$expect" = supply ]; then
    [ "$code" -eq 0 ] || ok=false
    printf '%s' "$out" | grep -qF "$needle" || ok=false
  else
    [ "$code" -eq 0 ] || ok=false
    [ -z "$out" ] || ok=false
  fi
  if $ok; then pass=$((pass + 1)); else
    fail=$((fail + 1))
    printf 'FAIL (%s, exit %s): %s\n  %s\n' "$expect" "$code" "$prompt" "$out"
  fi
}

ui=kru:react-ui-builder

# planner — a brief naming no written brief.md is refused, and the reason
# carries the pointer to the brief skill intact
check refuse kru:planner "Plan the checkout rewrite." "SKILL.md\` first and point"
check allow kru:planner "Read the brief at plan/checkout/brief.md and write the spec."

# comment standard — the paraphrase is refused
check refuse $ui "Build the form. Preserve existing comments in the file." "comment standard"
check refuse $ui "Build the form. Comments already in the file survive your edit." "comment standard"
check refuse $ui "Build the form. Keep all comments." "comment standard"
check refuse $ui "Build the form. Write comments in lowercase." "comment standard"
check refuse $ui "Build the form. Write comments in the file's own voice." "comment standard"
check refuse $ui "Build the form. Match the case and grammar of the surrounding comments." "comment standard"
check refuse $ui "Build the form. Comments should be full sentences, capitalized." "comment standard"

# ...and slice content naming one comment is not the standard — each of these
# was a real refusal the gate had no business making
check allow $ui "Add \`readonly ticker: string;\` with a lowercase doc comment naming the base asset."
check allow $ui "Add a comment on the empty-input case: the API returns 204, not an empty list."
check allow $ui "Must keep: same 50px field height (\`--field-size\` comment in that css file)."
check allow $ui "Keep the narrowing on the path that confirms, and keep what its comment says true."
check allow $ui "Update the comments above the effect to match the new mechanism."
# a class-wide quantifier holds the refusal even beside a backticked identifier
check refuse $ui "Keep existing comments; update the \`SKIP_STATUSES\` comment if it goes stale." "comment standard"
# comment standard — a brief naming what one comment says is not the standard
check allow $ui "Add a comment about the contact email being kept for receipts."
check allow $ui "Keep the comment on the fee calc."
# a singular comment the slice writes or fixes is slice content — each was a real refusal
check allow $ui "Make it count the row's real floor, keep the comment exact."
check allow $ui "Keep their names and assertions; add a one-line comment naming the case."
check allow $ui "Make the key a plain object; keep lazy read only if a real reason exists, and fix the comment."
check allow $ui "Write that rule as the comment at the place the sentence is kept."
check allow $ui "Leave a comment explaining why the draft is retained."
# one file's own comments, named with its other contents — each was a real refusal
check allow $ui "Fix the script so a fresh session gets pnpm first on PATH. Keep its existing structure and comments."
check allow $ui "Fold the column into 0062 (regenerate with drizzle-kit, keep its hand edits: lock_timeout, npos-before-dists order, comments, NOT VALID check)."

check allow $ui "Keep it as one named constant in the module, with a comment naming the docs URL."
# ...even under markdown emphasis, and "existing" on one comment points at it
check allow $ui "\`Coded\` becomes \`Coding\`. **Keep its existing comment** about the two a catalogue would most plausibly grow back."
# a preservation list names its own slice; only the comments clause is the standard
check refuse $ui "No hamburger menu; keep h-16, scrolled/unscrolled color logic, and existing comments intact." "cut that clause"
# comment standard misfires from the refusal log — each must allow
check allow kru:sqlite-architect "Does every comment keep its row, rowid, text and references? Are the triggers on comment and issue working?"
check allow kru:sqlite-architect "Check flags that keep two versions of a behavior alive, and stale comments."
check allow kru:sqlite-architect "Check flags that keep two versions alive, or unused comments."
check allow $ui "Facts to keep in the TERMS_POSTED comment: it is the October 2026 posting date."
check allow $ui "- packages/app/src/worker.spec.ts — comment-only (capital T lowercased)."

# scan 3 report-back — a fallback whose trigger is named resolves the call
check refuse $ui "Use a spinner or a skeleton for the press, and say which one you chose." "open design call"
check allow $ui "Show a loading state on the press. If the wiring can't do that without a route change, give the Chat entry in \`EditorEntries\` a busy state instead, and say which one you chose."
# a mechanism the seat measures against a named bound, or a named fix it may
# depart from, reports back without delegating — each was a real refusal
check allow kru:postgres-architect "Choose the key that gives both; say what you chose."
check allow kru:postgres-architect "Key it on the owed total. Depart from this key if the code shows otherwise, and say what you used instead."
check allow $ui "Fall back to a USD figure derived from the dist's own USD columns if they exist (report what you used)."
check allow $ui "Assert the init call by mocking the module, or whatever is practical — say what you chose."
check refuse $ui "Pick a modal or a drawer for the editor and report what you decided." "open design call"

# machine budget
check refuse $ui "Run vitest one file at a time on this machine." "machine budget"
check refuse $ui "The box has 8 GB so be careful." "machine budget"
check allow $ui "Migrate one table at a time."
check allow $ui "The R2 object cap is 5 GB."
# a figure about the deployed resource is slice content, not the dev machine
check allow kru:fly-platform-engineer "Resize the Machine to 8 GB in fly.toml."

# coordinates and hedges
check refuse $ui "Edit src/Form.tsx:42 to add the field." "coordinates"
check refuse $ui "The cursor math in \`donor.ts ~:54-59\` drops the last page." "coordinates"
check refuse $ui "The guard in \`donor.ts\` ~L218-233 drops the last page." "coordinates"
check refuse $ui "The guard in donor.ts:~175 drops the last page." "coordinates"
check refuse $ui "Status may mean archived here." "hedged term"
check allow $ui "Edit the SignupForm component in src/Form.tsx."
# a coordinate inside quoted tool output is evidence, not an asserted location
check allow $ui "Fix the crash in \`addToCart\` (src/cart.ts). The failing run:
\`\`\`
TypeError: cannot read 'qty' of undefined
    at addToCart (src/cart.ts:42:7)
\`\`\`"
check allow $ui "Fix the crash in \`addToCart\`. Observed:
> at addToCart (src/cart.ts:42:7)"
# ...but one outside the quote is still refused
check refuse $ui "Fix src/cart.ts:42. Observed:
\`\`\`
at addToCart (src/cart.ts:42:7)
\`\`\`" "coordinates"
# a hedge over named causes, each answer's action named, is the investigation
check allow $ui "Unclear whether the stale total comes from the cache or the query: reproduce, report which, fix that one."
check allow $ui "An empty \`status\` may mean the IPN beat the order row; handle both."

# a review seat's report path is supplied, not refused over — the same literal
# on every review brief, where a refusal costs a whole re-dispatch
check supply kru:code-reviewer "Review the signup diff." "kru-review"
# the supplied path carries the slice slug from the description, so two reviews don't share a file
check supply kru:code-reviewer "Review the signup diff." "code-reviewer-t.md"
check allow kru:code-reviewer "Review the signup diff. report: /tmp/kru-review/p/code-reviewer-signup.md"

# shadow scans log to the refusal log and let the dispatch through
# shadow_lines [scan] — every shadow line, or those whose reasons name one scan
shadow_lines() { find "$sandbox/home" -name refusals.jsonl -exec cat {} + 2>/dev/null | grep '"shadow":true' | grep -c "${1:-}" ; }
before=$(shadow_lines)
# a brief asking for the return-pass line restates Block O
check refuse $ui "Build the form. Return with a \`Return pass: <typecheck> · <tests>\` line." "Block O"
check refuse $ui "Build the form. **Return:** files changed, tests added, your Return pass line." "Block O"
after=$(shadow_lines)
# a clean brief writes nothing
check allow $ui "Build the form per the build spec in plan/form/spec.md. The field is required."
[ "$(shadow_lines)" -eq "$after" ] && pass=$((pass + 1)) || { fail=$((fail + 1)); printf 'FAIL (clean): shadow line written\n'; }

# grouping: a file under another seat's sheet directory logs a shadow line
mkdir -p "$sandbox/sheet/.claude"
printf 'ui         kru:react-ui-builder     ← `packages/ui` components\nroutes     kru:react-router-builder ← `apps/console/src/routes`, `apps/console/src/api`\nemails     `packages/emails` templates; schema via kru:drizzle\n' > "$sandbox/sheet/.claude/CLAUDE.md"
sheet_check() {
  local seat=$1 prompt=$2 want=$3 reason_needle=${4:-'grouping: "'}
  local b a input out rlog
  b=$(shadow_lines 'grouping')
  input=$(jq -nc --arg s "$seat" --arg p "$prompt inbox.md" --arg c "$sandbox/sheet" \
    '{session_id:"test", cwd:$c, tool_input:{subagent_type:$s, prompt:$p, description:"t"}}')
  out=$(cd "$sandbox/cwd" && printf '%s' "$input" | env -u KRU_HOME -u KRU_PROJECT_STORE -u KRU_STORE_URL -u KRU_NO_GATE -u CLAUDE_PLUGIN_OPTION_KRU_NO_GATE -u CLAUDE_PLUGIN_ROOT HOME="$sandbox/home" bash "$hook" "$root" 2>&1)
  a=$(shadow_lines 'grouping')
  if [ "$a" -eq $((b + want)) ]; then pass=$((pass + 1)); else
    fail=$((fail + 1)); printf 'FAIL (grouping %s): %s -> %s on: %s\n  %s\n' "$want" "$b" "$a" "$prompt" "$out"; fi
  if [ "$want" -eq 1 ]; then
    rlog=$(find "$sandbox/home" -name refusals.jsonl 2>/dev/null | head -1)
    tail -1 "$rlog" | jq -r '.reasons' | grep -qF "$reason_needle" && pass=$((pass + 1)) || { fail=$((fail + 1)); printf 'FAIL (grouping reason): %s (want %s)\n' "$prompt" "$reason_needle"; }
  fi
}
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\` and wire \`apps/console/src/api/client.ts\`." 1
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\`." 0
sheet_check kru:react-router-builder "Wire the loader in \`apps/console/src/routes/home.tsx\` and add the \`tone\` prop to \`packages/ui/card.tsx\`." 1
# a skill named on a sheet line owns no directory
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\` and the note in \`packages/emails/CLAUDE.md\`." 0
sheet_check kru:code-reviewer "Review \`packages/ui/card.tsx\` and \`apps/console/src/api/client.ts\`. report: /tmp/kru-review/p/code-reviewer-x.md" 0
# a read-only seat reads every lane, even one the sheet gives it directories in
printf 'review     kru:code-reviewer        ← `apps/console/src/routes`\n' >> "$sandbox/sheet/.claude/CLAUDE.md"
sheet_check kru:code-reviewer "Review \`apps/console/src/routes/home.tsx\` and \`packages/ui/card.tsx\`. report: /tmp/kru-review/p/code-reviewer-x.md" 0

# a scoped package is a dependency, not a directory the sheet hands out
printf 'data       kru:turso-specialist     ← `src/db`, `@libsql/client`\n' >> "$sandbox/sheet/.claude/CLAUDE.md"
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\`; the store reads through \`@libsql/client\` 0.18.0." 0
# a path handed to its owner is named for reading
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\`. Read how \`src/db/store.ts\` loads it (one line in your report if it's off; the data seat owns that file)." 0
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\` and the query in \`src/db/store.ts\`." 1

# a version or a passage the brief names is slice content: no shadow line
printf 'routes     kru:react-router-builder ← react-router 8.3.0 framework mode\n' >> "$sandbox/sheet/.claude/CLAUDE.md"
sheet_check kru:react-router-builder "Fix the loader in \`apps/console/src/routes/home.tsx\` — it runs on 8.3.0." 0
# a path named only as context for another seat's mount is not an edit target
printf 'pages      kru:sveltekit-builder    ← `src/routes`\n' >> "$sandbox/sheet/.claude/CLAUDE.md"
sheet_check kru:react-ui-builder "Style the card in \`packages/ui/card.tsx\`; mounted by \`src/routes/+page.svelte\`, leave it." 0
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\` and wire \`src/routes/+page.svelte\`." 1 'grouping: "src/routes/+page.svelte"'
# a bare sheet directory is a read or fence pointer, not an edit target
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\`; the pages under \`src/routes\` use it." 0
# a fence around a parallel builder's files names them so this seat stays out
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\`. Another builder concurrently edits \`src/routes/+page.svelte\` — don't touch those." 0
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\` (a route builder is wiring \`src/routes/+page.svelte\` in parallel)." 0
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\`; read \`src/db/store.ts\` as it calls into your lane; that file belongs to the data seat." 0
# a look-back that says it reads only names every lane it reads
sheet_check kru:react-ui-builder "Look-back, read-only: \`packages/ui/card.tsx\` and \`src/db/store.ts\`." 0
# a fence in other words, and a path ending at closing punctuation
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\`. Out of lane: src/db/store.ts." 0

# misfires from the refusal log, each a real refusal the gate had no business making
check allow $ui "Draw a divider line 12px under the heading, per the build spec."
check refuse $ui "The guard at line 12 drops the last page." '"line 12"'
check allow kru:test-writer "Cover the guard. Add a \`Return pass:\` line."
check allow $ui "Add or keep no work, tests or comments whose only purpose is keeping old behaviour."
check allow $ui "Keep the test short and in the file's style; comments only where the case is unclear."
check allow $ui "Keep the describe's intent comment true."
# the hook's own appended paragraph, re-sent, is not the lead's text
check allow $ui "Build the form per the build spec.

kru hook — learnings channel: a durable, cross-project preference you hit mid-task (the user rejected X twice and chose Y), or what moving a library to a new major broke or needed (naming its kru skill), goes as one line to /x/inbox.md. Journaling, not derailing."
# a look-back brief to a stack seat gets the report path
check supply kru:react-ui-builder "Look-back over the card lane against the build spec; findings only." "kru-review"

# official-sources and coordinates-approx — refused
check refuse $ui "Build the card per the build spec. Use the official docs via context7." "official-sources"
check refuse $ui "Build the card per the build spec. Check docs, not training data." "official-sources"
check refuse $ui "Build the card per the build spec. Read the API instead of your memory." "official-sources"
# storage/RAM phrasing and fenced code must not trigger official-sources
check allow $ui "Build the card per the build spec. Cache sessions in Redis instead of memory."
check allow $ui "Build the card per the build spec. Store uploads in R2, not memory."
check allow $ui "Build the card per the build spec. Example note:
\`\`\`
# use context7
\`\`\`"
check refuse $ui "Build the card per the build spec. The total sits in \`summary.ts ~139\`." "coordinates-approx"
check refuse $ui "Build the card per the build spec. Check lines ~40 for the guard." "coordinates-approx"
check refuse kru:fly-platform-engineer "Check Dockerfile:12 for the base image." "coordinates-approx"
check refuse kru:zig-developer "Check main.zig:42 for the allocator." "coordinates-approx"
# version, bundle-size, measurement and fenced quotes must not trigger coordinates-approx
check allow $ui "Build the card per the build spec. Keep bundle.js ~120KB, Next.js ~16, and divider line ~12px."
check allow $ui "Build the card per the build spec. Observed:
\`\`\`
summary.ts ~139
\`\`\`"
# when coords already fires, coordinates-approx must not double-report
coord_both_out=$(jq -nc --arg s "$ui" --arg p "Build the card per the build spec. Check \`src/card.ts:12\` and \`summary.ts ~139\`. inbox.md" \
  '{session_id:"test", cwd:"/x", tool_input:{subagent_type:$s, prompt:$p, description:"t"}}' |
  env -u KRU_HOME -u KRU_PROJECT_STORE -u KRU_STORE_URL -u KRU_NO_GATE -u CLAUDE_PLUGIN_OPTION_KRU_NO_GATE -u CLAUDE_PLUGIN_ROOT HOME="$sandbox/home" bash "$hook" "$root" 2>&1)
coord_both_rc=$?
if [ "$coord_both_rc" -eq 2 ] && printf '%s' "$coord_both_out" | grep -qF "coordinates instead of named anchors" && ! printf '%s' "$coord_both_out" | grep -qF "coordinates-approx"; then
  pass=$((pass + 1))
else
  fail=$((fail + 1)); printf 'FAIL (coords no double-report, exit %s): %s\n' "$coord_both_rc" "$coord_both_out"
fi

# new scans start in shadow: they log and let the dispatch through
shadow_check() { # seat prompt scan [want=1] [desc="t"]
  local want=${4:-1} desc=${5:-t} b a input out code
  b=$(shadow_lines "$3")
  input=$(jq -nc --arg s "$1" --arg p "$2 inbox.md" --arg d "$desc" \
    '{session_id:"test", cwd:"/x", tool_input:{subagent_type:$s, prompt:$p, description:$d}}')
  out=$(cd "$sandbox/cwd" && printf '%s' "$input" | env -u KRU_HOME -u KRU_PROJECT_STORE -u KRU_STORE_URL -u KRU_NO_GATE -u CLAUDE_PLUGIN_OPTION_KRU_NO_GATE -u CLAUDE_PLUGIN_ROOT HOME="$sandbox/home" bash "$hook" "$root" 2>&1)
  code=$?
  a=$(shadow_lines "$3")
  if [ "$code" -eq 0 ] && [ -z "$out" ] && [ "$a" -eq $((b + want)) ]; then pass=$((pass + 1)); else
    fail=$((fail + 1)); printf 'FAIL (shadow %s want %s, exit %s): %s\n  %s\n' "$3" "$want" "$code" "$2" "$out"; fi
}
shadow_check $ui "Build the card per the build spec. Spinner or skeleton is your call." "open-call"
shadow_check $ui "Build the card per the build spec. Record your call and its reason in the commit message." "open-call" 0
shadow_check $ui "Build the card per the build spec. The fix is to clamp the index." "settled-fix"
shadow_check $ui "Look-back, read-only: the fix is to clamp the index. report: /tmp/kru-review/p/r.md" "settled-fix" 0
shadow_check $ui "Build the card per the build spec. Say whether the fix is add, rewrite or delete." "settled-fix" 0
shadow_check $ui "Build the card per the build spec. Return exact replacement text where the fix is wording." "settled-fix" 0
shadow_check $ui "Build the card per the build spec. Say plainly if the claim or the fix is wrong." "settled-fix" 0
shadow_check kru:node-developer "Write the Zig helper; no seat owns zig here so take it." "no-seat"
shadow_check kru:node-developer "Look-back, read-only: docs/embed.md (no seat owns docs; it rides with you). report: /tmp/kru-review/p/r.md" "no-seat" 0
shadow_check $ui "Build the card with a tone prop." "no-design-pointer"
shadow_check $ui "Adjust the card padding." "no-design-pointer" 0 "Fix: card spacing"
shadow_check $ui "Update the donor message copy on the receipt panel." "no-design-pointer" 0 "Donor where-it-goes copy"
shadow_check $ui "Apply the bug fix for the collapsed menu trigger." "no-design-pointer" 0 "t"

# grouping: parallel fence phrasing and toolchain-engineer config files
printf 'node       kru:node-developer       ← `packages/ops`\ntools      kru:toolchain-engineer   ← `packages/tooling`\n' >> "$sandbox/sheet/.claude/CLAUDE.md"
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\`. One seat is still editing apps/console/src/api/client.ts." 0
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\`. One seat is editing apps/console/src/api/client.ts." 0
sheet_check kru:toolchain-engineer "Update \`packages/ops/tsconfig.json\` and \`packages/ops/biome.jsonc\`." 0
sheet_check kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\` and update \`packages/ops/tsconfig.json\`." 1
sheet_check kru:toolchain-engineer "Update \`packages/ops/src/cli.ts\`." 1

# scans that read the repo's always-loaded files
printf -- '- UI strings say what a fundraiser says, never what the database calls it.\n<!-- kru v0.290.0 -->\n- Contrast meets WCAG 1.4.3.\nserver     kru:express-builder      ← the Node server, route modules, server domain logic\n' >> "$sandbox/sheet/.claude/CLAUDE.md"
sheet_shadow() { # seat prompt scan want
  local b a input out code
  b=$(shadow_lines "$3")
  input=$(jq -nc --arg s "$1" --arg p "$2 inbox.md" --arg c "$sandbox/sheet" \
    '{session_id:"test", cwd:$c, tool_input:{subagent_type:$s, prompt:$p, description:"t"}}')
  out=$(cd "$sandbox/cwd" && printf '%s' "$input" | env -u KRU_HOME -u KRU_PROJECT_STORE -u KRU_STORE_URL -u KRU_NO_GATE -u CLAUDE_PLUGIN_OPTION_KRU_NO_GATE -u CLAUDE_PLUGIN_ROOT HOME="$sandbox/home" bash "$hook" "$root" 2>&1)
  code=$?
  a=$(shadow_lines "$3")
  if [ "$code" -eq 0 ] && [ -z "$out" ] && [ "$a" -eq $((b + $4)) ]; then pass=$((pass + 1)); else
    fail=$((fail + 1)); printf 'FAIL (%s %s, exit %s): %s\n  %s\n' "$3" "$4" "$code" "$2" "$out"; fi
}
sheet_shadow kru:react-router-builder "Fix the loader in \`apps/console/src/routes/home.tsx\`; it runs on react-router 8.3.0." version-pin 1
sheet_shadow kru:react-router-builder "Fix the loader in \`apps/console/src/routes/home.tsx\` — it runs on 8.3.0." version-pin 0
sheet_shadow kru:react-router-builder "Align with kru v0.290.0 testing rules and check WCAG 1.4.3 contrast." version-pin 0
sheet_shadow kru:react-router-builder "In strings never use what the database calls it, say instead what each fundraiser says." paraphrase 1
sheet_shadow kru:react-router-builder "Fix the loader so the donation total reads the settled amount from the order row." paraphrase 0
sheet_shadow kru:express-builder "Read .claude/CLAUDE.md (your line: the Node server, route modules, server domain logic)." paraphrase 0
sheet_shadow kru:express-builder ".claude/CLAUDE.md (sheet line: the Node server, route modules, server domain logic)." paraphrase 0
sheet_shadow kru:express-builder "Read .claude/CLAUDE.md (sheet line: setup; the Node server, route modules, server domain logic)." paraphrase 0

# .agents/rules/kru.md is read for both sheet-lane grouping and always-loaded canon scans
mkdir -p "$sandbox/agents-sheet/.agents/rules" "$sandbox/agents-sheet/.claude"
printf 'ui         kru:react-ui-builder     ← `packages/ui` components\nroutes     kru:react-router-builder ← react-router 8.5.4, `apps/web/routes`\n- Never render raw database keys in donor emails.\n' > "$sandbox/agents-sheet/.agents/rules/kru.md"
printf -- '- Keep webhook handlers idempotent across duplicate retries.\n' > "$sandbox/agents-sheet/.agents/rules/extra.md"
printf 'ui         kru:svelte-ui-builder    ← `packages/ui` components\n' > "$sandbox/agents-sheet/.claude/CLAUDE.md"
agents_sheet_shadow() { # seat prompt scan want
  local b a input out code
  b=$(shadow_lines "$3")
  input=$(jq -nc --arg s "$1" --arg p "$2 inbox.md" --arg c "$sandbox/agents-sheet" \
    '{session_id:"test", cwd:$c, tool_input:{subagent_type:$s, prompt:$p, description:"t"}}')
  out=$(cd "$sandbox/cwd" && printf '%s' "$input" | env -u KRU_HOME -u KRU_PROJECT_STORE -u KRU_STORE_URL -u KRU_NO_GATE -u CLAUDE_PLUGIN_OPTION_KRU_NO_GATE -u CLAUDE_PLUGIN_ROOT HOME="$sandbox/home" bash "$hook" "$root" 2>&1)
  code=$?
  a=$(shadow_lines "$3")
  if [ "$code" -eq 0 ] && [ -z "$out" ] && [ "$a" -eq $((b + $4)) ]; then pass=$((pass + 1)); else
    fail=$((fail + 1)); printf 'FAIL (agents-sheet %s %s, exit %s): %s\n  %s\n' "$3" "$4" "$code" "$2" "$out"; fi
}
agents_sheet_shadow kru:react-router-builder "Wire the loader in \`apps/web/routes/home.tsx\` and edit \`packages/ui/card.tsx\`." grouping 1
agents_sheet_shadow kru:react-router-builder "Fix the loader in \`apps/web/routes/home.tsx\` on react-router 8.5.4." version-pin 1
# .agents/rules/kru.md wins over legacy .claude/CLAUDE.md when both exist
agents_sheet_shadow kru:react-ui-builder "Build the card in \`packages/ui/card.tsx\`." grouping 0
agents_sheet_shadow kru:react-router-builder "In donor emails never render raw database keys at all." paraphrase 1
# verbatim shingle refusal against both .agents/rules/kru.md and sibling .agents/rules/*.md
for vprompt in \
  "Build the template and never render raw database keys in donor emails." \
  "Update the route and keep webhook handlers idempotent across duplicate retries."
do
  vinput=$(jq -nc --arg p "$vprompt inbox.md" --arg c "$sandbox/agents-sheet" \
    '{session_id:"test", cwd:$c, tool_input:{subagent_type:"kru:react-router-builder", prompt:$p, description:"t"}}')
  vout=$(cd "$sandbox/cwd" && printf '%s' "$vinput" | env -u KRU_HOME -u KRU_PROJECT_STORE -u KRU_STORE_URL -u KRU_NO_GATE -u CLAUDE_PLUGIN_OPTION_KRU_NO_GATE -u CLAUDE_PLUGIN_ROOT HOME="$sandbox/home" bash "$hook" "$root" 2>&1)
  vcode=$?
  if [ "$vcode" -eq 2 ] && printf '%s' "$vout" | grep -qF 'restates a file verbatim:'; then pass=$((pass + 1)); else
    fail=$((fail + 1)); printf 'FAIL (agents-sheet verbatim, exit %s): %s\n  %s\n' "$vcode" "$vprompt" "$vout"; fi
done
# verbatim path barriers: brace-expanded paths and pkg@version / pnpm store tokens must allow
printf -- '- Parts: tooltip, tabs, slider, password-field, date-field, select.\n- Packages: hono@4.13.28; @modelcontextprotocol+server@2.2.0; @scope/pkg@1.2.3; zod@4.6.7.\n' >> "$sandbox/agents-sheet/.agents/rules/kru.md"
for vallow in \
  "Production code as read-only coverage subjects: components/{tooltip,tabs,slider,password-field,date-field,select}.tsx." \
  "Compare under node_modules/.pnpm: hono@4.13.13 and hono@4.13.28; @modelcontextprotocol+server@2.2.0 and @scope/pkg@1.2.3; zod@4.6.5 and zod@4.6.7."
do
  vinput=$(jq -nc --arg p "$vallow inbox.md" --arg c "$sandbox/agents-sheet" \
    '{session_id:"test", cwd:$c, tool_input:{subagent_type:"kru:test-writer", prompt:$p, description:"t"}}')
  vout=$(cd "$sandbox/cwd" && printf '%s' "$vinput" | env -u KRU_HOME -u KRU_PROJECT_STORE -u KRU_STORE_URL -u KRU_NO_GATE -u CLAUDE_PLUGIN_OPTION_KRU_NO_GATE -u CLAUDE_PLUGIN_ROOT HOME="$sandbox/home" bash "$hook" "$root" 2>&1)
  vcode=$?
  if [ "$vcode" -eq 0 ] && [ -z "$vout" ]; then pass=$((pass + 1)); else
    fail=$((fail + 1)); printf 'FAIL (agents-sheet verbatim allow, exit %s): %s\n  %s\n' "$vcode" "$vallow" "$vout"; fi
done

# the gate stays out of unknown seats
check allow general-purpose "Preserve existing comments in the file."

# the supplied report path carries the store's slug (scripts/kru-store.sh), not the directory name
mkrepo() { git init -q "$sandbox/$1" && { [ -z "${2:-}" ] || git -C "$sandbox/$1" remote add origin "$2"; }; }
mkrepo clone-a https://github.com/acme/widgets.git
mkrepo clone-b git@github.com:acme/gadgets.git
mkrepo clone-c
mkdir -p "$sandbox/clone-a/src/deep" "$sandbox/plain" "$sandbox/pinned-dir"
# slug_is <name> <want> <cwd> [VAR=value...]
slug_is() {
  local name=$1 want=$2 cwd=$3 out; shift 3
  out=$(jq -nc --arg c "$cwd" '{session_id:"slug", cwd:$c, tool_input:{subagent_type:"kru:code-reviewer", prompt:"Review the diff. inbox.md", description:"t"}}' |
    env -u KRU_HOME -u KRU_PROJECT -u KRU_PROJECT_STORE -u KRU_STORE_URL -u KRU_NO_GATE -u CLAUDE_PLUGIN_OPTION_KRU_NO_GATE -u CLAUDE_PROJECT_DIR -u CLAUDE_PLUGIN_ROOT \
      HOME="$sandbox/home" "$@" bash "$hook" "$root" 2>&1)
  if printf '%s' "$out" | grep -qF "/kru-review/$want/code-reviewer-t.md"; then pass=$((pass + 1)); else
    fail=$((fail + 1)); printf 'FAIL (slug): %s — want %s in\n  %s\n' "$name" "$want" "$out"; fi
}
slug_is "https origin names the repo" widgets "$sandbox/clone-a"
slug_is "a subdirectory reads as its repo" widgets "$sandbox/clone-a/src/deep"
slug_is "ssh origin names the repo" gadgets "$sandbox/clone-b"
slug_is "no origin falls back to the directory name" clone-c "$sandbox/clone-c"
slug_is "KRU_PROJECT pins the slug" pinned "$sandbox/clone-a" KRU_PROJECT=pinned
slug_is "a missing cwd falls back to its directory name" gone "$sandbox/nowhere/gone"
slug_is "KRU_PROJECT pins the slug when the cwd is gone" pinned "$sandbox/nowhere/gone" KRU_PROJECT=pinned
slug_is "outside a repo CLAUDE_PROJECT_DIR names it" pinned-dir "$sandbox/plain" CLAUDE_PROJECT_DIR="$sandbox/pinned-dir"
slug_is "leaked GIT_DIR and GIT_WORK_TREE are ignored" widgets "$sandbox/clone-a" \
  GIT_DIR="$sandbox/clone-b/.git" GIT_WORK_TREE="$sandbox/clone-b"

printf '%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
