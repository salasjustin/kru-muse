# Testing

## Verify before shipping

`bash scripts/verify.sh` is the gate CI runs on every push to `main` and on a manual run for a pull request branch (`gh workflow run verify.yml --ref <branch>`): bash syntax, the roster audit (`scripts/audit.sh`), every test below, JSON/YAML and frontmatter parsing, and version agreement. Run it before every commit.

## The unit tests

The hooks, the store resolver and `scripts/sync-bot-skills.sh` are the tested code. Each `<name>.sh` has a `<name>.test.sh` beside it: a plain bash table test. `scripts/verify.sh` runs every `scripts/*.test.sh`, and CI runs `verify.sh`.

```sh
for t in hooks/*.test.sh scripts/*.test.sh; do bash "$t" || break; done
```

## Writing one

Copy the closest existing `*.test.sh`. They share one shape:

- **Sandboxed `HOME`** from `mktemp -d`, removed by an `EXIT` trap. Hooks write under the cross-project root, and a test that reaches the real one pollutes the audit ledger and refusal log. On macOS resolve it with `pwd -P` — `mktemp` hands back `/var/…` where git and `pwd` say `/private/var/…`, and the two never compare equal.
- **Hook stdin built with `jq -nc`**, in the shape the harness sends (`session_id`, `tool_name`, `tool_input`, `transcript_path`).
- **Every run under `env -u`** for the `KRU_*` kill switches, the `KRU_*` store roots and `CLAUDE_PLUGIN_ROOT`, so neither a switch nor a root set in the parent shell turns a refusal case green or sends a write outside the sandbox.
- **The plugin root passed as `$1`**: the repo root, so the hooks find the real `agents/` and `skills/`.
- **A fresh `session_id` per case** for any hook that writes a once-per-session mark (`require-lead.sh`, `nudge-audit.sh`), or one case's mark lets the next through.
- **A transcript fixture is jsonl written with `jq -c`**, matching what the hook greps for.

## sync-bot-skills

`scripts/sync-bot-skills.sh` runs from the Claude Code `/release` command against a library only this user writes to. It assumes no concurrent writer. A process that already has write access to the library can change those files on its own; the script does not try to win a race against one. An exclusive `flock` on `<library>/.sync.lock` keeps two syncs from overlapping. If that lock is held, the script exits non-zero and writes nothing.

## Mutation check

A new case proves nothing until it has gone red. Copy the hook and its test to a scratch dir, symlink `agents/` and `skills/` beside them, break the branch the case covers, run the copy, then delete it. Never edit the real hook to check.
