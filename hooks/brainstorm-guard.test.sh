#!/bin/bash
# table tests for brainstorm-guard.sh: each case is one tool call against a
# session transcript, and whether the guard refuses it.
# run: bash hooks/brainstorm-guard.test.sh
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
hook="$here/brainstorm-guard.sh"

sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
home="$sandbox/home"
tx="$sandbox/tx"
mkdir -p "$home" "$tx"

# transcript fixtures, in the jsonl shape the hook reads (jq -c: no spaces)
user() { jq -nc --arg t "$1" '{type:"user", message:{role:"user", content:$t}}'; }
# one turn, one text part per argument, the way an ide sends its own part first
user_parts() { jq -nc '{type:"user", message:{role:"user", content:[$ARGS.positional[] | {type:"text", text:.}]}}' --args -- "$@"; }
# a message sent while the agent works, stored as a string or as parts
queued() { jq -nc --arg t "$1" '{type:"attachment", attachment:{type:"queued_command", commandMode:"prompt", prompt:$t}}'; }
queued_parts() { jq -nc --arg t "$1" '{type:"attachment", attachment:{type:"queued_command", commandMode:"prompt", prompt:[{type:"text", text:$t}]}}'; }
notification() { jq -nc --arg t "$1" '{type:"attachment", attachment:{type:"queued_command", commandMode:"task-notification", prompt:$t}}'; }
tool_result() { jq -nc --arg t "$1" '{type:"user", message:{role:"user", content:[{type:"tool_result", tool_use_id:"t1", content:$t}]}}'; }
assistant_text() { jq -nc --arg t "$1" '{type:"assistant", message:{content:[{type:"text", text:$t}]}}'; }
assistant_read() { jq -nc --arg p "$1" '{type:"assistant", message:{content:[{type:"tool_use", name:"Read", input:{file_path:$p}}]}}'; }
assistant_skill() { jq -nc --arg s "$1" '{type:"assistant", message:{content:[{type:"tool_use", name:"Skill", input:{skill:$s}}]}}'; }

n=brainstorm
bs="<command-message>kru:$n</command-message>
<command-name>/kru:$n</command-name>
<command-args>dark mode</command-args>"
ide="<ide_opened_file>The user opened src/app.tsx in the IDE.</ide_opened_file>"

