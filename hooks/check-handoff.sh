#!/bin/bash
# pretooluse on the subagent-dispatch tool: the mechanized half of the lead
# contract's handoff scan (lead SKILL.md step 3). refuses a team-seat dispatch
# whose brief asserts a file:line or approximate coordinate, a verbatim run of
# an always-loaded rule, a paraphrase of the user CLAUDE.md machine budget,
# the comment standard or the official-sources rule, a request for the
# return-pass line, or a hedged term — or a planner brief
# naming no brief.md, or a review brief naming no report path — and hands the
# reason back so the lead re-anchors and dispatches again, logging the refusal
# on the way out (see the refusal branch). the learnings channel
# is the one item it supplies rather than refuses over (see the tail). fail open on anything that isn't a clear hit — a gate that misfires
# costs more than one it lets through.
# a new scan lands in shadow: its hits go to the refusal log marked shadow and
# the dispatch goes through, until `skills/roster/learn.md` (PM or lead loads) reads them clean across repos
# and moves the scan into reasons.
command -v jq >/dev/null 2>&1 || exit 0
plugin_root="${1:-$CLAUDE_PLUGIN_ROOT}"
[ -d "$plugin_root/agents" ] || exit 0
# unreadable only on a broken install, and every guard here fails open on those
. "$plugin_root/scripts/kru-store.sh" 2>/dev/null || exit 0
[ -n "$KRU_NO_GATE" ] && exit 0
input=$(cat) || exit 0

seat=$(printf '%s' "$input" | jq -r '.tool_input.subagent_type // empty' 2>/dev/null)
seat="${seat#kru:}"
[ -z "$seat" ] && exit 0
# the auditor's brief is the stop nudge's own template, not a handoff
[ "$seat" = "dispatch-auditor" ] && exit 0
[ -f "$plugin_root/agents/${seat}.md" ] || exit 0

prompt=$(printf '%s' "$input" | jq -r '.tool_input.prompt // empty' 2>/dev/null)
[ -z "$prompt" ] && exit 0
# a re-sent brief can carry this hook's own appended paragraphs (the tail): the
# hook's text, not the lead's, so no scan reads them — the supplied-or-not
# checks below read the brief as sent.
sent=$prompt
prompt=$(printf '%s\n' "$sent" | awk '/^kru hook — / { s = 1; next } s && /^$/ { s = 0; next } !s')

cwd=$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)
# the engagement stamp `skills/roster/learn.md` (PM or lead loads) counts distinct repos with — the store's
# own slug, since a directory name differs by clone and by the subdirectory the
# lead ran from, so one repo reads as several engagements and a team-wide
# preference grades as one client's. a leaked GIT_DIR would point git at another repo.
# KRU_PROJECT, an explicit pin, wins in every case: kru_slug returns it first, and a
# dispatch cwd that is gone falls back to its directory name only when it is unset.
cwd_slug=$(
  if [ -n "$cwd" ]; then cd "$cwd" 2>/dev/null || { printf '%s' "${KRU_PROJECT:-$(basename "$cwd")}"; exit 0; }; fi
  unset GIT_DIR GIT_WORK_TREE
  kru_slug)

reasons=""
# a coordinate is a stale cache: file.ext:NN, its approximate "file.ext ~:NN" /
# ":~NN" / "~L218", or a bare "line 91" / "lines 20-21". one inside quoted tool
# output — a fenced block or a "> " quote line, where a stack trace or a failing
# test's output lands — is evidence the brief observed rather than a location it asserts.
asserted=$(printf '%s\n' "$prompt" | awk '/^[[:space:]]*```/ { fence = !fence; next } !fence && !/^[[:space:]]*>/')
# a "line" followed by a unit is a measurement ("a divider line 12px under the
# heading"), and no file has a line 0. each token is quoted so the reason
# names the exact text the lead greps for.
coords=$(printf '%s' "$asserted" | grep -oE '\.(tsx?|jsx?|mjs|cjs|svelte|vue|astro|md|go|py|rs|css|scss|json|sql|html|ya?ml|toml|sh)\b ?~?:~?[0-9]+|~L[0-9]+|\blines? [0-9]+([-–][0-9]+)?(px|r?em|ch|pt|vh|vw|ms|%)?' |
  grep -vE '(px|r?em|ch|pt|vh|vw|ms|%)$|^lines? 0$' | head -5 | sed 's/.*/"&"/' | tr '\n' ' ')
