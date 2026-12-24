#!/bin/bash
# Claude Code replaces a one-digit $N in a skill body with argument N of the call, counted from 0,
# so `between $5 and $50,000` loses its $5 when the call has six words or more. A filled $N also
# stops it adding the ARGUMENTS: line, so the skill never sees the whole request.
# Left as written: $10, $1M, $1.50, $1,000, US$5, and \$5 with an odd number of backslashes (2.1.347+).
# $ARGUMENTS[0] is how a skill asks for an argument on purpose, so it passes.
# SKILL_ARGS_ROOT points at a directory holding skills/*/SKILL.md (tests use a fixture).
set -u
root=${SKILL_ARGS_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}
cd "$root" || exit 2
files=(skills/*/SKILL.md)
if [ ! -f "${files[0]}" ]; then
  echo "no skills found: nothing matches $root/skills/*/SKILL.md (check SKILL_ARGS_ROOT)"
  exit 1
fi
# frontmatter is skipped: Claude Code fills only the body
awk '
FNR == 1 { fm = /^---\r?$/; if (fm) next }
fm { if (/^---\r?$/) fm = 0; next }
{
  rest = $0
  while (match(rest, /\\*\$[0-9]/)) {
    slashes = RLENGTH - 2
    token = substr(rest, RSTART + slashes, 2)
    before = substr(rest, 1, RSTART - 1)
    rest = substr(rest, RSTART + RLENGTH)
    if (slashes % 2 || rest ~ /^([0-9A-Za-z_]|\.[0-9]|,[0-9][0-9][0-9])/) continue
    if (!slashes && before ~ /(^|[^0-9A-Za-z_\/-])[A-Z][A-Z]?$/) continue
    printf "%s:%d: %s is replaced by a call argument\n", FILENAME, FNR, token
    bad = 1
  }
}
END {
  if (bad) print "for a price, use another figure ($10); to keep the text as is, write \\$5 (other harnesses show the backslash); for argument N, write $ARGUMENTS[N]"
  exit bad
}' "${files[@]}"
