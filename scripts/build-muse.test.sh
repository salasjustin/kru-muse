#!/bin/bash
# tests for build-muse.sh: the build is repeatable, the install goes through the Muse CLI, and the
# check catches what the build must never leave. run: bash scripts/build-muse.test.sh
# no test needs a real muse: --install and --live-check run against a stub MUSE_BIN
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
build="$here/build-muse.sh"

sandbox=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$sandbox"' EXIT
pass=0 fail=0
report() {
  if [ "$2" = true ]; then pass=$((pass + 1)); else
    fail=$((fail + 1))
    printf 'FAIL: %s\n  %s\n' "$1" "$3"
  fi
}
# run the body in a subshell so `exit 1` inside a check loop cannot abort $(...) before `echo false`
check() { report "$1" "$( (eval "$2") && echo true || echo false)" "${3:-}"; }

out="$sandbox/out"
bash "$build" "$out" >/dev/null 2>&1
check "builds a tree with a Claude-compatible manifest Muse imports" 'jq -e ".name == \"kru\" and .version == \"$(cat "$root/VERSION")\" and (keys == [\"description\", \"name\", \"version\"])" "$out/.claude-plugin/plugin.json" >/dev/null'
check "the build passes its own check" 'bash "$build" --check "$out" >/dev/null 2>&1'

cp -R "$out" "$sandbox/first"
bash "$build" "$out" >/dev/null 2>&1
check "a rebuild is byte-identical" 'diff -r "$sandbox/first" "$out" >/dev/null'