[ -n "$coords" ] && reasons="coordinates instead of named anchors: ${coords}(re-anchor each to its function/const/section — item 2, scan 1). "
# the approximate coordinates scan 1's pattern misses: a file named then "~N",
# "lines ~N", and the extensions and extensionless files outside its list.
coords2=""
[ -z "$coords" ] && coords2=$(printf '%s' "$asserted" |
  grep -oE '[A-Za-z0-9_-]+\.[A-Za-z]+ ~[0-9]+(\.[0-9]+)?[A-Za-z%]*|\blines? ~[0-9]+(\.[0-9]+)?[A-Za-z%]*|\b(Dockerfile|Makefile|Justfile)~?:[0-9]+|\.(zig|java|kt|swift|rb|c|h|cpp|env[A-Za-z.]*):~?[0-9]+' |
  grep -viE '(px|r?em|ch|pt|vh|vw|ms|%|[kmg]?b|s)$|~[0-9]+\.[0-9]|^(next|node|vue|nuxt|react|solid|three|alpine|chart|express)\.js ' |
  head -3 | sed 's/.*/"&"/' | tr '\n' ' ')
[ -n "$coords2" ] && reasons="${reasons}coordinates-approx: ${coords2}— re-anchor each to its function/const/section (item 2, scan 1). "
# the official-sources rule rides in every stack seat's prompt. require "from"
# or "your" before "memory" so storage/RAM specs ("Redis instead of memory")
# do not false-refuse.
official=$(printf '%s' "$asserted" | tr '\n' ' ' | grep -oiE '\b(not|never|rather than|instead of) ((from )?(your )?training data|(from (your )?|your )memory)\b|\b(via|through|with|use) context7\b' | head -1)
[ -n "$official" ] && reasons="${reasons}official-sources: \"${official}\" — the seat prompt pins its official source; cut that clause (scan 2). "
# the learnings channel is the same literal path on every brief, so the hook
# supplies it rather than refusing over its absence — a refusal costs a whole
# re-dispatch to re-type text this file already holds.
inject_channel=false
printf '%s' "$sent" | grep -q 'inbox.md' || inject_channel=true
# a hedge on a term the builder codes against is a decision delegated by
# accident — scan 3's hedge half. a sentence that names what each answer does
# ("report which, fix that one", "handle both") is the investigation item 3
# asks for, not an open meaning. the imperative half stays a reading check.
hedge=$(printf '%s' "$prompt" | tr '\n' ' ' | tr '.' '\n' |
  grep -viE '\b(report|say|note) which\b|\bhandle (both|each|either)\b|\b(either way|whichever)\b|\bin (both|each|either) cases?\b' |
  grep -oiE '\b(may|might|could) mean\b|\bunclear (whether|if)\b|\bnot sure (whether|if)\b' | head -1)
[ -n "$hedge" ] && reasons="${reasons}hedged term: \"${hedge}\" — settle what it means, name what each answer does, or take the question to the user before dispatch (item 3, scan 3). "
# scan 3's imperative half stays a reading check — "decide" appears in briefs
# that resolve a decision too. its one mechanizable tell is the report-back:
# a brief asking which way the builder went is a brief admitting it delegated
# the call. one bounded span, no \b — the hook runs under whatever grep is on
# PATH, and two spans exceed ugrep's complexity limit.
# a sentence that names its fallback's trigger ("if X can't, do Y instead")
# resolved the call, and the report-back only says which branch fired. so does
# "what you chose/used" after a bound the seat measures against (the key that
# gives both, whatever test is practical) or a named fix it may depart from —
# only "what you decided" and "which way you went" hand a choice down.
opencall=$(printf '%s' "$prompt" | tr '\n' ' ' | tr '.' '\n' | grep -viE '(^| )if .* instead|depart from' | grep -oiE '(say|tell|report|note)[^.]{0,30}(which (way|one) you (went|chose|took|picked|decided|used)|what you decided)' | head -1)
[ -n "$opencall" ] && reasons="${reasons}open design call: \"${opencall}\" — resolve the decision, or make it an investigation naming what each answer resolves to (item 3, scan 3). "

