#!/bin/bash
# pretooluse on Write|Edit|NotebookEdit|Bash: the mechanized half of
# brainstorm's "write nothing". From the latest brainstorm load until unlock,
# every write is refused; read-only bash passes. Stateless: the transcript is the state.
#
# Unlock: after the load, the user sends a text part that is exactly go |
# brief it | write the brief | persist the brief | park it (trimmed,
# case-insensitive, "please" allowed before write and persist), the phrases the
# skill's Persist section names. An ide adds its own part beside the words the
# user typed, and a message sent while the agent works is stored as a queued
# prompt. Nothing else unlocks: no wording in the starting request, and no read
# of the brief skill, which is part of the grill.
#
# fail open on anything that isn't a clear lock.
command -v jq >/dev/null 2>&1 || exit 0
plugin_root="${1:-$CLAUDE_PLUGIN_ROOT}"
input=$(cat) || exit 0

transcript=$(printf '%s' "$input" | jq -r '.transcript_path // empty' 2>/dev/null)
[ -r "$transcript" ] || exit 0

# parse line by line: one truncated or corrupt jsonl line is skipped, not fatal.
unlocked=$(jq -Rrn \
  --arg brainstorm 'skills/brainstorm/SKILL.md' \
  --arg re_cmd '<command-name>/?kru:brainstorm</command-name>' '
  def typed:
    (if .type == "user" then .message.content
     elif .attachment.type? == "queued_command" and .attachment.commandMode == "prompt" then .attachment.prompt
     else empty end)
    | if type == "string" then . else .[]? | select(.type == "text") | .text // "" end;
  def locked:
    any(typed; test($re_cmd)) or
    (.type == "assistant" and (.message.content | type) == "array" and
      any(.message.content[]?; .type == "tool_use" and (
        (.name == "Skill" and ((.input.skill? // "") | test("^/?(kru:)?brainstorm$")))
        or (.name == "Read" and ((.input.path? // .input.file_path? // "") | test($brainstorm)))
      )));
  def exact_unlock($t):
    ($t | gsub("^\\s+|\\s+$";"") | ascii_downcase) as $n |
    $n == "go" or $n == "brief it" or $n == "persist the brief" or $n == "write the brief" or $n == "park it"
    or $n == "please persist the brief" or $n == "please write the brief";
  [inputs | fromjson? | objects] | to_entries as $all |
  ($all | map(select(.value | locked)) | last) as $lock |
  if $lock == null then "skip"
  elif any($all[] | select(.key > $lock.key) | .value | typed; exact_unlock(.)) then "yes"
  else "no" end
' "$transcript" 2>/dev/null)

# only an exact "no" locks; yes, skip, empty or any jq failure fails open.
[ "$unlocked" = "no" ] || exit 0

tool=$(printf '%s' "$input" | jq -r '.tool_name // empty' 2>/dev/null)
if [ "$tool" = "Bash" ]; then
  cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)
  . "$plugin_root/hooks/readonly-bash.sh" 2>/dev/null || exit 0
  kru_readonly_bash "$cmd" && exit 0
fi

printf 'kru: brainstorm writes nothing until the user approves it in a message that is exactly: go / brief it / write the brief / persist the brief / park it. Ask for one of those. Reads stay open: the Read tool, or Bash with ls, cat, grep, find, git log/diff/show/status or gh pr list, with no redirect, $( ) or cd, and no > | ; & inside quotes.\n' >&2
exit 2