want=$(ls "$root/skills" | wc -l | tr -d ' ')
seats=$(ls "$root/agents" | wc -l | tr -d ' ')
check "every skill folder is built" '[ "$(ls "$out/skills" | wc -l | tr -d " ")" = "$want" ]'
check "every seat is an Agent Definition in agents/" '[ "$(ls "$out/agents" | wc -l | tr -d " ")" = "$seats" ]'
check "a manual-only skill keeps disable-model-invocation" 'grep -qx "disable-model-invocation: true" "$out/skills/reflect/SKILL.md"'
check "no skill keeps allowed-tools" '! grep -rlq "^allowed-tools:" "$out/skills" --include=SKILL.md'
check "seats name Muse tools and a Muse model tier" '
  grep -qx "model: muse-wonder-full-1.0" "$out/agents/code-reviewer.md" \
  && grep -q "^tools: .*read_file" "$out/agents/code-reviewer.md" \
  && grep -q "^tools: .*bash" "$out/agents/code-reviewer.md" \
  && ! grep -qE "^tools: .*\b(Read|Grep|Glob|Bash|Skill|WebFetch)\b" "$out"/agents/*.md
'
check "a seat keeps only the keys Muse reads" '! awk "FNR == 1 { fm = 0 } /^---\$/ { fm++; next } fm == 1" "$out"/agents/*.md | grep -E "^[A-Za-z-]+:" | grep -vE "^(name|description|model|effort|memory|tools):" | grep -q .'
check "every Sonnet seat gets the Spark tier" '
  for f in $(grep -l "^model: claude-sonnet" "$root"/agents/*.md); do
    grep -qx "model: muse-spark-1.3" "$out/agents/$(basename "$f")" || exit 1
  done'
# grep exits 1 for "no match" and 2 for an error: `! grep` would pass on both, so the clean read is
# exit 1 exactly, paired with planted names the same pattern must find
model_re='claude-(opus|sonnet|haiku|fable)|\b(Opus|Sonnet|Haiku|Fable)\b'
grep -rEq "$model_re" "$out"; scan=$?
check "no Claude model name is anywhere in the build" '[ "$scan" -eq 1 ]' "grep exit $scan"
mkdir -p "$sandbox/planted"; printf 'pin claude-opus-5-5\n' > "$sandbox/planted/id"; printf 'ask Sonnet\n' > "$sandbox/planted/word"
check "the Claude model scan finds a planted model id and a planted model word" 'grep -rEl "$model_re" "$sandbox/planted" | wc -l | grep -q "^ *2$"'
check "the built ROSTER.md carries the generated Muse tier table" 'grep -F "\`code-reviewer\`," "$out/ROSTER.md" | grep -qF "\`muse-wonder-full-1.0\`" && ! grep -qE "premium tier|Why full model IDs" "$out/ROSTER.md"'
check "a Claude id in a source skill reads as a Muse tier in the built one" 'grep -qE "claude-opus-[0-9]+-[0-9]+" "$root/skills/roster/hire.md" && grep -qF "\`muse-wonder-full-1.0\` for code/judgment seats" "$out/skills/roster/hire.md"'

check "reflect ships a Muse-native workflow" '
  grep -qF "\`subagent_spawn\`" "$out/skills/reflect/SKILL.md" \
  && grep -qF "\`subagent_wait\`" "$out/skills/reflect/SKILL.md" \
  && grep -qF "\`muse exec\`" "$out/skills/reflect/SKILL.md" \
  && grep -qF "kru/" "$out/skills/reflect/SKILL.md"
'
check "lead uses Muse-native names" '
  grep -qF "your stack is Muse Code itself" "$out/skills/lead/SKILL.md" \
  && grep -qF "\`write_todos\`" "$out/skills/lead/SKILL.md" \
  && grep -qF "Muse does not load that file by itself" "$out/skills/lead/SKILL.md" \
  && ! grep -qF "bundled Claude Code" "$out/skills/lead/SKILL.md"
'
check "skill commands read as /skill plugin:kru:<name>" '! grep -rqE "(^|[^A-Za-z0-9_/:$-])/kru:[a-z]" "$out/skills" && grep -rqF "/skill plugin:kru:" "$out/skills"'
setup_cli_re='\bclaude[[:space:]]+(mcp|plugin)\b|\bCLAUDE_CODE_ENABLE_TODO_TOOLS\b'
grep -rqE "$setup_cli_re" "$out/skills/setup"; setup_cli_scan=$?
check "setup uses the muse CLI and no Claude-only command" 'grep -qF "\`muse mcp list\`" "$out/skills/setup/SKILL.md" && [ "$setup_cli_scan" -eq 1 ]' "cli scan exit $setup_cli_scan"
adapter_cmd='bash "${MUSE_PLUGIN_ROOT}/hooks/muse-adapter.sh" '
root_arg=' "${MUSE_PLUGIN_ROOT}"'
check "every hook runs through the adapter with the plugin root" '
  jq -e --arg a "$adapter_cmd" --arg r "$root_arg" "[.hooks[][] | .hooks[].command] | length > 0 and all(startswith(\$a)) and all(endswith(\$r))" "$out/hooks/hooks.json" >/dev/null'
check "subagent_spawn wires check-handoff before and log-dispatch after" '
  jq -e "[.hooks.PreToolUse[] | select(.matcher == \"subagent_spawn\") | .hooks[].command | select(test(\"muse-adapter\\\\.sh\\\" PreToolUse check-handoff \"))] | length == 1" "$out/hooks/hooks.json" >/dev/null \
  && jq -e "[.hooks.PostToolUse[] | select(.matcher == \"subagent_spawn\") | .hooks[].command | select(test(\"muse-adapter\\\\.sh\\\" PostToolUse log-dispatch \"))] | length == 1" "$out/hooks/hooks.json" >/dev/null
'
check "a read that ran reaches record-read on PostToolUse" 'jq -e "[.hooks.PostToolUse[] | select(.matcher | test(\"read_skill\")) | .hooks[].command | select(test(\"PostToolUse record-read \"))] | length == 1" "$out/hooks/hooks.json" >/dev/null'
check "the prompt reaches record-prompt on UserPromptSubmit" 'jq -e "[.hooks.UserPromptSubmit[].hooks[].command | select(test(\"UserPromptSubmit record-prompt \"))] | length == 1" "$out/hooks/hooks.json" >/dev/null'
check "no hook rides on the Claude Setup event" 'jq -e ".hooks | has(\"Setup\") | not" "$out/hooks/hooks.json" >/dev/null'
ro_line=$(grep -m1 "^grep -m1 '^tools:'.*readonly_seat=true\$" "$out/hooks/check-handoff.sh")
mkdir -p "$sandbox/ro/agents"
printf -- '---\nname: editor\ntools: read_file, edit_file, bash\n---\n' > "$sandbox/ro/agents/editor.md"
printf -- '---\nname: writer\ntools: read_file, write_file\n---\n' > "$sandbox/ro/agents/writer.md"
cp "$out/agents/code-reviewer.md" "$sandbox/ro/agents/"
seat_readonly() { (plugin_root=$sandbox/ro; seat=$1; readonly_seat=false; eval "$ro_line"; echo "$readonly_seat"); }
check "check-handoff reads a seat with Muse edit tools as one that edits" '[ -n "$ro_line" ] && [ "$(seat_readonly editor)" = false ] && [ "$(seat_readonly writer)" = false ] && [ "$(seat_readonly code-reviewer)" = true ]' "line [$ro_line] editor $(seat_readonly editor) writer $(seat_readonly writer) code-reviewer $(seat_readonly code-reviewer)"
check "the adapter ships and its test does not" '[ -x "$out/hooks/muse-adapter.sh" ] && [ ! -e "$out/hooks/muse-adapter.test.sh" ]'
check "plugin-root and tool names are rewritten" '! grep -rq "CLAUDE_PLUGIN_ROOT" "$out/skills" && grep -q "<plugin-root>/references/routing.md" "$out/skills/lead/SKILL.md"'

# --no-hooks and --root builds (combined and standalone)
nh="$sandbox/no-hooks"
bash "$build" --no-hooks --root /opt/kru-muse "$nh" >/dev/null 2>&1; c=$?
check "--no-hooks --root builds cleanly and passes --check" '[ "$c" -eq 0 ] && bash "$build" --check "$nh" >/dev/null 2>&1' "exit $c"
check "--no-hooks omits hooks/ while keeping all skills and seats" '
  [ ! -e "$nh/hooks" ] \
  && grep -qx "hooks=0" "$nh/.kru-muse-build" \
  && grep -qx "root=/opt/kru-muse" "$nh/.kru-muse-build" \
  && [ "$(ls "$nh/skills" | wc -l | tr -d " ")" = "$want" ] \
  && [ "$(ls "$nh/agents" | wc -l | tr -d " ")" = "$seats" ] \
  && grep -qF "/opt/kru-muse/references/routing.md" "$nh/skills/lead/SKILL.md" \
  && ! grep -rq "<plugin-root>" "$nh/skills" "$nh/agents"
'
root_only="$sandbox/root-only"
bash "$build" --root /opt/kru-hooks "$root_only" >/dev/null 2>&1; c=$?
check "standalone --root resolves paths while keeping hooks" '[ "$c" -eq 0 ] && bash "$build" --check "$root_only" >/dev/null 2>&1 && [ -d "$root_only/hooks" ] && grep -qx "hooks=1" "$root_only/.kru-muse-build" && grep -qF "/opt/kru-hooks/references/routing.md" "$root_only/skills/lead/SKILL.md"' "exit $c"
rm -rf "$sandbox/nh-leak"; cp -R "$nh" "$sandbox/nh-leak"
mkdir -p "$sandbox/nh-leak/hooks" && printf '{"hooks":{}}\n' > "$sandbox/nh-leak/hooks/hooks.json"
msg=$(bash "$build" --check "$sandbox/nh-leak" 2>&1); c=$?
check "--check rejects hooks.json inside a hooks-free build" '[ "$c" -ne 0 ] && grep -qF "hooks/hooks.json present in a hooks-free build" <<< "$msg"' "exit $c [$msg]"
rm -rf "$sandbox/nh-leak"; cp -R "$nh" "$sandbox/nh-leak"
sed 's/^hooks=.*/hooks=bogus/' "$sandbox/nh-leak/.kru-muse-build" > "$sandbox/x" && cp "$sandbox/x" "$sandbox/nh-leak/.kru-muse-build"
msg=$(bash "$build" --check "$sandbox/nh-leak" 2>&1); c=$?
check "--check rejects an invalid hooks marker value" '[ "$c" -ne 0 ] && grep -qF "marker has invalid hooks value" <<< "$msg"' "exit $c [$msg]"