# the two texts briefs re-type as paraphrase, which no shingle sees — lead scan 2
# names these greps.
USER_CANON="$HOME/.claude/CLAUDE.md"
if [ -f "$USER_CANON" ]; then
  # a brief naming some other limit — an R2 object cap, a container's memory
  # request, a machine that isn't this one — states a fact about the slice, so
  # the figure has to be one this file spends before it reads as re-typed, and
  # its sentence can't be about a deployed resource ("resize the Machine to 8 GB").
  DEPLOYED='\b(resize|scale|deploy(ed|s)?|provision(ed)?|instances?|vms?|containers?|pods?|fly|vercel|tier|region)\b'
  nfig() { tr '[:upper:]' '[:lower:]' | tr -d ' ' | sed 's/cores$/core/'; }
  figs=$(grep -oiE '\b[0-9]+ ?(gb|cores?)\b' "$USER_CANON" | nfig | sort -u)
  budget=""
  # the reason quotes the brief's own spelling — the lead greps for the
  # sentence it names.
  if [ -n "$figs" ]; then
    while IFS= read -r raw; do
      [ -z "$raw" ] && continue
      printf '%s\n' "$figs" | grep -Fxq "$(printf '%s' "$raw" | nfig)" || continue
      budget="$raw"; break
    done < <(printf '%s' "$prompt" | tr '\n' ' ' | tr '.' '\n' | grep -viE "$DEPLOYED" | grep -oiE '\b[0-9]+ ?(gb|cores?)\b')
  fi
  # "one X at a time" is ordinary English — pacing tickets, rows, migrations,
  # a single writer. it's the machine budget only where a machine word sits in
  # the same sentence. the quote is the pacing clause, not the machine word —
  # that word is often the test command the slice legitimately names.
  [ -z "$budget" ] && budget=$(printf '%s' "$prompt" |
    grep -oiE '[^.]*\b(one|a single)( [a-z-]+){1,3} at a time\b[^.]*' |
    grep -iE '\b(ram|memory|swap|cores?|cpu|machine|budget|background shells?|long-running|headless|chromium|vitest|playwright|tsc)\b' |
    grep -oiE '\b(one|a single)( [a-z-]+){1,3} at a time\b' | head -1)
  [ -n "$budget" ] && reasons="${reasons}paraphrases the user CLAUDE.md machine budget: \"${budget}\" — that file loads into every seat on its own; cut that clause, keep any command the slice runs (scan 2). "
fi
# Block I rules on comments as a class; a brief naming one comment — "a
# lowercase doc comment on `ticker`", "the `SKIP_STATUSES` comment", "keep what
# its comment says true" — describes its own slice. both halves below match with
# context either side so that difference is visible; the reason quotes the
# narrow span. the rule's words are Block I's *Terse, in the file's own voice*:
# case and grammar follow the comments around the new one. a bare "case" is
# left out — "a comment on the empty case" is slice content, not the rule.
CVOICE='(lower ?case|upper ?case|capitali[sz]ed|sentence[- ]case|case and grammar|grammar and case|(own|file.s) voice|full sentences)'
CRULE="\\bcomments?\\b[^.?!]{0,80}\\b${CVOICE}|\\b${CVOICE}[^.?!]{0,80}\\bcomments?\\b"
# the standard's other half — comments already in the file survive your edit.
# reworded it escapes the shingle check, and it is the clause whose loss prunes
# the comment that carried the reason.
CKEEP='\b(preserve|keep|retain|never drop|do not drop|don.t drop)\b[^.;?!]{0,60}\bcomments?\b|\bcomments?\b[^.;?!]{0,60}\b(preserved|retained|survive|kept)\b'
# strip diff-summary "comment-only" annotations so they don't pair with a
# nearby word like "lowercased" in the same summary line. POSIX ERE (no /i or
# \b) so BSD sed on macOS runs the same expression.
cprompt=$(printf '%s' "$prompt" | sed -E 's/(^|[^[:alnum:]_])[Cc][Oo][Mm][Mm][Ee][Nn][Tt]-[Oo][Nn][Ll][Yy]([^[:alnum:]_]|$)/\1 \2/g')
ckind=""
cctx=$(printf '%s' "$cprompt" | grep -oiE "[^.?!]{0,40}(${CRULE})[^.?!]{0,40}" | head -1)
[ -n "$cctx" ] && ckind="rule"
if [ -z "$cctx" ]; then
  cctx=$(printf '%s' "$cprompt" | grep -oE '[^.?!]+' |
    # "a comment about the email being kept" names what one comment says — the
    # verb belongs to its subject, not to the standard. markdown emphasis may
    # sit between the noun and its preposition. "keep no … comments" forbids a
    # kind of comment, the opposite of the keep half.
    grep -viE '\bcomments?[*_]* (about|explaining|noting|saying|stating|describing|on|why|that|for)\b|\bkeep no\b' |
    grep -oiE "[^.?!]{0,40}(${CKEEP})[^.?!]{0,40}" | head -1)
  [ -n "$cctx" ] && ckind="keep"
