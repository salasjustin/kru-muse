#!/bin/bash
# subagentstop: a seat carrying Block O owes a `Return pass:` line (a reflect
# look-back owes `Look-back:` instead). this is the one moment the return
# exists — posttooluse on the dispatch fires at launch for a background seat,
# with nothing to read — so the check lives here. a seat stopping without the
# line is kept running once and asked for it; one that still stops without it
# is logged to the session ledger for dispatch-auditor. fail open everywhere.
command -v jq >/dev/null 2>&1 || exit 0
plugin_root="${1:-$CLAUDE_PLUGIN_ROOT}"
[ -d "$plugin_root/agents" ] || exit 0
. "$plugin_root/scripts/kru-store.sh" 2>/dev/null || exit 0
input=$(cat) || exit 0

seat=$(printf '%s' "$input" | jq -r '.agent_type // empty' 2>/dev/null)
seat="${seat#kru:}"
[ -z "$seat" ] && exit 0
# the auditor stopping is the audit's completion mark: the ledger's absence is
# what the Stop nudge reads as audited, and a hook deletes it without a prompt
if [ "$seat" = "dispatch-auditor" ]; then
  sid=$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null)
  [ -n "$sid" ] && rm -f "$(kru_path "audit/$sid")" 2>/dev/null
  exit 0
fi
[ -f "$plugin_root/agents/${seat}.md" ] || exit 0
tpath=$(printf '%s' "$input" | jq -r '.agent_transcript_path // empty' 2>/dev/null)
tpath="${tpath/#\~/$HOME}"

# a look-back brief ends by asking for the `Look-back:` line (reflect step 5), in
# the first user message of the seat's own transcript; a build brief that only
# mentions a look-back does not. the seat owes the line whatever else it carries
lookback=false
if [ -n "$tpath" ] && [ -f "$tpath" ]; then
  brief=$(head -n 20 "$tpath" 2>/dev/null | jq -rs '[.[] | select(.type == "user")][0] | (.message.content // .content // "") | if type == "array" then map(.text? // "") | join(" ") else . end' 2>/dev/null)
  printf '%s' "$brief" | grep -q 'Look-back:' && lookback=true
fi
if $lookback; then
  trace='Look-back:'
  reason='kru: this is a look-back and your return states no `Look-back:` line. End your return with `Look-back: <what it read> · <sources loaded> · <found, or clean>`, naming the files you read, the sources you loaded and what you found.'
else
  grep -q '^## The return pass' "$plugin_root/agents/${seat}.md" 2>/dev/null || exit 0
  trace='Return pass:|Look-back:'
  reason='kru: your seat prompt carries `## The return pass` and this return states no `Return pass:` line. Run the pass over the slice as that section describes, then end your return with the line.'
fi
printf '%s' "$input" | jq -r '.last_assistant_message // ""' 2>/dev/null | grep -qE "$trace" && exit 0
# last_assistant_message holds the report, handed back through a tool or not. a
# seat that states the line and then adds a closing remark has it one message
# earlier, in its own transcript. that file also copies the brief, the system
# prompt and this hook's own block reason, all of which name the line: only what
# the seat said or handed back counts
if [ -n "$tpath" ] && [ -f "$tpath" ]; then
  tail -c 200000 "$tpath" 2>/dev/null | jq -Rr 'fromjson? | select(.type == "assistant") | .message.content | if type == "array" then map(if .type == "text" then .text elif .type == "tool_use" and .name == "SubagentHandback" then .input.message else empty end | strings) | join("\n") else . end' 2>/dev/null | grep -qE "$trace" && exit 0
fi

active=$(printf '%s' "$input" | jq -r '.stop_hook_active // false' 2>/dev/null)
if [ "$active" != "true" ]; then
  jq -n --arg reason "$reason" '{ decision: "block", reason: $reason }'
  exit 0
fi

sid=$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null)
[ -z "$sid" ] && exit 0
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)
cwd_slug=""
d="$cwd"
while [ -n "$d" ] && [ "$d" != "/" ] && [ "$d" != "." ]; do
  [ -e "$d/.git" ] && { cwd_slug=$(basename "$d"); break; }
  d=$(dirname "$d")
done
[ -z "$cwd_slug" ] && [ -n "$cwd" ] && cwd_slug=$(basename "$cwd")

dir="$(kru_path audit)"
mkdir -p "$dir" 2>/dev/null || exit 0
jq -nc --arg seat "$seat" --arg slug "$cwd_slug" '{
  ts: (now | todate), cwd: $slug, seat: $seat, event: "return", return_pass: false
}' >> "$dir/$sid.jsonl" 2>/dev/null
exit 0