{ user "build the form"; assistant_text "on it"; } > "$tx/plain.jsonl"
{ user "$bs"; assistant_text "Q1 …"; } > "$tx/open.jsonl"
{ assistant_read "$root/skills/brainstorm/SKILL.md"; assistant_text "Q1 …"; } > "$tx/open-read.jsonl"
{ assistant_skill "kru:$n"; assistant_text "Q1 …"; } > "$tx/open-skill.jsonl"
{ assistant_skill "$n"; assistant_text "Q1 …"; } > "$tx/open-skill-bare.jsonl"
{ assistant_skill "/kru:$n"; assistant_text "Q1 …"; } > "$tx/open-skill-slash.jsonl"
{ assistant_skill "superpowers:brainstorming"; assistant_text "Q1 …"; } > "$tx/other-skill.jsonl"
{ user "$bs"; assistant_text "Q1 …"; user "please write the brief"; } > "$tx/please-write.jsonl"
{ user "$bs"; assistant_text "Q1 …"; user "please persist the brief"; } > "$tx/please-persist.jsonl"
{ user "$bs"; assistant_text "Q1 …"; user "1 yes, 2 no"; assistant_text "Q3 …"; } > "$tx/answered.jsonl"
{ user "$bs"; assistant_text "Q1 …"; user "go"; } > "$tx/go.jsonl"
{ user "$bs"; assistant_text "Q1 …"; user "brief it"; } > "$tx/brief-it.jsonl"
{ user "$bs"; assistant_text "Q1 …"; user "<command-name>/kru:brief</command-name>"; } > "$tx/brief-cmd.jsonl"
{ user "$bs"; assistant_text "Q1 …"; assistant_read "$root/skills/brief/SKILL.md"; } > "$tx/read-brief.jsonl"
{ user "$bs"; assistant_read "$root/skills/brief/SKILL.md"; tool_result "brief text"; assistant_text "Q1 …"; user "go"; } > "$tx/read-brief-go.jsonl"
{ user "$bs"; assistant_text "Q1 …"; user "write the brief"; } > "$tx/write-brief.jsonl"
{ user "$bs"; assistant_text "Q1 …"; user "persist the brief"; } > "$tx/persist-exact.jsonl"
{ user "$bs"; assistant_text "Q1 …"; user " Park it "; } > "$tx/park-it.jsonl"
{ user "brainstorm signup. write the brief"; assistant_read "$root/skills/brainstorm/SKILL.md"; tool_result "brainstorm text"; assistant_text "Q1"; } > "$tx/start-asks.jsonl"
{ user "$bs"; assistant_text "Q1 …"; user_parts "$ide" "write the brief"; } > "$tx/ide-write-brief.jsonl"
{ user "$bs"; assistant_text "Q1 …"; queued "write the brief"; } > "$tx/queued.jsonl"
{ user "$bs"; assistant_text "Q1 …"; queued_parts "write the brief"; } > "$tx/queued-parts.jsonl"
{ user "$bs"; assistant_text "Q1 …"; notification "go"; } > "$tx/notification-go.jsonl"
{ user "$bs"; user "go"; user "$bs"; assistant_text "Q1 …"; } > "$tx/relock.jsonl"
{ user "$bs"; tool_result "go"; } > "$tx/result-go.jsonl"
{ user "$bs"; assistant_text "go"; } > "$tx/assistant-go.jsonl"
{ user "$bs"; user "gone too far, rethink 2"; } > "$tx/gone.jsonl"
{ user "$bs"; user "I'd go with postgres"; assistant_text "Q1"; } > "$tx/go-postgres.jsonl"
{ user "$bs"; user "do not write the brief yet"; assistant_text "Q1"; } > "$tx/not-write.jsonl"
{ user "$bs"; user "can you persist the brief later?"; assistant_text "Q1"; } > "$tx/persist-later.jsonl"
{ user "$bs"; user "park it for now, next question"; assistant_text "Q1"; } > "$tx/park-for-now.jsonl"
{ user "$bs"; user "brief it tomorrow, not today"; assistant_text "Q1"; } > "$tx/brief-tomorrow.jsonl"
{ user "build the form"; tool_result "$bs"; } > "$tx/quoted-result.jsonl"
{ user "build the form"; assistant_text "$bs"; } > "$tx/quoted-assistant.jsonl"
{ user "the docs mention kru:brainstorm"; assistant_text "/kru:brainstorm is a skill"; } > "$tx/prose.jsonl"
trunc='{"type":"assistant","message":{"content":[{"type":"te'
{ user "$bs"; assistant_text "Q1 …"; printf '%s\n' "$trunc"; user "go"; } > "$tx/truncated-go.jsonl"
{ user "$bs"; printf '%s\n' "$trunc"; assistant_text "Q1 …"; } > "$tx/truncated-open.jsonl"
{ printf '%s\n' "$trunc"; } > "$tx/truncated-only.jsonl"

pass=0 fail=0
REFUSE_MSG='kru: brainstorm writes nothing until the user approves it'
# check <expect> <tool> <command-or-empty> <transcript>
check() {
  local expect=$1 tool=$2 cmd=$3 transcript=$4
  local input out code
  input=$(jq -nc --arg t "$tool" --arg c "$cmd" --arg p "$transcript" \
    '{session_id:"s1", transcript_path:$p, tool_name:$t,
      tool_input:(if $t == "Bash" then {command:$c} else {file_path:"/x/a.ts"} end)}')
  out=$(printf '%s' "$input" | env -u KRU_HOME -u KRU_PROJECT_STORE -u KRU_STORE_URL -u CLAUDE_PLUGIN_ROOT \
    HOME="$home" bash "$hook" "$root" 2>&1)
  code=$?
  local ok=true
  if [ "$expect" = refuse ]; then
    [ "$code" -eq 2 ] || ok=false
    printf '%s' "$out" | grep -qF "$REFUSE_MSG" || ok=false
  else
    [ "$code" -eq 0 ] && [ -z "$out" ] || ok=false
  fi
  if $ok; then pass=$((pass + 1)); else
    fail=$((fail + 1))
    printf 'FAIL (%s, exit %s): %s %s [%s]\n  %s\n' "$expect" "$code" "$tool" "$cmd" "${transcript##*/}" "$out"
  fi
}

