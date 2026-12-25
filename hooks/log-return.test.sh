#!/bin/bash
# table tests for log-return.sh: each case is one seat stopping, and whether it
# is kept running, logged, or let go. run: bash hooks/log-return.test.sh
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
hook="$here/log-return.sh"

sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
home="$sandbox/home"
audit="$home/.kru/audit"
mkdir -p "$home"

blocko=better-auth-specialist plain=code-reviewer
grep -q '^## The return pass' "$root/agents/$blocko.md" || { echo "fixture drift: $blocko lost Block O"; exit 1; }
grep -q '^## The return pass' "$root/agents/$plain.md" && { echo "fixture drift: $plain gained Block O"; exit 1; }

pass=0 fail=0
report() {
  if $2; then pass=$((pass + 1)); else
    fail=$((fail + 1))
    printf 'FAIL: %s\n  %s\n' "$1" "$3"
  fi
}

# stop <sid> <agent_type> <message> [active] [transcript] — sets $out and $code
stop() {
  local input
  input=$(jq -nc --arg s "$1" --arg t "$2" --arg m "$3" --argjson a "${4:-false}" --arg tp "${5:-}" \
    '{session_id:$s, cwd:"/work/myrepo", hook_event_name:"SubagentStop", stop_hook_active:$a,
      agent_id:"x1", agent_type:$t, last_assistant_message:$m, agent_transcript_path:$tp}')
  out=$(printf '%s' "$input" | env -u KRU_HOME -u KRU_PROJECT_STORE -u KRU_STORE_URL -u CLAUDE_PLUGIN_ROOT HOME="$home" bash "$hook" "$root" 2>&1)
  code=$?
}
lines() { if [ -f "$audit/$1.jsonl" ]; then wc -l < "$audit/$1.jsonl" | tr -d ' '; else echo 0; fi; }
quiet() { [ "$code" -eq 0 ] && [ -z "$out" ] && [ "$(lines "$2")" = 0 ] && ok=true || ok=false; report "$1" "$ok" "exit $code, lines $(lines "$2"), out: $out"; }

stop a1 "kru:$blocko" "done. Return pass: read the slice whole"
quiet "block o return with the line lets go" a1
stop a2 "kru:$blocko" "Look-back: three findings"
quiet "a look-back trace counts as the line" a2
stop a3 "kru:$plain" "findings: none"
quiet "a seat without block o lets go" a3
stop a4 "Explore" "done"
quiet "a non-team agent lets go" a4
stop a5 "" "done"
quiet "an internal agent (empty type) lets go" a5

stop b1 "kru:$blocko" "all done"
ok=true
[ "$code" -eq 0 ] && [ "$(lines b1)" = 0 ] || ok=false
printf '%s' "$out" | jq -e '.decision == "block" and (.reason | test("Return pass:"))' >/dev/null 2>&1 || ok=false
report "block o return without the line is kept running" "$ok" "exit $code, out: $out"

stop b2 "kru:$blocko" "still done" true
ok=true
[ "$code" -eq 0 ] && [ -z "$out" ] && [ "$(lines b2)" = 1 ] || ok=false
tail -1 "$audit/b2.jsonl" 2>/dev/null | jq -e --arg seat "$blocko" '
  .seat == $seat and .event == "return" and .return_pass == false and .cwd == "myrepo"' >/dev/null 2>&1 || ok=false
report "second stop without the line is logged, not blocked" "$ok" "exit $code, out: $out"

tp="$sandbox/agent.jsonl"
jq -nc '{type:"assistant", message:{content:[{type:"tool_use", name:"SubagentHandback", input:{message:"Return pass: whole slice"}}]}}' > "$tp"
stop c1 "kru:$blocko" "" false "$tp"
quiet "the line in a report handed back through the tool lets go" c1