# the check fails on each thing it guards, and says which: a bare non-zero exit would stay green
# if the check died for some other reason
edit() { sed "$1" "$2" > "$sandbox/x" && cp "$sandbox/x" "$2"; }
mutate() { # <label> <text the check must print> <edit, run inside a copy of the built tree>
  rm -rf "$sandbox/leak"; cp -R "$out" "$sandbox/leak"
  (cd "$sandbox/leak" && eval "$3")
  msg=$(bash "$build" --check "$sandbox/leak" 2>&1); c=$?
  report "$1" "$([ "$c" -ne 0 ] && printf '%s' "$msg" | grep -qF -- "$2" && echo true || echo false)" "exit $c, wanted [$2] in: $msg"
}
mutate "a plugin-root variable left in a skill fails the check" "CLAUDE_PLUGIN_ROOT left" 'printf "%s\n" "run \${CLAUDE_PLUGIN_ROOT}/x" >> skills/lead/SKILL.md'
mutate "a /kru: command left in a skill fails the check" "skills/lead/SKILL.md: a /kru: skill command left" 'printf "%s\n" "then run /kru:reflect" >> skills/lead/SKILL.md'
mutate "a Claude tool name left in a skill fails the check" 'Claude Code tool name `Bash` left' 'printf "%s\n" "then use the \`Bash\` tool" >> skills/lead/SKILL.md'
mutate "a Claude model name left in a skill fails the check" "Claude model name 'claude-opus' left" 'printf "%s\n" "pin claude-opus-5-5" >> skills/lead/SKILL.md'
mutate "a Claude model name left in a hook script fails the check" "hooks/lead-first.sh: Claude model name 'Sonnet' left" 'printf "%s\n" "# Sonnet" >> hooks/lead-first.sh'
mutate "a lead that names the seat field agentType fails the check" "skills/lead/SKILL.md: missing Muse-native \`subagent_type\` (\`kru/<seat>\`)" 'edit "s|subagent_type\(. (.kru/<seat>\)|agentType\1|" skills/lead/SKILL.md'
mutate "a skill whose name differs from its folder fails the check" "skill folder lead: frontmatter name is 'leader'" 'edit "s/^name: lead\$/name: leader/" skills/lead/SKILL.md'
mutate "a skill with allowed-tools fails the check" "skill lead: allowed-tools left" 'edit "s/^name: lead\$/name: lead\nallowed-tools: Read/" skills/lead/SKILL.md'
mutate "a skill whose activation differs from the source fails the check" "skill reflect: disable-model-invocation differs from the source" 'edit "/^disable-model-invocation:/d" skills/reflect/SKILL.md'
mutate "a seat with a Claude model fails the check" "agents/code-reviewer.md: model 'claude-x' is not a Muse tier" 'edit "s/^model: .*/model: claude-x/" agents/code-reviewer.md'
mutate "a seat with a Claude tool fails the check" "agents/code-reviewer.md: tool 'Grep' is not a Muse tool" 'edit "s/^tools: /tools: Grep, /" agents/code-reviewer.md'
mutate "a seat with a key Muse does not read fails the check" "agents/code-reviewer.md: frontmatter key 'experimental' is not one Muse reads" 'edit "s/^name: code-reviewer\$/name: code-reviewer\nexperimental: x/" agents/code-reviewer.md'
mutate "a seat with an empty description fails the check" "agents/code-reviewer.md: needs name = file name and a description" 'edit "s/^description: .*/description: /" agents/code-reviewer.md'
mutate "a seat file missing fails the check" "seats differ from the source seats" 'rm agents/test-writer.md'
mutate "a manifest with another name fails the check" "manifest name is 'other', expected 'kru'" 'jq ".name = \"other\"" .claude-plugin/plugin.json > "$sandbox/x" && cp "$sandbox/x" .claude-plugin/plugin.json'
mutate "a manifest path that is not in the tree fails the check" "manifest skills path './nowhere/' is not in the tree" 'jq ".skills = \"./nowhere/\"" .claude-plugin/plugin.json > "$sandbox/x" && cp "$sandbox/x" .claude-plugin/plugin.json'
mutate "a manifest at another version fails the check" "manifest version '0.0.0' differs from VERSION" 'jq ".version = \"0.0.0\"" .claude-plugin/plugin.json > "$sandbox/x" && cp "$sandbox/x" .claude-plugin/plugin.json'
mutate "a skill dropped from the build fails the check" "skills differ from the source: ['lead']" 'rm -rf skills/lead'
mutate "a hook command the check cannot read fails the check" "unreadable command" 'edit "s/muse-adapter\\.sh/muse-adaptor.sh/" hooks/hooks.json'
mutate "a hook whose script is not in the tree fails the check" "no hooks/lead-first.sh in the tree" 'rm hooks/lead-first.sh'
mutate "a check-handoff without the Muse tool-name rewrite fails the check" "hooks/check-handoff.sh: missing the Muse tool-name rewrite" 'edit "s/|edit_file|write_file|apply_patch//" hooks/check-handoff.sh'
mutate "a missing adapter fails the check" "hooks/muse-adapter.sh: missing" 'rm hooks/muse-adapter.sh'
mutate "a plugin-root path that resolves in the source but not in the build fails the check" "<plugin-root>/README.md exists in the source but not in the build" 'printf "%s\n" "see <plugin-root>/README.md" >> skills/lead/SKILL.md'
mutate "a missing roster tier section fails the check" "ROSTER.md: expected the Muse model tier section" 'edit "s/muse-wonder-full-1.0/x/g" ROSTER.md'
mutate "a missing native reflect step fails the check" "skills/reflect/SKILL.md: missing Muse-native \`muse exec\`" 'edit "s/muse exec/x exec/g" skills/reflect/SKILL.md'
mutate "a Claude CLI command left in setup fails the check" "skills/setup/SKILL.md: Claude-only CLI/switch 'claude mcp' left" 'printf "%s\n" "run claude mcp list" >> skills/setup/SKILL.md'
mutate "a Claude-only passage left fails the check" "skills/lead/SKILL.md: a Claude-only passage is left" 'printf "%s\n" "Keep a running worklist in the task tools (\`TaskCreate\` ·" "\`TaskUpdate\`, or \`TodoWrite\` where those are off)." >> skills/lead/SKILL.md'
mkdir -p "$sandbox/old-codex" && printf 'root=/tmp/x\ntarget=codex\nversion=0.1.0\n' > "$sandbox/old-codex/.kru-muse-build"
msg=$(bash "$build" --check "$sandbox/old-codex" 2>&1); c=$?
check "--check refuses a marker for another target" '[ "$c" -eq 1 ] && grep -qF "is not a Muse tree this script built" <<< "$msg"' "exit $c [$msg]"