fi
comments=""
if [ -n "$cctx" ]; then
  comments=$(printf '%s' "$cctx" | grep -oiE "${CRULE}|${CKEEP}" | head -1)
  # don't let CKEEP bridge across ", and " / ", or " into an unrelated item
  # ("flags that keep two versions alive, and stale comments") unless the list
  # names a class-wide comment phrase ("existing comments", "all comments").
  if [ "$ckind" = "keep" ] && printf '%s' "$comments" | grep -qiE ', (and|or) ' &&
    ! printf '%s' "$comments" | grep -qiE '\b(existing|all|every|any) comments?\b'; then
    comments=""
  fi
  # a backtick, a position or a possessive beside the noun points at one comment
  # in one file, and "a comment" is one the brief asks for. the class-wide
  # quantifiers are what the standard itself spends, so they hold the refusal
  # even where a nearby identifier is backticked —
  # "existing" only on the plural, since "its existing comment" names one.
  # a singular "the comment" or "a one-line comment" is one comment too, and
  # "keep its hand edits: lock_timeout, comments" lists one file's contents.
  if [ -n "$comments" ] &&
    printf '%s' "$cctx" | grep -qiE "\`|\\b(above|below|beside)\\b|\\b(its|this|that|each|whose|a) comments?\\b|\\b(the|a|an)( [A-Za-z0-9_'’-]+){0,2} comment\\b|"'\bits\b[^.?!]{0,60}\bcomments?\b' &&
    ! printf '%s' "$cctx" | grep -qiE '\b(every|all|any) comments?\b|\bexisting comments\b'; then
    comments=""
  fi
fi
# the return-pass line is Block O's, already in every code-writing seat's prompt — a
# brief asking for it is a second source of that block (scan 2). a seat without
# the block (test-writer, the reviewers) has no return pass to restate.
retpass=""
grep -q '^## The return pass' "$plugin_root/agents/$seat.md" &&
  retpass=$(printf '%s' "$prompt" | grep -oiE 'return pass:?[^.]{0,40}' | head -1)
[ -n "$retpass" ] && reasons="${reasons}restates Block O: \"${retpass}\" — the seat prompt carries the return pass; cut that mention and keep the slice's own return items (item 7, scan 2). "
[ -n "$comments" ] && reasons="${reasons}paraphrases the comment standard: \"${comments}\" — Block I rides in the seat prompt; cut that clause, keep the rest of the sentence (scan 2). "

# a review seat writes its report where the brief says and returns a pointer —
# no path and the whole report lands in the lead's context (item 7, gates.md).
# the file is <seat>-<slice-slug>, the slug from the dispatch description, so two
# reviews by one seat in a session don't share a file.
# supplied, not refused, on the learnings channel's precedent: the path is
# derived from the seat and the description, and a refusal spends a whole re-dispatch
# to re-type text this file already holds.
inject_report=""
desc=$(printf '%s' "$input" | jq -r '.tool_input.description // empty' 2>/dev/null)
dslug=$(printf '%s' "$desc" |
  tr '[:upper:]' '[:lower:]' | tr -cs '[:alnum:]' '-' | sed 's/^-*//;s/-*$//' | cut -c1-40 | sed 's/-*$//')
# a look-back (`skills/reflect/SKILL.md`) goes to stack seats, and its report
# is a review's, so a brief naming the phase gets the path too.
review=false
case "$seat" in
  code-reviewer|architecture-reviewer|accessibility-reviewer|visual-reviewer|ux-auditor) review=true ;;
esac
printf '%s' "$prompt" | grep -qiE '\blook-?back\b' && review=true
$review && ! printf '%s' "$sent" | grep -q 'kru-review' &&
  inject_report="\n\nkru hook — report: \${TMPDIR:-/tmp}/kru-review/${cwd_slug:-repo}/${seat}${dslug:+-$dslug}.md. Write the long half of your return there; hand back the capped fix list plus that path (item 7, gates.md)."

# an always-loaded rule restated in the brief is a second source that drifts —
# scan 2 says point at the file instead. the mechanizable half is the verbatim
# one: a run of SHINGLE words from the brief found unchanged in a canonical
# text. paraphrase is the shadow scan below; a shorter run would misfire on
# ordinary phrasing, so the length is the fail-open margin. rule files are
# terse, so the run shortens with them: six words from the repo's own
# CLAUDE.md or rules, five from the user's, where the machine budget is the
# text briefs re-type most.
SHINGLE=8
SHINGLE_REPO=6
SHINGLE_USER=5
canon=""
repo_canon=""
for f in "$cwd/CLAUDE.md" "$cwd/.claude/CLAUDE.md" "$cwd/AGENTS.md" "$cwd"/.agents/rules/*.md "$cwd"/.claude/rules/*.md; do
  [ -f "$f" ] && canon="$canon $f" && repo_canon="$repo_canon $f"
done
for f in "$USER_CANON" "$plugin_root/skills/roster/shared-blocks.md"; do
  [ -f "$f" ] && canon="$canon $f"
done
# the plan store's contract is the file a planner brief re-types (lead step 2.6)
[ "$seat" = "planner" ] && [ -f "$plugin_root/TRACKER.md" ] && canon="$canon $plugin_root/TRACKER.md"
# a path and a backticked identifier are the pointer scan 2 asks for in place
# of the text, and stripping punctuation turns one of them into a six-word run
# any repo's own path map already spends — the gate refusing its own remedy.
# barrier each with a word no canon holds, so a pointer neither matches on its
# own nor joins the prose on either side of it. a quoted string is the same
# kind of pointer — wording the slice edits or replaces, cited.
BARRIER=' zzpointerzz '
point() { sed -E -e "s/\`[^\`]*\`/${BARRIER}/g" \
  -e "s/\"[^\"]{1,200}\"/${BARRIER}/g" -e "s/“[^”]{1,200}”/${BARRIER}/g" \
  -e "s/\(([Yy][Oo][Uu][Rr]|[Ss][Hh][Ee][Ee][Tt]) [Ll][Ii][Nn][Ee]:[^)]*\)/${BARRIER}/g" \
  -e "s#[A-Za-z0-9_@~.-]*/[A-Za-z0-9_@~./-]*\{[^}[:space:]]+\}[A-Za-z0-9_@~./-]*#${BARRIER}#g" \
  -e "s#(@[A-Za-z0-9._-]+[+/])?[A-Za-z0-9._-]+@[0-9][A-Za-z0-9._-]*#${BARRIER}#g" \
  -e "s#[A-Za-z0-9_@~.-]*/[A-Za-z0-9_@~./-]*#${BARRIER}#g" \
  -e "s/[A-Za-z0-9_-]+\.(tsx?|jsx?|mjs|cjs|svelte|vue|astro|md|go|py|rs|css|scss|json|sql|html|ya?ml|toml|sh)/${BARRIER}/g"; }