jq -nc '{type:"assistant", message:{content:[{type:"text", text:"Return pass: whole slice"}]}}' > "$tp"
stop c2 "kru:$blocko" "one more note" false "$tp"
quiet "the line in an earlier message of the seat lets go" c2

# the brief, a file or a peer message the seat wrote and the hook's own block reason name the line; none is the return
jq -nc '{type:"user", message:{role:"user", content:"Build the form. End with a Return pass: line."}}' > "$tp"
jq -nc '{type:"assistant", message:{content:[{type:"tool_use", name:"Write", input:{content:"Return pass: in a file"}}, {type:"tool_use", name:"SendMessage", input:{message:"Return pass: to a peer"}}, {type:"tool_use", name:"SubagentHandback", input:{message:"all done"}}]}}' >> "$tp"
jq -nc '{type:"user", message:{role:"user", content:[{type:"tool_result", content:[{type:"text", text:"Stop hook feedback: this return states no `Return pass:` line"}]}]}}' >> "$tp"
stop c3 "kru:$blocko" "all done" false "$tp"
ok=true
printf '%s' "$out" | jq -e '.decision == "block" and (.reason | test("Return pass:"))' >/dev/null 2>&1 || ok=false
report "a line anywhere but the seat's own return is blocked once" "$ok" "exit $code, out: $out"

# a look-back owes `Look-back:` itself — the build line does not stand in for it,
# and a seat without Block O (test-writer) is held to it too
lb="$sandbox/lookback.jsonl"
jq -nc '{type:"user", message:{role:"user", content:"Look-back, read-only. End with a `Look-back: <read> · <sources> · <found>` line."}}' > "$lb"
stop e1 "kru:$blocko" "findings: none. Return pass: read the slice" false "$lb"
ok=true
[ "$code" -eq 0 ] && [ "$(lines e1)" = 0 ] || ok=false
printf '%s' "$out" | jq -e '.decision == "block" and (.reason | test("Look-back: <what it read>"))' >/dev/null 2>&1 || ok=false
report "look-back seat with only a Return pass line is blocked once" "$ok" "exit $code, out: $out"

stop e2 "kru:test-writer" "findings: none" false "$lb"
ok=true
[ "$code" -eq 0 ] && [ "$(lines e2)" = 0 ] || ok=false
printf '%s' "$out" | jq -e '.decision == "block" and (.reason | test("Look-back:"))' >/dev/null 2>&1 || ok=false
report "test-writer look-back without the line is blocked once" "$ok" "exit $code, out: $out"

stop e3 "kru:test-writer" "findings: none" true "$lb"
ok=true
[ "$code" -eq 0 ] && [ -z "$out" ] && [ "$(lines e3)" = 1 ] || ok=false
report "second stop of a look-back without the line is logged, not blocked" "$ok" "exit $code, out: $out"

stop e4 "kru:test-writer" "Look-back: 4 test files · testing skill · clean" false "$lb"
quiet "test-writer look-back with the line lets go" e4

# the brief's own mention of the line is not the seat's return
printf '%s\n' '{"type":"assistant","message":{"content":"Look-back: read lane · vitest docs · clean"}}' >> "$lb"
stop e5 "kru:$blocko" "done" false "$lb"
quiet "look-back line found in the seat's own turns lets go" e5

# the hook's own block reason lands in the transcript as an attachment; it is not the seat's line
lb2="$sandbox/lookback2.jsonl"
jq -nc '{type:"user", message:{role:"user", content:[{type:"text", text:"Look-back, read-only. End your return with Look-back: <read> · <sources> · <found>."}]}}' > "$lb2"
printf '%s\n' '{"type":"attachment","attachment":{"type":"hook_blocking_error","blockingError":"End your return with `Look-back: <what it read>`"}}' >> "$lb2"
stop e6 "kru:test-writer" "findings: none" true "$lb2"
ok=true
[ "$code" -eq 0 ] && [ -z "$out" ] && [ "$(lines e6)" = 1 ] || ok=false
tail -1 "$audit/e6.jsonl" 2>/dev/null | jq -e '.event == "return" and .return_pass == false' >/dev/null 2>&1 || ok=false
report "array-shaped brief, and the hook's own block reason does not count as the line" "$ok" "exit $code, out: $out"