# a new upstream seat builds and checks; a seat on a model family with no tier, or a tool with no
# Muse counterpart, fails the build and names it
src="$sandbox/src"; mkdir -p "$src"
git -C "$root" ls-files -z | tar -C "$root" --null -T - -cf - | tar -C "$src" -xf -
sed 's/^name: stripe-specialist$/name: zz-new-seat/' "$root/agents/stripe-specialist.md" > "$src/agents/zz-new-seat.md"
msg=$(bash "$src/scripts/build-muse.sh" "$sandbox/newseat" 2>&1); c=$?
check "a new upstream seat builds cleanly with a Muse tier" '[ "$c" -eq 0 ] && grep -qE "^model: muse-" "$sandbox/newseat/agents/zz-new-seat.md" && bash "$src/scripts/build-muse.sh" --check "$sandbox/newseat" >/dev/null 2>&1 && grep -qF "zz-new-seat" "$sandbox/newseat/ROSTER.md"' "exit $c [$msg]"
sed -i 's/^model: .*/model: gpt-9/' "$src/agents/zz-new-seat.md"
msg=$(bash "$src/scripts/build-muse.sh" "$sandbox/newseat2" 2>&1); c=$?
check "a seat on a model with no Muse tier fails the build and names it" '[ "$c" -eq 1 ] && grep -qF "agents/zz-new-seat.md: model '"'"'gpt-9'"'"' has no Muse tier" <<< "$msg" && [ ! -e "$sandbox/newseat2" ]' "exit $c [$msg]"
sed "s/^name: code-reviewer$/name: zz-new-seat/; s/^tools: /tools: NewTool, /" "$root/agents/code-reviewer.md" > "$src/agents/zz-new-seat.md"
msg=$(bash "$src/scripts/build-muse.sh" "$sandbox/newseat3" 2>&1); c=$?
check "a seat tool with no Muse counterpart fails the build and names it" '[ "$c" -eq 1 ] && grep -qF "tool '"'"'NewTool'"'"' has no Muse counterpart" <<< "$msg"' "exit $c [$msg]"
rm "$src/agents/zz-new-seat.md"

# a source ROSTER.md whose model-section anchors moved fails the build and names them
rout="$sandbox/rout"
roster_anchor_fails() { # <label> <sed edit of ROSTER.md>
  sed "$2" "$root/ROSTER.md" > "$src/ROSTER.md"
  if cmp -s "$src/ROSTER.md" "$root/ROSTER.md"; then report "$1" false "[$2] left ROSTER.md as the source has it"; return; fi
  msg=$(bash "$src/scripts/build-muse.sh" "$rout" 2>&1); c=$?
  report "$1" "$([ "$c" -eq 1 ] && printf '%s' "$msg" | grep -qF "ROSTER.md: the model section needs one '## Model tiers' heading" && [ ! -e "$rout" ] && echo true || echo false)" "exit $c [$msg]"
}
roster_anchor_fails "a source ROSTER.md without the closing paragraph fails the build and says so" 's/^Fable [0-9.]* is the premium tier/The premium tier/'
roster_anchor_fails "a source ROSTER.md without the model heading fails the build and says so" 's/^## Model tiers$/## Models/'
# the closing anchor takes any Fable version, not only the one upstream names today
sed 's/^Fable [0-9.]* is the premium tier/Fable 6 is the premium tier/' "$root/ROSTER.md" > "$src/ROSTER.md"
if cmp -s "$src/ROSTER.md" "$root/ROSTER.md"; then report "a closing paragraph naming another Fable version is swapped out" false "the version edit left ROSTER.md as the source has it"
else
  rm -rf "$rout"; bash "$src/scripts/build-muse.sh" "$rout" >/dev/null 2>&1; c=$?
  check "a closing paragraph naming another Fable version is swapped out" '[ "$c" -eq 0 ] && grep -qF "\`muse-wonder-full-1.0\`" "$rout/ROSTER.md" && ! grep -q "premium tier" "$rout/ROSTER.md"' "exit $c"
  rm -rf "$rout"
