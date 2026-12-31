#!/bin/bash
# Path backticks: glued prose and missing paths must fail with named tokens reported.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
check="$here/check-skill-paths.sh"
sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT

mkdir -p "$sandbox/repo/scripts" "$sandbox/repo/agents" "$sandbox/repo/skills/real"
cp "$check" "$sandbox/repo/scripts/check-skill-paths.sh"
echo '# real' > "$sandbox/repo/skills/real/SKILL.md"
echo 'console.log("ok")' > "$sandbox/repo/scripts/real.mjs"
echo 'console.log("local")' > "$sandbox/repo/skills/real/local.mjs"

fixture="$sandbox/garbled-fixture.md"
cat > "$fixture" << 'EOF'
# fixture — must fail path check
- `skills/lead/SKILL.md the bundled phrase`
- `${CLAUDE_PLUGIN_ROOT}/references/design-spec.md extra words`
- `references/not-a-real-file.md`
- `skillsthe-vendored-tdd-skill/foo`
EOF

rc=0
out=$(CHECK_SKILL_PATHS_EXTRA="$fixture" bash "$sandbox/repo/scripts/check-skill-paths.sh" 2>&1) || rc=$?
if [ "$rc" -eq 0 ]; then
  echo "FAIL: garbled fixture should fail check"
  exit 1
fi
for needle in \
  'skills/lead/SKILL.md the bundled phrase' \
  '${CLAUDE_PLUGIN_ROOT}/references/design-spec.md extra words'
do
  echo "$out" | grep -qF "garbled path token \`$needle\`" || {
    echo "FAIL: expected garbled path token for: $needle"
    echo "$out"
    exit 1
  }
done
for needle in \
  'references/not-a-real-file.md' \
  'skillsthe-vendored-tdd-skill/foo'
do
  echo "$out" | grep -qF "missing path \`$needle\`" || {
    echo "FAIL: expected missing path for: $needle"
    echo "$out"
    exit 1
  }
done

# Seat files in agents/ are scanned: broken plugin, repo-script, and direct-script paths must fail,
# while existing paths, placeholders, and node_modules paths must not be reported.
cat > "$sandbox/repo/agents/seat.md" << 'EOF'
- `${CLAUDE_PLUGIN_ROOT}/skills/real/gone.md`
- `${CLAUDE_PLUGIN_ROOT}/skills/real/SKILL.md`
- `${CLAUDE_PLUGIN_ROOT}/skills/<name>/SKILL.md`
- `node scripts/missing.mjs`
- `node ./scripts/missing.mjs`
- `node ./missing-root.mjs`
- `./scripts/missing.mjs`
- `./scripts/missing.mjs --flag`
- `node scripts/real.mjs`
- `node node_modules/@master/icons/skills/master-icons/scripts/search.mjs "<words>"`
EOF
seat_rc=0
seat_out=$(env -u CHECK_SKILL_PATHS_EXTRA bash "$sandbox/repo/scripts/check-skill-paths.sh" 2>&1) || seat_rc=$?
[ "$seat_rc" -ne 0 ] || {
  echo "FAIL: agents/ seat file with broken paths should exit nonzero"
  echo "$seat_out"
  exit 1
}
for want in \
  'missing path `${CLAUDE_PLUGIN_ROOT}/skills/real/gone.md` (from agents/seat.md)' \
  'missing path `scripts/missing.mjs` in `node scripts/missing.mjs` (from agents/seat.md)' \
  'missing path `./scripts/missing.mjs` in `node ./scripts/missing.mjs` (from agents/seat.md)' \
  'missing path `./missing-root.mjs` in `node ./missing-root.mjs` (from agents/seat.md)' \
  'missing path `./scripts/missing.mjs` (from agents/seat.md)' \
  'missing path `./scripts/missing.mjs` in `./scripts/missing.mjs --flag` (from agents/seat.md)'
do
  echo "$seat_out" | grep -qF "$want" || {
    echo "FAIL: expected output to contain: $want"
    echo "$seat_out"
    exit 1
  }
done
for ok in 'skills/real/SKILL.md' 'skills/<name>/SKILL.md' 'scripts/real.mjs' 'node_modules/@master/icons'; do
  ! echo "$seat_out" | grep -qF "$ok" || {
    echo "FAIL: valid path was flagged but should pass: $ok"
    echo "$seat_out"
    exit 1
  }
done

# Clean repo with valid paths, node repo scripts (root and subdir-relative), and node_modules paths must exit 0.
cat > "$sandbox/repo/skills/real/SKILL.md" << 'EOF'
# real
- `node ./local.mjs`
EOF
cat > "$sandbox/repo/agents/seat.md" << 'EOF'
- `${CLAUDE_PLUGIN_ROOT}/skills/real/SKILL.md`
- `${CLAUDE_PLUGIN_ROOT}/skills/<name>/SKILL.md`
- `node scripts/real.mjs`
- `node ./scripts/real.mjs`
- `./scripts/real.mjs --flag`
- `node node_modules/@master/icons/skills/master-icons/scripts/search.mjs "<words>"`
- `node ./node_modules/@master/icons/skills/master-icons/scripts/search.mjs "<words>"`
- `node_modules/@master/icons/skills/master-icons/scripts/search.mjs`
- `./node_modules/@master/icons/skills/master-icons/scripts/search.mjs`
EOF
clean_rc=0
clean_out=$(env -u CHECK_SKILL_PATHS_EXTRA bash "$sandbox/repo/scripts/check-skill-paths.sh" 2>&1) || clean_rc=$?
[ "$clean_rc" -eq 0 ] && [ -z "$clean_out" ] || {
  echo "FAIL: clean sandbox should exit 0 with no output (rc=$clean_rc)"
  echo "$clean_out"
  exit 1
}
echo "check-skill-paths.test: PASS"