norm() { tr '[:upper:]' '[:lower:]' | tr -c '[:alnum:]\n' ' ' | tr -s ' \n' ' '; }
shingle() { # files → "file<TAB>run" of the first verbatim hit
  printf '%s' "$prompt" | point | norm | awk -v n="$SHINGLE" -v nr="$SHINGLE_REPO" -v ns="$SHINGLE_USER" -v short="$USER_CANON" -v repo=" $repo_canon " -v files="$1" '
    BEGIN {
      split(files, fs, " ")
      for (i in fs) { f = fs[i]; if (f == "") continue
        text = ""
        while ((getline line < f) > 0) text = text " " tolower(line)
        close(f)
        gsub(/[^[:alnum:]]+/, " ", text)
        corpus[f] = text }
    }
    { for (f in corpus) { m = (f == short) ? ns : (index(repo, " " f " ") ? nr : n)
        for (i = 1; i + m - 1 <= NF; i++) {
          s = $i; for (j = 1; j < m; j++) s = s " " $(i + j)
          if (index(corpus[f], " " s " ")) { print f "\t" s; exit } } } }'
}
if [ -n "$canon" ]; then
  hit=$(shingle "$canon")
  if [ -n "$hit" ]; then
    # the run is normalized; the reason quotes the brief's own spelling of it,
    # which is what the lead greps for and what the log's span finds.
    run=${hit#*	}
    own=$(printf '%s' "$prompt" | tr '\n' ' ' | grep -oiE "$(printf '%s' "$run" | sed 's/ /[^[:alnum:]]+/g')" | head -1)
    reasons="${reasons}restates a file verbatim: \"${own:-$run}\" is in ${hit%%	*} — point at the file instead (scan 2). "
  fi
fi

# planner reads a written brief.md (lead step 2.6)
if [ "$seat" = "planner" ] && ! printf '%s' "$prompt" | grep -q 'brief\.md'; then
  # single-quoted: in double quotes the backticks run as command substitution and the path drops out of the reason
  reasons="${reasons}"'planner brief names no brief.md: run `skills/brief/SKILL.md` first and point the seat at the written file (step 2.6). '
fi

# shadow scans — logged, never refused.
shadow=""
# grouping: a sheet line names the directories its seat owns in backticks, so a
# file under another seat's directory rides in the wrong brief. only a seat the
# sheet gives directories to is checked, and only a seat that edits — a
# read-only seat's brief (a reviewer, an auditor) names every lane it reads.
# a sheet line names skills as kru:<skill> too, and a skill owns no directory,
# so an owner counts only when it is a seat.
lanes=""
for f in "$cwd/.agents/rules/kru.md" "$cwd/.claude/CLAUDE.md" "$cwd/CLAUDE.md"; do
  [ -f "$f" ] && lanes="$lanes$(grep -E 'kru:[a-z-]+' "$f" | awk '{
    if (!match($0, /kru:[a-z-]+/)) next
    owner = substr($0, RSTART + 4, RLENGTH - 4); rest = $0
    while (match(rest, /`[^` ]+\/[^` ]*`/)) {
      d = substr(rest, RSTART + 1, RLENGTH - 2); sub(/\/+$/, "", d)
      if (d !~ /^@/) print d, owner; rest = substr(rest, RSTART + RLENGTH)
    }
  }' | while read -r d o; do [ -f "$plugin_root/agents/$o.md" ] && printf '%s %s\n' "$d" "$o"; done)