fi
cp "$root/ROSTER.md" "$src/ROSTER.md"
# an unmatched REWORDS anchor fails the build instead of silently shipping Claude wording
sed 's/your stack is Claude Code itself/your stack is something else/' "$root/skills/lead/SKILL.md" > "$src/skills/lead/SKILL.md"
msg=$(bash "$src/scripts/build-muse.sh" "$rout" 2>&1); c=$?
check "an unmatched REWORDS anchor fails the build and names the file" '[ "$c" -eq 1 ] && [ ! -e "$rout" ] && grep -qF "unmatched REWORDS anchor" <<< "$msg" && grep -qF "skills/lead/SKILL.md" <<< "$msg"' "exit $c [$msg]"
cp "$root/skills/lead/SKILL.md" "$src/skills/lead/SKILL.md"
# a moved hook-script anchor fails the build instead of shipping a hook that misreads Muse seat files
sed 's/(Edit|Write)/(Edit|Write|MultiEdit)/' "$root/hooks/check-handoff.sh" > "$src/hooks/check-handoff.sh"
msg=$(bash "$src/scripts/build-muse.sh" "$rout" 2>&1); c=$?
check "an unmatched HOOK_REWORDS anchor fails the build and names the script" '[ "$c" -eq 1 ] && [ ! -e "$rout" ] && grep -qF "hooks/check-handoff.sh: HOOK_REWORDS anchor not found" <<< "$msg"' "exit $c [$msg]"
cp "$root/hooks/check-handoff.sh" "$src/hooks/check-handoff.sh"
# a hook added upstream with no Muse entry, or one HOOKS carries that upstream removed, fails the build
jq '.hooks.Stop += [{hooks: [{type: "command", command: "bash \"${CLAUDE_PLUGIN_ROOT}/hooks/zz-new.sh\" \"${CLAUDE_PLUGIN_ROOT}\""}]}]' \
  "$root/hooks/hooks.json" > "$src/hooks/hooks.json"
msg=$(bash "$src/scripts/build-muse.sh" "$rout" 2>&1); c=$?
check "a hook added upstream with no Muse entry fails the build and names it" '[ "$c" -eq 1 ] && [ ! -e "$rout" ] && grep -qF "hooks/hooks.json: Stop zz-new (timeout None) has no matching Muse entry" <<< "$msg"' "exit $c [$msg]"
jq '(.hooks.PreToolUse[] | select(.matcher == "Write|Edit|NotebookEdit|Bash")).matcher = "Write|Edit|NotebookEdit"' \
  "$root/hooks/hooks.json" > "$src/hooks/hooks.json"
msg=$(bash "$src/scripts/build-muse.sh" "$rout" 2>&1); c=$?
check "a hook matcher changed upstream fails the build and names it" '[ "$c" -eq 1 ] && grep -qF "hooks/hooks.json: PreToolUse [write_file|edit_file|apply_patch] brainstorm-guard (timeout 10) has no matching Muse entry" <<< "$msg"' "exit $c [$msg]"
jq '(.hooks.PreToolUse[] | select(.matcher == "Agent")).matcher = "Agent|Task"' "$root/hooks/hooks.json" > "$src/hooks/hooks.json"
msg=$(bash "$src/scripts/build-muse.sh" "$rout" 2>&1); c=$?
check "a matcher tool with no Muse counterpart fails the build and names it" '[ "$c" -eq 1 ] && grep -qF "matcher tool '"'"'Task'"'"' has no Muse counterpart" <<< "$msg"' "exit $c [$msg]"
jq '(.hooks.PreToolUse[] | select(.matcher == "Write|Edit|NotebookEdit|Bash")).matcher = "NotebookEdit"' "$root/hooks/hooks.json" > "$src/hooks/hooks.json"
msg=$(bash "$src/scripts/build-muse.sh" "$rout" 2>&1); c=$?
check "a matcher that names no Muse tool fails the build instead of matching every call" '[ "$c" -eq 1 ] && grep -qF "matcher '"'"'NotebookEdit'"'"' names no tool Muse has; add ('"'"'PreToolUse'"'"', '"'"'brainstorm-guard'"'"') to DROPPED_HOOKS" <<< "$msg"' "exit $c [$msg]"
cp "$src/scripts/build-muse.sh" "$sandbox/build-muse.sh.orig"
sed -i 's/^DROPPED_HOOKS = {/&("PreToolUse", "brainstorm-guard"), /; /"brainstorm-guard", \[\], 10),$/d' "$src/scripts/build-muse.sh"
msg=$(bash "$src/scripts/build-muse.sh" "$sandbox/dropped" 2>&1); c=$?
check "a no-tool matcher hook moved to DROPPED_HOOKS builds without it" '[ "$c" -eq 0 ] && ! grep -qF brainstorm-guard "$sandbox/dropped/hooks/hooks.json"' "exit $c [$msg]"
cp "$sandbox/build-muse.sh.orig" "$src/scripts/build-muse.sh"
jq '(.hooks.Stop[].hooks[] | select(.command | contains("store-sync"))).timeout = 45' "$root/hooks/hooks.json" > "$src/hooks/hooks.json"
msg=$(bash "$src/scripts/build-muse.sh" "$rout" 2>&1); c=$?
check "a hook timeout changed upstream fails the build" '[ "$c" -eq 1 ] && grep -qF "Stop store-sync stop (timeout 45) has no matching Muse entry" <<< "$msg"' "exit $c [$msg]"
jq 'del(.hooks.SubagentStop)' "$root/hooks/hooks.json" > "$src/hooks/hooks.json"
msg=$(bash "$src/scripts/build-muse.sh" "$rout" 2>&1); c=$?
check "a hook removed upstream that HOOKS still carries fails the build and names it" '[ "$c" -eq 1 ] && grep -qF "HOOKS: SubagentStop log-return (timeout 10) is not in hooks/hooks.json" <<< "$msg"' "exit $c [$msg]"
cp "$root/hooks/hooks.json" "$src/hooks/hooks.json"
# a skill whose folder and frontmatter name differ fails the build
sed 's/^name: trail$/name: trails/' "$root/skills/trail/SKILL.md" > "$src/skills/trail/SKILL.md"
msg=$(bash "$src/scripts/build-muse.sh" "$rout" 2>&1); c=$?
check "a source skill named unlike its folder fails the build" '[ "$c" -eq 1 ] && grep -qF "skills/trail/SKILL.md: frontmatter name '"'"'trails'"'"' differs from the folder name" <<< "$msg"' "exit $c [$msg]"
cp "$root/skills/trail/SKILL.md" "$src/skills/trail/SKILL.md"

