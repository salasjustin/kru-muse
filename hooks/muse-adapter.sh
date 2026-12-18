#!/bin/bash
# the Muse build runs every hook through this, never a script directly. it reshapes Muse's payload
# into the one the hook scripts read, runs the script as it is, and reshapes what comes back, so a
# rule lives in one script and the two builds cannot drift apart.
#   muse-adapter.sh <Event> <hook> [script args...] <plugin-root>      payload on stdin, like any hook
#
# what changes on the way in:
#   Muse tool names   -> the Claude Code names the scripts test: bash -> Bash, read_file -> Read,
#                        edit_file / apply_patch -> Edit, write_file -> Write, search -> Grep,
#                        read_skill -> Skill, each `path` -> `file_path`
#   subagent_spawn    {subagent_type, objective, task_name} -> the Agent call's {subagent_type,
#                        prompt, description}, with the plugin's `kru/` prefix taken off the seat name
#   SubagentStop      Muse names the child only by subagent_id, so the adapter keeps a per-session
#                        map from each subagent_spawn's PostToolUse (its tool_response carries the
#                        subagent_id) and sets agent_type to that seat, without `kru/`; for a look-back
#                        brief, agent_transcript_path to a shadow holding that brief
#   read_skill        -> a Skill call for kru:<name>; for record-read, a Read of that skill's SKILL.md,
#                        the record the transcript gates look for
#   one shell read (cat, head, tail, nl, bat, sed -n) of a lead, designer, brainstorm or brief
#                        SKILL.md -> a Read of it, for require-lead and record-read only; every other
#                        hook sees the call as it came
#   transcript_path   -> a shadow transcript of the shape the two transcript gates scan. Muse sends
#                        no transcript path, so `record-prompt` (a UserPromptSubmit hook) writes
#                        each prompt into the shadow, a `/skill plugin:kru:<name>` as the command
#                        line a /kru:<name> would have left, and `record-read` (a PostToolUse hook)
#                        adds each skill-file read once the call has run
# what changes on the way out:
#   an updatedInput from check-handoff gets permissionDecision "allow" beside it, and its prompt
#   goes back into subagent_spawn's `objective`
#   hook messages on stdout JSON (`additionalContext`, `systemMessage`, `reason`) and stderr are
#   rewritten from Claude Code tool and skill terms to Muse ones
# everything else, exit status and every other JSON field, passes through untouched.
# fail open: no jq, an unknown hook or an unwritable store means the hook did nothing.
event=${1:-}; hook=${2:-}
[ -n "$event" ] && [ -n "$hook" ] || exit 0
shift 2
command -v jq >/dev/null 2>&1 || exit 0
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
. "$here/../scripts/kru-store.sh" 2>/dev/null || exit 0
input=$(cat) || exit 0
# the last argument is the plugin root the scripts read; a read of a skill file is judged under it
root=""
[ $# -gt 0 ] && root=${!#}
[ -n "$root" ] || root=$(cd "$here/.." && pwd)

sid=$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null)
sid=${sid//[^A-Za-z0-9_-]/_}
shadow_dir="$(kru_path tmp)/muse-transcripts"
shadow=""
[ -n "$sid" ] && shadow="$shadow_dir/$sid.jsonl"
seats=""
[ -n "$sid" ] && seats="$shadow_dir/$sid.seats.jsonl"

# a spawned seat's subagent_id is known only once the call has run; record it for the SubagentStop.
# log-return tells a look-back from its brief, the first user message of the seat's transcript, and
# Muse sends no transcript path: a look-back brief is kept as a one-line shadow of that transcript
if [ "$event" = PostToolUse ] && [ -n "$seats" ]; then
  entry=$(printf '%s' "$input" | jq -c 'select(.tool_name == "subagent_spawn")
    | (.tool_response | if type == "string" then (fromjson? // {}) else . end) as $r
    | (.tool_input.subagent_type? // "") as $t
    | select(($r | type) == "object" and ($r.subagent_id | type) == "string" and ($t | type) == "string" and $t != "")
    | {subagent_id: $r.subagent_id, seat: $t}' 2>/dev/null)
  if [ -n "$entry" ] && mkdir -p "$shadow_dir" 2>/dev/null; then
    brief=$(printf '%s' "$input" | jq -c '.tool_input.objective? // ""
      | select(type == "string" and contains("Look-back:")) | {type: "user", message: {content: .}}' 2>/dev/null)
    if [ -n "$brief" ]; then
      id=$(jq -r '.subagent_id' <<<"$entry" 2>/dev/null)
      id=${id//[^A-Za-z0-9_-]/_}
      bpath="$shadow_dir/$sid.$id.brief.jsonl"
      printf '%s\n' "$brief" > "$bpath" 2>/dev/null && entry=$(jq -c --arg t "$bpath" '. + {transcript: $t}' <<<"$entry")
    fi
    printf '%s\n' "$entry" >> "$seats" 2>/dev/null
  fi
fi
if [ "$event" = SubagentStop ] && [ -n "$seats" ] && [ -f "$seats" ]; then
  mapped=$(jq -c --slurpfile map "$seats" '
    if (.agent_type? // "") == "" and (.subagent_id? | type) == "string" then
      .subagent_id as $id
      | ([$map[] | select(.subagent_id? == $id)] | last) as $e
      | if ($e.seat? | type) == "string" then
          .agent_type = $e.seat
          | if (.agent_transcript_path? // "") == "" and ($e.transcript? | type) == "string"
            then .agent_transcript_path = $e.transcript else . end
        else . end
    else . end' <<<"$input" 2>/dev/null) && [ -n "$mapped" ] && input=$mapped
fi

if [ "$hook" = record-prompt ]; then
  [ -n "$shadow" ] || exit 0
  mkdir -p "$shadow_dir" 2>/dev/null || exit 0
  # a session that never ends leaves its shadow behind; keep the dir bounded
  find "$shadow_dir" -type f -mtime +7 -delete 2>/dev/null
  # a /skill command for a skill this plugin ships is that skill's run, tagged as its slash command would be
  skills=$(cd "$here/../skills" 2>/dev/null && for d in */; do [ -f "$d/SKILL.md" ] && printf '%s\n' "${d%/}"; done)
  printf '%s' "$input" | jq -c --arg skills "$skills" '
    (.prompt // "") as $p
    | ($skills | split("\n")) as $known
    | ([$p | scan("(?<![A-Za-z0-9_/-])/skills?(?: use)?[ \\t]+plugin:kru:([a-z][a-z0-9-]*)(?![A-Za-z0-9_-])") | .[0]
          | select(. as $n | $known | index([$n]))]
        | unique | map("<command-name>/kru:" + . + "</command-name>") | join("")) as $cmd
    | {type: "user", message: {content: ($cmd + $p)}}' >> "$shadow" 2>/dev/null
  exit 0
fi

# a shell read counts as a Read only as one command with one path, bare or in balanced quotes: no
# separator, redirect, expansion or escape anywhere, since a false match lets a command past the gates.
# require-lead still decides whether the path is the plugin's own contract. only require-lead and
# record-read see the rename: brainstorm-guard exempts a read-only Bash call but gates a Read
norm=$(printf '%s' "$input" | jq -c --arg shadow "$shadow" --arg hook "$hook" --arg event "$event" --arg root "${root%/}" '
  (.tool_input.command? // "" | if type == "string" then . else "" end) as $cmd
  | "skills/(lead|designer|brainstorm|brief)/SKILL\\.md" as $file
  | "[^\\s\\x27\"`$\\\\|;&<>()]*" as $bare
  | "[^\\n\\x27\"`$\\\\|;&<>()]*" as $quoted
  | ("^\\s*(cat|head|tail|nl|bat|sed -n ([0-9,]+p|\\x27[0-9,]+p\\x27|\"[0-9,]+p\"))[ \\t]+"
      + "(\\x27(?<sq>" + $quoted + $file + ")\\x27|\"(?<dq>" + $quoted + $file + ")\"|(?<bare>" + $bare + $file + "))\\s*$") as $read_re
  | ([$cmd | capture($read_re)][0]) as $read
  | (.tool_input.name? // .tool_input.skill? // "" | if type == "string" then . else "" end) as $skill
  | ([$skill | capture("^(plugin:)?kru:(?<n>[a-z][a-z0-9-]*)$")][0]) as $kru_skill
  | ($hook == "require-lead" or $hook == "record-read") as $reads
  | (.tool_input | if type == "object" then . else {} end) as $in
  | if (.agent_type? | type) == "string" then .agent_type |= sub("^kru/"; "") else . end
  | if .tool_name == "subagent_spawn" then
      .tool_name = "Agent"
      | .tool_input = {
          subagent_type: (($in.subagent_type // "") | if type == "string" then sub("^kru/"; "") else "" end),
          prompt: ($in.objective // $in.prompt // ""),
          description: ($in.task_name // $in.role // "")
        }
    elif .tool_name == "read_skill" and $kru_skill != null and $hook == "record-read" then
      .tool_name = "Read" | .tool_input = {file_path: ($root + "/skills/" + $kru_skill.n + "/SKILL.md")}
    elif .tool_name == "read_skill" then
      .tool_name = "Skill" | .tool_input = {skill: (if $kru_skill != null then "kru:" + $kru_skill.n else $skill end)}
    elif .tool_name == "read_file" then .tool_name = "Read" | .tool_input = ($in + {file_path: ($in.path // $in.file_path)})
    elif .tool_name == "write_file" then .tool_name = "Write" | .tool_input = ($in + {file_path: ($in.path // $in.file_path)})
    elif .tool_name == "edit_file" or .tool_name == "apply_patch" then
      .tool_name = "Edit" | .tool_input = ($in + {file_path: ($in.path // $in.file_path)})
    elif .tool_name == "search" then .tool_name = "Grep"
    elif .tool_name == "bash" or .tool_name == "Bash" then
      if $read != null and $reads then
        .tool_name = "Read" | .tool_input = {file_path: ($read.sq // $read.dq // $read.bare)}
      else .tool_name = "Bash" end
    else . end
  | if $shadow != "" and $event == "PreToolUse" then .transcript_path = $shadow else . end' 2>/dev/null) || exit 0
[ -n "$norm" ] || exit 0

# PostToolUse fires only for a call that ran, so a read some PreToolUse hook refused is never recorded
if [ "$hook" = record-read ]; then
  [ -n "$shadow" ] || exit 0
  mkdir -p "$shadow_dir" 2>/dev/null || exit 0
  printf '%s' "$norm" | jq -c 'select(.tool_name == "Read" and .tool_input.file_path != null)
    | {type: "assistant", message: {content: [{type: "tool_use", name: "Read", input: {file_path: .tool_input.file_path}}]}}' >> "$shadow" 2>/dev/null
  exit 0
fi

script="$here/$hook.sh"
[ -f "$script" ] || exit 0

if [ -n "$shadow" ] && [ "$event" = PreToolUse ]; then
  case "$hook" in require-lead|brainstorm-guard)
    mkdir -p "$shadow_dir" 2>/dev/null && { [ -e "$shadow" ] || : > "$shadow"; } 2>/dev/null ;;
  esac
fi

err=$(mktemp 2>/dev/null) || exit 0
trap 'rm -f "$err"' EXIT
out=$(printf '%s' "$norm" | bash "$script" "$@" 2>"$err")
rc=$?

if [ "$hook" = check-handoff ] && [ -n "$out" ]; then
  orig=$(printf '%s' "$input" | jq -c '.tool_input // {}' 2>/dev/null)
  fixed=$(printf '%s' "$out" | jq -c --argjson orig "${orig:-null}" '
    if .hookSpecificOutput.updatedInput != null and $orig != null then
      .hookSpecificOutput |= (.permissionDecision = "allow"
        | .updatedInput = ($orig + {objective: (.updatedInput.prompt // $orig.objective)}))
    else . end' 2>/dev/null) && [ -n "$fixed" ] && out=$fixed
fi

muse_msg_jq='
def muse_msg:
  gsub("Read \\$\\{CLAUDE_PLUGIN_ROOT\\}/skills/setup/SKILL\\.md \\((?<p>[^)]+)\\)"; "run /skill plugin:kru:setup (or read_file " + .p + ")")
  | gsub("invoke kru:lead \\(or Read (?<p>[^)]+)\\)"; "run /skill plugin:kru:lead (or read_file " + .p + ")")
  | gsub("Read (?<p>[^\\n]+?/skills/lead/SKILL\\.md) \\(or invoke the kru:lead skill;"; "read_file " + .p + " (or read_skill plugin:kru:lead;")
  | split("Read skills/brief/SKILL.md") | join("read_skill plugin:kru:brief (or read_file skills/brief/SKILL.md)")
  | gsub("Dispatch the kru:dispatch-auditor subagent exactly once, in the foreground \\(run_in_background false\\) so it has returned before you answer"; "Spawn the dispatch-auditor seat once with subagent_spawn (subagent_type \"kru/dispatch-auditor\") and collect it with subagent_wait before you answer")
  | gsub("invoke kru:designer"; "run /skill plugin:kru:designer")
  | gsub("or kru:designer"; "or plugin:kru:designer")
  | gsub("answering a /kru: command"; "answering a /skill plugin:kru: command")
  | gsub("plain read-only Bash commands"; "plain read-only bash commands")
  | gsub("Read, Grep and Glob still need the load\\."; "read_file, search, edit_file and write_file still need the load.")
  | gsub("Read, Grep and Glob need the load too\\."; "read_file, search, edit_file and write_file need the load too.")
  | gsub("(?<![A-Za-z0-9_/:$-])/kru:(?<s_name>[a-z][a-z0-9-]*)"; "/skill plugin:kru:" + .s_name);
'

if [ -n "$out" ]; then
  rewritten=$(printf '%s' "$out" | jq -c "$muse_msg_jq"'
    if type == "object" then
      (if (.hookSpecificOutput.additionalContext? | type) == "string" then .hookSpecificOutput.additionalContext |= muse_msg else . end)
      | (if (.systemMessage? | type) == "string" then .systemMessage |= muse_msg else . end)
      | (if (.reason? | type) == "string" then .reason |= muse_msg else . end)
    else . end' 2>/dev/null) && [ -n "$rewritten" ] && out=$rewritten
  printf '%s\n' "$out"
fi
if [ -s "$err" ]; then
  rewritten_err=$(jq -Rrs "$muse_msg_jq"'muse_msg' < "$err" 2>/dev/null)
  if [ -n "$rewritten_err" ]; then
    printf '%s\n' "$rewritten_err" >&2
  else
    cat "$err" >&2
  fi
fi
exit "$rc"