"
done
readonly_seat=false
grep -m1 '^tools:' "$plugin_root/agents/$seat.md" | grep -qvE '\b(Edit|Write)\b' && readonly_seat=true
# a look-back to a seat that can edit says it reads only, and reads every lane it names
printf '%s' "$prompt" | grep -qiE "\bread[- ]only\b|\bedit nothing\b|\bdo(n'?t| not) edit any\b|\bfindings only\b|\bworking tree (unchanged|as is)\b" && readonly_seat=true
if [ -n "$lanes" ] && ! $readonly_seat && printf '%s' "$lanes" | awk -v s="$seat" '$2 == s { f = 1 } END { exit !f }'; then
  # a scoped package (`@libsql/client`) is a dependency, not a directory; a
  # sentence handing a path to its owner ("the auth seat owns that file") names
  # it for reading. Exempt `mounted by` / `leave it` (reference only), and a
  # fence around a parallel builder's files ("another builder edits x — don't
  # touch those"), which names them so this seat stays out, and a path named for
  # reading — context, a mount point, an import. A bare sheet directory is a
  # read or fence pointer; the edit target names a file, so only a path below
  # the sheet's entry logs.
  misroute=$(printf '%s\n' "$prompt" | sed 's/\. /\
/g' | grep -viE "\banother (seat|lane|builder)|\bone seat is (still )?editing\b|\bseat owns\b|\bowns (that|this|the) file\b|\bout(side)?[- ]of[- ](the |your |its )?lane\b|\bother seats?.?s? (own|lanes?)\b|\bbelongs? to\b|\bare the [a-z-]+ seat.s\b|\bnot yours\b|\bstay out of\b|\btouch nothing\b|\buntouched\b|\bdo(n.?t| not) (touch|edit|revert)\b|\bleave [^ ]+ alone\b|\btouch only\b|\bmounted( later)? by\b|\bmount\b|\bleave it\b|\bimports?\b|\bread(s|ing)?\b|\bgrep\b|\bfor (context|reference)\b|\bcontext (only|you)\b|\bonly to (check|verify|answer|judge)\b|\bin parallel\b|\bat the same time\b|\bconcurrently\b" |
    grep -oE '(^|[^@A-Za-z0-9_.-])[A-Za-z0-9_.-]+(/[][A-Za-z0-9_.@()+$-]+)+' | sed -E 's#^[^A-Za-z0-9_.-]##; s#[).,;:]+$##' | sort -u | head -40 |
    awk -v s="$seat" 'NR == FNR { if (NF == 2) { dir[++n] = $1; own[n] = $2 }; next }
      { if (s == "toolchain-engineer" && $0 ~ /(^|\/)(tsconfig[^\/]*\.json|package\.json|biome\.jsonc?|vite\.config\.[^\/]+)$/) next
        best = ""; bl = 0; bare = 0
        for (i = 1; i <= n; i++) if (($0 == dir[i] || index($0, dir[i] "/") == 1) && length(dir[i]) > bl) {
          best = own[i]; bl = length(dir[i]); bare = ($0 == dir[i])
        }
        if (best != "" && best != s && !bare) { print $0 "\t" best; exit } }' <(printf '%s' "$lanes") -)
  if [ -n "$misroute" ]; then
    path=${misroute%%	*}
    owner=${misroute#*	}
    shadow="${shadow}grouping: \"${path}\" is ${owner}'s per the sheet — split it into that seat's brief (step 3). "
  fi
fi

# scan 2's paraphrase half, which the verbatim run can't see: a brief sentence
# whose content words sit, most of them, in one line of an always-loaded file.
STOP=' the and for with are not you your its this that from into than then when what which who any every each was were has have had but all can will must use only one also via per out them they their there here such '
para=$(printf '%s\n' "$prompt" |
  sed -E 's/\(([Yy][Oo][Uu][Rr]|[Ss][Hh][Ee][Ee][Tt]) [Ll][Ii][Nn][Ee]:[^)]*\)/ /g' |
  sed 's/\([.;!?]\) /\1\
/g' | awk -v files="$repo_canon $USER_CANON" -v stop="$STOP" '
  function words(s, out,   n, w, i, k, seen) {
    s = tolower(s); gsub(/`[^`]*`|[^ ]*\/[^ ]*/, " ", s); gsub(/[^a-z0-9]+/, " ", s)
    n = split(s, w, " "); k = 0; split("", seen)
    for (i = 1; i <= n; i++) if (length(w[i]) > 2 && w[i] !~ /^[0-9]+$/ && !index(stop, " " w[i] " ") && !seen[w[i]]++) out[++k] = w[i]
    return k }
  BEGIN { split(files, fs, " ")
    for (i in fs) { f = fs[i]; if (f == "") continue
      while ((getline line < f) > 0) { k = words(line, w); if (k < 6) continue
        c = " "; for (j = 1; j <= k; j++) c = c w[j] " "; canon[++n] = c; src[n] = f }
      close(f) } }
  { k = words($0, w); if (k < 6) next
    for (i = 1; i <= n; i++) { hit = 0
      for (j = 1; j <= k; j++) if (index(canon[i], " " w[j] " ")) hit++
      if (hit >= 6 && hit / k >= 0.75) { s = $0; sub(/^[[:space:]]+/, "", s); print substr(s, 1, 110) "\t" src[i]; exit } } }')
[ -n "$para" ] && shadow="${shadow}paraphrase: \"${para%%	*}\" re-types a line of ${para#*	} — point at the file instead (scan 2). "

# a version pin is a sheet fact the seat reads from its own line (lead Step 3,
# *Ambient blocks*); a package and version pair the brief shares with the
# repo's always-loaded files is that fact re-typed. too short for any shingle.
if [ -n "$repo_canon" ]; then
  PIN='[A-Za-z@][A-Za-z0-9@/._-]* v?[0-9]+\.[0-9]+(\.[0-9]+)?'
  # kru sheet stamps and standards (WCAG, RFC, HTTP, …) are not repo package pins
  pinset=$(cat $repo_canon 2>/dev/null | grep -oE "$PIN" | tr '[:upper:]' '[:lower:]' | sed -E 's/ v/ /' |
    grep -viE '^(kru|wcag|rfc|http|tls|iso|ecma|oauth|oidc|html|css) ' | sort -u)
  pin=""
  [ -n "$pinset" ] && while IFS= read -r raw; do
    [ -z "$raw" ] && continue
    printf '%s\n' "$pinset" | grep -Fxq "$(printf '%s' "$raw" | tr '[:upper:]' '[:lower:]' | sed -E 's/ v/ /')" && { pin=$raw; break; }
  done < <(printf '%s\n' "$asserted" | grep -oE "$PIN")
  [ -n "$pin" ] && shadow="${shadow}version-pin: \"${pin}\" is the sheet's — name the line it rides on instead (scan 2). "
fi

# scan 3's report-back in other words: the choice handed down without asking
# which way it went.
opencall2=""
[ -z "$opencall" ] && opencall2=$(printf '%s' "$prompt" | tr '\n' ' ' | tr '.' '\n' |
  grep -viE '(^| )if .* instead|depart from|\b(record|state|explain|note|justify|document) your call\b' |
  grep -oiE '\byour call\b|\bup to you\b|\bpick (one|either|whichever)\b|\bchoose (one|either|whichever)\b|\bsay which you (picked|chose|took)\b' | head -1)
[ -n "$opencall2" ] && shadow="${shadow}open-call: \"${opencall2}\" — resolve the decision, or name what each answer resolves to (item 3, scan 3). "

# a fix the brief names with no licence to depart reads as settled — the seat
# that finds the code disagrees has nowhere to say so. read-only look-backs and
# conditional questions ("whether/where/if the fix is ...") are not settled fixes.
fix=""
if ! $readonly_seat; then
  fix=$(printf '%s' "$prompt" | tr '\n' ' ' | tr '.?!' '\n' |
    grep -viE '\b(whether|where|if|when)\b[^.?!]{0,30}\bthe fix (is|:)' |
    grep -oiE '\bthe fix (is|:)[^.?!]{0,50}|\bfix it by [^.?!]{0,50}' | head -1)
fi
[ -n "$fix" ] && ! printf '%s' "$prompt" | grep -qiE 'depart|disagree|if the code (shows|says)|otherwise' &&
  shadow="${shadow}settled-fix: \"${fix}\" — say the seat departs from it if the code disagrees (item 3). "

# a stack no seat owns goes to `skills/roster/request.md`, not the nearest seat.
# read-only look-backs legitimately let an unowned doc ride with a dispatched reader.
noseat=""
if ! $readonly_seat; then
  noseat=$(printf '%s' "$prompt" | tr '\n' ' ' | grep -oiE '\bno (kru )?seat (owns|covers|for)\b[^.]{0,40}|\bclosest (fit|seat)\b|\bnearest seat\b' | head -1)
fi
[ -n "$noseat" ] && shadow="${shadow}no-seat: \"${noseat}\" — an unowned stack is a seat request (skills/roster/request.md). "

# a UI build names its approved mockups and build spec (item 6); a read-only
# look-back or a bug/copy/behavior/test fix slice has no new mockup.
case "$seat" in
  react-ui-builder|svelte-ui-builder|hono-ui-builder|web-components-builder)
    ! $readonly_seat &&
      ! printf '%s' "$desc" | grep -qiE '^[[:space:]]*fix\b|\b(fixes|bug|copy|wording|regression|tests?)\b' &&
      ! printf '%s' "$prompt" | grep -qiE 'look-?back|mockup|build spec|design spec|design plan|doop|/c/[A-Za-z0-9]|frame|\b(bug|copy|wording|behavior|behaviour|test) fix\b|\bfix(ing)? (the )?(bug|crash|regression|copy|wording|defect|label|message|focus|keyboard|test|spec)\b|\bregression test\b|\bfailing test\b' &&
      shadow="${shadow}no-design-pointer: the UI brief names no approved mockup or build spec (item 6). " ;;
esac

# the cross-session log `skills/roster/learn.md` (PM or lead loads) sweeps for misfires, reading each quoted
# span against the sentence around it — so the log stores those windows, and
# the prompt head, most of its bytes, stays in the session ledger where
# dispatch-auditor grades the brief's own text.
log_refusal() { # record, reasons text
  local spans rrecord rlog
  spans=$(printf '%s' "$2" | grep -oE '"[^"]{4,120}"' | sed 's/^"//;s/"$//' |
    while IFS= read -r q; do
      [ -z "$q" ] && continue
      printf '%s' "$prompt" | awk -v q="$q" '{ i = index($0, q); if (i) { s = i - 160; if (s < 1) s = 1
        print substr($0, s, length(q) + 280) } }'
    done | awk '!seen[$0]++' | head -5)
  rrecord=$(printf '%s' "$1" |
    jq -c --arg spans "$spans" 'del(.prompt, .truncated) + { spans: ($spans | split("\n") | map(select(length > 0))) }' 2>/dev/null)
  # the sweep drains what it reads; the cap bounds a log nobody sweeps
  rlog="$(kru_path refusals)"
  mkdir -p "$(dirname "$rlog")" 2>/dev/null
  printf '%s\n' "${rrecord:-$1}" >> "$rlog" 2>/dev/null
  if [ "$(wc -l < "$rlog" 2>/dev/null | tr -d ' ')" -gt 500 ] 2>/dev/null; then
    tail -n 500 "$rlog" > "$rlog.tmp" 2>/dev/null && mv "$rlog.tmp" "$rlog" 2>/dev/null
  fi
}

sid=$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null)
# refused: true | false, reasons text
make_record() {
  printf '%s' "$input" | jq -c --arg seat "$seat" --arg reasons "$2" --arg sid "$sid" --arg slug "$cwd_slug" --argjson refused "$1" '{
    ts: (now | todate),
    session: $sid,
    cwd: $slug,
    seat: $seat,
    desc: (.tool_input.description // ""),
    prompt: ((.tool_input.prompt // "")[0:32000]),
    truncated: (((.tool_input.prompt // "") | length) > 32000),
    refused: $refused,
    reasons: $reasons
  } + (if $refused then {} else { shadow: true } end)' 2>/dev/null
}

if [ -n "$reasons" ]; then
  # a refused dispatch never reaches the posttooluse ledger writer, so this
  # branch writes the catch twice: to the session ledger, where dispatch-auditor
  # sees a scan the lead keeps walking past, and to a cross-session log
  # `skills/roster/learn.md` (PM or lead loads) sweeps for misfires. log-dispatch.sh's record plus session and
  # reasons; a logging miss still refuses.
  record=$(make_record true "$reasons")
  adir=$(kru_path audit)
  if [ -n "$record" ] && mkdir -p "$adir" 2>/dev/null; then
    [ -n "$sid" ] && printf '%s\n' "$record" >> "$adir/$sid.jsonl" 2>/dev/null
    log_refusal "$record" "$reasons"
  fi
  printf 'kru handoff gate refused the dispatch to %s — %sFix the brief and dispatch again.\n' "$seat" "$reasons" >&2
  exit 2
fi

if [ -n "$shadow" ]; then
  record=$(make_record false "$shadow")
  [ -n "$record" ] && log_refusal "$record" "$shadow"
fi

# nothing to refuse. updatedInput replaces the whole tool_input, so it is built
# from the original rather than assembled — and any jq failure falls through to
# a plain allow, the same fail-open the rest of this gate keeps. the injected
# text names itself so the auditor reading the stored prompt can tell the hook's
# paragraph from the lead's own.
add=""
[ "$inject_channel" = true ] && add="\n\nkru hook — learnings channel: a durable, cross-project preference you hit mid-task (the user rejected X twice and chose Y), or what moving a library to a new major broke or needed (naming its kru skill), goes as one line to $(kru_path inbox), format at ${plugin_root}/PREFERENCES.md. Journaling, not derailing."
add="${add}${inject_report}"
[ -z "$add" ] && exit 0
printf '%s' "$input" | jq -c --arg add "$add" '{
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    updatedInput: (.tool_input | .prompt += ($add | gsub("\\\\n"; "\n")))
  }
}' 2>/dev/null
exit 0