mkdir -p "$sandbox/other" && printf 'x' > "$sandbox/other/file"
bash "$build" "$sandbox/other" >/dev/null 2>&1; c=$?
check "a directory the script did not build is refused, not wiped" '[ "$c" -ne 0 ] && [ -f "$sandbox/other/file" ]'

# a failed build changes nothing: the previous tree stays whole, no temp folder is left, and a rerun
# after the cause is gone succeeds
fbuild="$src/scripts/build-muse.sh"
fout="$sandbox/fbuilds/out"
bash "$fbuild" "$fout" >/dev/null 2>&1
cp -R "$fout" "$sandbox/fprev"
mkdir "$src/skills/zz-broken"
msg=$(bash "$fbuild" "$fout" 2>&1); c=$?
check "a build that fails says which skill and exits 1" '[ "$c" -eq 1 ] && printf "%s" "$msg" | grep -q "skills/zz-broken: no SKILL.md"' "exit $c [$msg]"
check "a failed build leaves the previous tree intact" 'diff -r "$sandbox/fprev" "$fout" >/dev/null' "$(diff -rq "$sandbox/fprev" "$fout" 2>&1 | head -3)"
check "a failed build leaves no temp folder beside the tree" '[ "$(ls -A "$sandbox/fbuilds")" = "out" ]' "$(ls -A "$sandbox/fbuilds")"
rmdir "$src/skills/zz-broken"
bash "$fbuild" "$fout" >/dev/null 2>&1; c=$?
check "a rerun after removing the cause succeeds" '[ "$c" -eq 0 ] && bash "$fbuild" --check "$fout" >/dev/null 2>&1' "exit $c"

# a stub muse: records each call, keeps an installed list in $HOME, answers validate, skills list and
# inspect from the tree it was given. STUB_MODE breaks one answer at a time
stub="$sandbox/stub-muse"
cat > "$stub" <<'SH'
#!/usr/bin/env python3
import json, os, shutil, sys
from pathlib import Path
mode = os.environ.get("STUB_MODE", "ok")
args = [a for a in sys.argv[1:] if a != "--json"]
home = Path(os.environ["HOME"])
data = Path(os.environ.get("XDG_DATA_HOME", home / ".local/share"))
with open(os.environ["STUB_LOG"], "a") as log:
    log.write(" ".join(args) + "\n")
state = data / "stub-plugins.json"
plugins = json.loads(state.read_text()) if state.is_file() else {}
def save(): state.parent.mkdir(parents=True, exist_ok=True); state.write_text(json.dumps(plugins))
def emit(o): print(json.dumps(o)); sys.exit(0)
def fm(text):
    out = {}
    for line in text.split("---", 2)[1].splitlines():
        if ":" in line: k, v = line.split(":", 1); out[k.strip()] = v.strip()
    return out
if args == ["--version"]:
    print("muse 0.0.0-stub"); sys.exit(0)
if args[:2] == ["plugins", "validate"]:
    emit({"valid": mode != "invalid", "diagnostics": [{"code": "x", "message": "bad manifest"}] if mode == "invalid" else []})
if args[:2] == ["skills", "validate"]:
    bad = mode == "skill-diag" and args[2].endswith("/reflect")
    emit({"diagnostics": [{"code": "x", "message": "bad skill", "severity": "warning"}] if bad else [], "files": []})
if args[:2] == ["plugins", "list"]:
    emit({"plugins": [{"plugin": {"id": k, "version": v["version"]}, "record": {"source": {"path": v["path"]}}} for k, v in plugins.items()]})
if args[:2] in (["plugins", "install"], ["plugins", "update"]):
    path = args[2] if args[1] == "install" else plugins[args[2]]["path"]
    man = json.loads((Path(path) / ".claude-plugin/plugin.json").read_text())
    plugins[man["name"]] = {"path": path, "version": man["version"], "approved": False}
    save(); emit({"installed": True})
if args[:2] == ["plugins", "remove"]:
    plugins.pop(args[2], None); save(); emit({"removed": args[2]})