# thinking and a file the seat wrote are not the line it returns
lb3="$sandbox/lookback3.jsonl"
jq -nc '{type:"user", message:{role:"user", content:"Look-back, read-only. End your return with Look-back: <read> · <sources> · <found>."}}' > "$lb3"
jq -nc '{type:"assistant", message:{content:[{type:"thinking", thinking:"I owe a Look-back: line"}, {type:"tool_use", name:"Write", input:{content:"Look-back: in the report file"}}, {type:"text", text:"findings: none"}]}}' >> "$lb3"
stop e7 "kru:test-writer" "findings: none" true "$lb3"
ok=true
[ "$code" -eq 0 ] && [ -z "$out" ] && [ "$(lines e7)" = 1 ] || ok=false
report "look-back line only in thinking or a tool input is not the return" "$ok" "exit $code, out: $out"
jq -nc '{type:"assistant", message:{content:[{type:"text", text:"Look-back: 2 files · testing · clean"}]}}' >> "$lb3"
stop e8 "kru:test-writer" "" false "$lb3"
quiet "look-back line in a text item of the seat's own turn lets go" e8

# a build brief: Block O seats owe the Return pass line, others do not
bt="$sandbox/build.jsonl"
jq -nc '{type:"user", message:{role:"user", content:"Build the form."}}' > "$bt"
stop f1 "kru:$blocko" "all done" false "$bt"
ok=true
printf '%s' "$out" | jq -e '.decision == "block" and (.reason | test("Return pass:"))' >/dev/null 2>&1 || ok=false
report "build return without the line is still blocked for Return pass" "$ok" "exit $code, out: $out"
jq -nc '{type:"user", message:{role:"user", content:"Land the fix for the finding; the look-back report is at /tmp/lookback.md. Add a Return pass: line."}}' > "$bt"
stop f3 "kru:$blocko" "Return pass: typecheck clean" false "$bt"
quiet "a build brief that only mentions a look-back is not held to Look-back" f3
stop f2 "kru:test-writer" "all done" false "$bt"
quiet "a build seat without block o still lets go" f2

# the auditor stopping deletes its session ledger; another seat's stop leaves it
mkdir -p "$audit"
printf '%s\n' '{"seat":"x"}' > "$audit/d1.jsonl"
stop d1 "kru:dispatch-auditor" "1 dispatches audited"
[ "$code" -eq 0 ] && [ -z "$out" ] && [ ! -e "$audit/d1.jsonl" ] && ok=true || ok=false
report "dispatch-auditor stopping deletes its session ledger" "$ok" "exit $code, out: $out, ledger present: $([ -e "$audit/d1.jsonl" ] && echo yes || echo no)"

printf '%s\n' '{"seat":"x"}' > "$audit/d2.jsonl"
printf '%s\n' '{"seat":"x"}' > "$audit/d3.jsonl"
stop d2 "kru:$blocko" "Return pass: read the slice whole"
stop d2 "kru:$plain" "findings: none"
[ -e "$audit/d2.jsonl" ] && [ -e "$audit/d3.jsonl" ] && ok=true || ok=false
report "another seat's stop leaves the session ledger in place" "$ok" "d2 present: $([ -e "$audit/d2.jsonl" ] && echo yes || echo no)"
stop d2 "kru:dispatch-auditor" "done"
[ ! -e "$audit/d2.jsonl" ] && [ -e "$audit/d3.jsonl" ] && ok=true || ok=false
report "the auditor's stop deletes only its own session's ledger" "$ok" "d3 present: $([ -e "$audit/d3.jsonl" ] && echo yes || echo no)"

printf '%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