check allow Edit "" "$tx/plain.jsonl"
check allow Write "" "$tx/prose.jsonl"
check allow Write "" "$tx/quoted-result.jsonl"
check allow Edit "" "$tx/quoted-assistant.jsonl"
check allow Write "" "$tx/other-skill.jsonl"
check allow Write "" "$tx/missing.jsonl"

check refuse Edit "" "$tx/open.jsonl"
check refuse Edit "" "$tx/open-read.jsonl"
check refuse Edit "" "$tx/open-skill.jsonl"
check refuse Edit "" "$tx/open-skill-bare.jsonl"
check refuse Edit "" "$tx/open-skill-slash.jsonl"
check refuse Write "" "$tx/open.jsonl"
check refuse NotebookEdit "" "$tx/open.jsonl"
check refuse Write "" "$tx/answered.jsonl"
check refuse Bash "echo x > notes.md" "$tx/open.jsonl"
check refuse Bash "rm -rf build" "$tx/open.jsonl"
check refuse Bash "git commit -m wip" "$tx/open.jsonl"

check allow Bash "git log --oneline -5" "$tx/open.jsonl"
check allow Bash "grep -rn foo src | head -5" "$tx/open.jsonl"
# the reads the grill runs on the store and on git
check allow Bash "bash \"$root/scripts/kru-store.sh\" path todos" "$tx/open.jsonl"
check allow Bash "bash $root/scripts/kru-store.sh where" "$tx/open.jsonl"
check allow Bash "git rev-list --count origin/main..main" "$tx/open.jsonl"
check allow Bash "gh pr list --state merged" "$tx/open.jsonl"
check refuse Bash "bash $root/scripts/verify.sh" "$tx/open.jsonl"
check refuse Bash "bash $root/scripts/kru-store.sh path todos; rm -rf build" "$tx/open.jsonl"
check refuse Bash "gh pr merge 3" "$tx/open.jsonl"
check refuse Bash "git rev-list --output=notes.md HEAD" "$tx/open.jsonl"
check refuse Bash "gh pr list <(rm notes.md)" "$tx/open.jsonl"

check allow Write "" "$tx/go.jsonl"
check allow Write "" "$tx/brief-it.jsonl"
check allow Write "" "$tx/write-brief.jsonl"
check allow Write "" "$tx/persist-exact.jsonl"
check allow Write "" "$tx/park-it.jsonl"
# the grill itself reads the brief skill, so that read approves nothing
check refuse Write "" "$tx/read-brief.jsonl"
check allow Write "" "$tx/read-brief-go.jsonl"
# the starting request approves nothing, whatever it asks for
check refuse Write "" "$tx/start-asks.jsonl"
check allow Write "" "$tx/ide-write-brief.jsonl"
check allow Write "" "$tx/queued.jsonl"
check allow Write "" "$tx/queued-parts.jsonl"
check refuse Write "" "$tx/notification-go.jsonl"
check allow Bash "rm -rf build" "$tx/go.jsonl"

check refuse Write "" "$tx/brief-cmd.jsonl"
check allow Write "" "$tx/please-persist.jsonl"
check allow Write "" "$tx/please-write.jsonl"

check refuse Write "" "$tx/relock.jsonl"
check refuse Write "" "$tx/result-go.jsonl"
check refuse Write "" "$tx/assistant-go.jsonl"
check refuse Write "" "$tx/gone.jsonl"
check refuse Write "" "$tx/go-postgres.jsonl"
check refuse Write "" "$tx/not-write.jsonl"
check refuse Write "" "$tx/persist-later.jsonl"
check refuse Write "" "$tx/park-for-now.jsonl"
check refuse Write "" "$tx/brief-tomorrow.jsonl"

check allow Bash "rm -rf build" "$tx/truncated-go.jsonl"
check allow Write "" "$tx/truncated-go.jsonl"
check refuse Write "" "$tx/truncated-open.jsonl"
check allow Bash "git log --oneline -5" "$tx/truncated-open.jsonl"
check allow Write "" "$tx/truncated-only.jsonl"

printf '%s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