if args[:2] == ["plugins", "approve"]:
    plugins[args[2]]["approved"] = True; save(); emit({"decision": "approve"})
if args[:2] == ["skills", "list"]:
    out = []
    for name, p in plugins.items():
        for d in sorted((Path(p["path"]) / "skills").iterdir()):
            if mode == "missing-skill" and d.name == "reflect":
                continue
            manual = fm((d / "SKILL.md").read_text()).get("disable-model-invocation") == "true"
            if mode == "implicit-reflect" and d.name == "reflect":
                manual = False
            out.append({"id": f"plugin:{name}:{d.name}", "activation": "user-invocable-only" if manual else "on"})
    emit({"diagnostics": [], "skills": out})
if args[:2] == ["plugins", "inspect"]:
    p = plugins[args[2]]; tree = Path(p["path"])
    seats = sorted(f.stem for f in (tree / "agents").glob("*.md"))
    status = "trusted_enabled" if p["approved"] and mode != "unapproved" else "review_needed"
    hooks = []
    if (tree / "hooks/hooks.json").is_file():
        hj = json.loads((tree / "hooks/hooks.json").read_text())
        hooks = [h for gs in hj["hooks"].values() for g in gs for h in g["hooks"]]
        if mode == "missing-hook":
            hooks = hooks[1:]
    if mode == "missing-seat":
        seats = seats[1:]
    emit({"agent_inventory": [{"candidate": {"scoped_definition_id": f"{args[2]}/{s}"}, "status": status} for s in seats],
          "plugin": {"capabilities": {"hooks": hooks}}})
sys.exit(1)
SH
chmod +x "$stub"
export STUB_LOG="$sandbox/stub.log"

msg=$(MUSE_BIN="$stub" bash "$build" --live-check "$out" 2>&1); c=$?
check "--live-check passes against the stub (with hooks)" '[ "$c" -eq 0 ] && grep -qF "live-check ok (muse 0.0.0-stub, with hooks, $want skills" <<< "$msg" && grep -qF "$seats seats enabled" <<< "$msg"' "exit $c [$msg]"
msg=$(MUSE_BIN="$stub" bash "$build" --live-check "$nh" 2>&1); c=$?
check "--live-check passes against the stub (hooks-free)" '[ "$c" -eq 0 ] && grep -qF "hooks-free" <<< "$msg" && grep -qF ", 0 hooks," <<< "$msg"' "exit $c [$msg]"
live_fails() { # <label> <mode> <text>
  msg=$(STUB_MODE=$2 MUSE_BIN="$stub" bash "$build" --live-check "$out" 2>&1); c=$?
  wanted=$3
  check "$1" '[ "$c" -eq 1 ] && grep -qF -- "$wanted" <<< "$msg" && ! grep -q Traceback <<< "$msg"' "exit $c [$msg]"
}
live_fails "--live-check fails on a plugins validate diagnostic" invalid "muse plugins validate:"
live_fails "--live-check fails on a skills validate warning" skill-diag "muse skills validate skills/reflect"
live_fails "--live-check fails when a skill is missing from the list" missing-skill "kru skills, expected $want"
live_fails "--live-check fails when a manual-only skill is listed as implicit" implicit-reflect "plugin:kru:reflect as 'on', expected 'user-invocable-only'"
live_fails "--live-check fails when the seats are not enabled after approve" unapproved "seats not enabled after approve"
live_fails "--live-check fails when muse registers fewer hooks than hooks.json carries" missing-hook "kru hooks, expected"
live_fails "--live-check fails when muse registers fewer seats than the tree carries" missing-seat "kru seats, expected $seats"
caller="$sandbox/caller-home"; mkdir -p "$caller"
MUSE_BIN="$stub" HOME="$caller" XDG_DATA_HOME="$caller/.local/share" bash "$build" --live-check "$out" >/dev/null 2>&1; c=$?
check "--live-check never touches the caller's home" '[ "$c" -eq 0 ] && grep -q "^plugins install" "$STUB_LOG" && [ ! -e "$caller/.local/share/stub-plugins.json" ]' "exit $c"
msg=$(MUSE_BIN=/nonexistent/muse bash "$build" --live-check "$out" 2>&1); c=$?
check "--live-check without muse exits 1 with a clear message" '[ "$c" -eq 1 ] && grep -qF "live-check requires" <<< "$msg"' "exit $c [$msg]"
msg=$(MUSE_BIN="$stub" bash "$build" --live-check "$sandbox/other" 2>&1); c=$?
check "--live-check refuses a directory this script did not build" '[ "$c" -eq 1 ] && grep -qF "is not a tree this script built" <<< "$msg"' "exit $c [$msg]"
msg=$(MUSE_BIN="$stub" bash "$build" --verify 2>&1); c=$?
check "--verify live-checks both trees when muse is found" '[ "$c" -eq 0 ] && grep -qF "with hooks" <<< "$msg" && grep -qF "hooks-free" <<< "$msg"' "exit $c [$msg]"
msg=$(MUSE_BIN=/nonexistent/muse bash "$build" --verify 2>&1); c=$?
check "--verify fails when MUSE_BIN is set to a missing binary" '[ "$c" -eq 1 ] && grep -qF "MUSE_BIN is set but not executable" <<< "$msg"' "exit $c [$msg]"
msg=$(env -u MUSE_BIN PATH=/usr/bin:/bin bash "$build" --verify 2>&1); c=$?
check "--verify without muse checks both trees and says what it skipped" '[ "$c" -eq 0 ] && [ "$(grep -c "^build-muse: ok" <<< "$msg")" = 2 ] && grep -qF "muse is not on PATH" <<< "$msg"' "exit $c [$msg]"

# the install, into a home of its own
home="$sandbox/muse-home"
plugin="$home/.local/share/kru-muse/plugin"
: > "$STUB_LOG"
msg=$(MUSE_BIN="$stub" bash "$build" --install "$home" 2>&1); c=$?
check "install builds the tree under the home and installs it at user scope" '[ "$c" -eq 0 ] && [ -f "$plugin/.claude-plugin/plugin.json" ] && grep -qx "plugins install $plugin --scope user" "$STUB_LOG"' "exit $c [$msg] $(cat "$STUB_LOG")"
check "install resolves the plugin root to the build path" 'grep -q "$plugin/references/routing.md" "$plugin/skills/lead/SKILL.md" && ! grep -rq "<plugin-root>" "$plugin/skills" "$plugin/agents"'
check "install names the approve command and does not run it" 'grep -qF "muse plugins approve kru" <<< "$msg" && ! grep -q "^plugins approve" "$STUB_LOG"' "$msg"
check "install keeps Muse inside that home" '[ -f "$home/.local/share/stub-plugins.json" ]'
check "an installed tree passes the check" 'bash "$build" --check "$plugin" >/dev/null 2>&1'
printf 'x' > "$plugin/.sentinel"
: > "$STUB_LOG"
msg=$(MUSE_BIN="$stub" bash "$build" --install "$home" 2>&1); c=$?
check "a second install at the same version writes nothing" '[ "$c" -eq 0 ] && [ -f "$plugin/.sentinel" ] && grep -q "is already installed" <<< "$msg" && grep -q -- "--force" <<< "$msg" && ! grep -qE "^plugins (install|update)" "$STUB_LOG"' "exit $c [$msg]"
msg=$(MUSE_BIN="$stub" bash "$build" --install "$home" --force 2>&1); c=$?
check "--force rebuilds and refreshes Muse's copy with update" '[ "$c" -eq 0 ] && [ ! -e "$plugin/.sentinel" ] && grep -qx "plugins update kru" "$STUB_LOG"' "exit $c [$msg]"
msg=$(MUSE_BIN="$stub" bash "$build" --install "$home" --no-hooks 2>&1); c=$?
check "--install --no-hooks rebuilds without hooks/" '[ "$c" -eq 0 ] && [ ! -e "$plugin/hooks" ] && grep -qx "hooks=0" "$plugin/.kru-muse-build" && grep -qF "hooks-free" <<< "$msg"' "exit $c [$msg]"
vsrc="$sandbox/vsrc"; cp -R "$src" "$vsrc"; printf '99.99.99\n' > "$vsrc/VERSION"
msg=$(MUSE_BIN="$stub" bash "$vsrc/scripts/build-muse.sh" --install "$home" 2>&1); c=$?
check "an install at a different version builds" '[ "$c" -eq 0 ] && grep -qx "version=99.99.99" "$plugin/.kru-muse-build"' "exit $c [$msg]"
other_home="$sandbox/other-home"
MUSE_BIN="$stub" HOME="$other_home" XDG_DATA_HOME="$other_home/.local/share" "$stub" plugins install "$out" >/dev/null 2>&1
msg=$(MUSE_BIN="$stub" bash "$build" --install "$other_home" 2>&1); c=$?
check "install refuses a kru plugin installed from somewhere else and names it" '[ "$c" -eq 1 ] && grep -qF "already installed in $other_home from $out" <<< "$msg" && grep -qF "muse plugins remove kru" <<< "$msg" && [ ! -e "$other_home/.local/share/kru-muse" ]' "exit $c [$msg]"
msg=$(MUSE_BIN=/nonexistent/muse bash "$build" --install "$sandbox/nomuse" 2>&1); c=$?
check "install without muse exits 1 and writes nothing" '[ "$c" -eq 1 ] && grep -qF "requires" <<< "$msg" && [ ! -e "$sandbox/nomuse" ]' "exit $c [$msg]"

# exit codes: 0 done, 1 failed, 64 usage
help=$(bash "$build" --help 2>"$sandbox/helperr"); c=$?
check "--help prints the usage to stdout and exits 0" '[ "$c" -eq 0 ] && printf "%s" "$help" | grep -q "^usage:" && [ ! -s "$sandbox/helperr" ]' "exit $c"
for bad in "--install --no-hooks-x" "--root --no-hooks $sandbox/t" "--root /opt/x --install $home" "--no-hooks --check $out" \
  "--no-hooks --live-check $out" "--no-hooks --verify" "--root /opt/x --check $out" "--force" "--force $sandbox/t" \
  "--live-check --nope" "--nope" ""; do
  bash "$build" $bad >/dev/null 2>&1; c=$?
  check "[$bad] exits 64" '[ "$c" -eq 64 ]' "exit $c"
done
check "no usage error created a tree" '[ ! -e "$sandbox/t" ]'
printf 'x' > "$sandbox/afile"
msg=$(bash "$build" "$sandbox/afile" 2>&1); c=$?
check "an output path that is a file exits 1 with one line, no traceback" '[ "$c" -eq 1 ] && ! printf "%s" "$msg" | grep -q Traceback && printf "%s" "$msg" | grep -qF "$sandbox/afile" && [ "$(printf "%s\n" "$msg" | wc -l | tr -d " ")" = 1 ] && [ "$(cat "$sandbox/afile")" = x ]' "exit $c [$msg]"
msg=$(bash "$build" --check "$sandbox/afile" 2>&1); c=$?
check "--check of a file exits 1 with no traceback" '[ "$c" -eq 1 ] && ! printf "%s" "$msg" | grep -q Traceback' "exit $c [$msg]"

printf '%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
