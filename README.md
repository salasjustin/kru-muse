<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/kru-header-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="brand/kru-header-light.svg">
  <img alt="kru" src="brand/kru-header-light.svg">
</picture>

*(said “crew”)*

**kru for Muse Code.** Your engineering department, as a Muse plugin: kru's skills, its specialist seats as Agent Definitions, and its hooks.

This repo tracks [kru](https://github.com/ap-justin/kru), the Claude Code plugin, as its `upstream` remote. Nothing is ported by hand: `scripts/build-muse.sh` generates the Muse plugin from kru's own files, so a merge from upstream plus a rebuild brings in every new skill and seat.

## Install

You need bash, Python 3.11 or later, `jq`, and the `muse` CLI signed in.

```bash
git clone https://github.com/salasjustin/kru-muse && cd kru-muse
bash scripts/build-muse.sh --install "$HOME"
muse plugins approve kru
```

`--install <muse-home>` builds the plugin into `<muse-home>/.local/share/kru-muse/plugin` and runs `muse plugins install <that path> --scope user` with `HOME` and the XDG folders pointed at `<muse-home>`. Muse copies the plugin into its own cache, so the build folder is only the source for later updates. Run the install again and it updates the same plugin in place; it writes nothing when the installed version and hook mode already match (`--force` rebuilds anyway). It refuses to replace a `kru` plugin that was installed from another path.

Muse imports kru as a third-party plugin: its skills are active as soon as the plugin is enabled, but its seats and hooks wait for review. `muse plugins approve kru` trusts them. A later install that changes the build returns them to review, so approve again after each one. `muse plugins inspect kru` shows what is waiting.

Other commands:

```bash
bash scripts/build-muse.sh /tmp/kru-muse                          # build the plugin tree without installing
bash scripts/build-muse.sh --no-hooks --root /path /tmp/kru-muse  # hooks-free bundle with a resolved plugin root
bash scripts/build-muse.sh --install "$HOME" --no-hooks           # install without hooks
bash scripts/build-muse.sh --check /tmp/kru-muse                  # offline checks verify runs on a build
bash scripts/build-muse.sh --live-check /tmp/kru-muse             # validate it with the muse CLI and install it into a temp home
bash scripts/verify.sh                                            # every check, standard and hooks-free builds included
```

`--live-check` and `--verify` use `muse` from `PATH`, or the binary `MUSE_BIN` names. Without either, `--verify` runs the offline checks and says it skipped the Muse ones.

## Use

- **127 skills**, run as `/skill plugin:kru:<name>`. Start with `/skill plugin:kru:lead`, which scopes the work and routes it to the right seat. The model can also load a skill itself with `read_skill`, except the 33 skills kru keeps manual-only (`reflect` and `text-fix` among them): Muse lists those as user-invocable only, so they run only when you call them by name.
- **41 seats** as Agent Definitions named `kru/<seat>`, started with `subagent_spawn` and its `subagent_type` (`kru/test-writer`, `kru/code-reviewer`, …) and collected with `subagent_wait` and `subagent_read_result`. Each seat keeps its tool list, mapped to Muse tool names, and its effort. Muse offers `subagent_spawn` only in a trusted workspace; in an untrusted one the model starts seats from a `workflow` script, which the hooks do not see (`muse/PORTING.md`, *Not hooked*).
- **kru's hooks** (optional via `--no-hooks`): the lead gate, the handoff check, the brainstorm lock, the dispatch log and the store sync, run through one adapter (`hooks/muse-adapter.sh`) that keeps the rules identical to kru and rewrites hook messages into Muse tool names and `/skill plugin:kru:` commands.

### Headless passes

The manual-only skills (`reflect`, `text-fix`, and the other 31) also run headlessly, but not by name: `muse exec` treats a prompt that opens with `/skill plugin:kru:<name>` as plain text, and loading one with `read_skill` fails with `disabled-skill: skill is disabled: plugin:kru:<name>`. The working route hands the session the built skill file to read and follow. The plugin must already be installed in the user Muse home (see *Install*); there is no `--plugin-dir` flag to add.

```bash
bash scripts/build-muse.sh /tmp/kru-muse   # any built tree; an installed tree works too
cat > /tmp/pass-prompt.txt <<'EOF'
Read /tmp/kru-muse/skills/text-fix/SKILL.md with read_file and follow it over
the diff in this worktree. Where it points at a standard under its plugin
root, read the matching file under /tmp/kru-muse/. Report the files covered,
each finding, and what you changed.
EOF
muse exec --workspace <worktree> --trust-workspace --prompt-file /tmp/pass-prompt.txt
```

`--trust-workspace` also lets the headless session start seats itself, so the prompt can instead name one seat to run the pass: dispatch it with `subagent_spawn` (`subagent_type: "kru/<seat>"`), with an objective that tells it to read the same built `SKILL.md` with `read_file`, then collect it with `subagent_wait` and `subagent_read_result`. Both forms were run read-only over a real diff on Muse 1.5.1; `muse/PORTING.md` records what each showed.

## Models

Each seat is pinned to a Muse model tier in its `model:` line: the judgment and building seats run on `muse-wonder-full-1.0`, the bounded review, test and checklist seats on `muse-spark-1.3`. `ROSTER.md` in the build lists which seat runs on which. No Claude model ID is written into the build. See `muse/PORTING.md`, *Models*.

## What is missing

- kru's plugin settings screen has no counterpart, and Muse does not pass exported `KRU_*` variables to plugin hooks, so the hooks run with every switch off and no store repo. Use `--no-hooks` (or `muse plugins reject` on one hook) to turn hooks off.
- The task-tools check has no Muse counterpart and is not built.
- `skills/setup` writes the repo sheet to `.agents/rules/kru.md` and repo skills to `.agents/skills/`. Muse does not load `.agents/rules/kru.md` by itself, so `lead` reads it before planning and passes the relevant repo doc and skill paths to every seat it starts.

## Keeping up with kru

An hourly workflow (`.github/workflows/sync-upstream.yml`) keeps the fork current. It fetches kru's `main` and, if there is anything new, merges it, runs `scripts/verify.sh`, and pushes the merge to `main`. When the merge conflicts or verify fails, it pushes nothing, opens an issue titled `Upstream sync blocked` (or comments on the open one) with the upstream sha, the failed step and the last 80 lines of its output, and fails the run. The next successful sync closes that issue. To sync at once, run *sync-upstream* from the Actions tab.

To update a Muse install by hand, run the commands below.

```bash
git fetch upstream && git merge upstream/main
bash scripts/verify.sh && bash scripts/build-muse.sh --install "$HOME" && muse plugins approve kru
```

Of kru's own files, only this README and one line of `scripts/verify.sh` (the Muse build step) differ. `.gitattributes` keeps the README on merges; turn that on once per clone with `git config merge.ours.driver true`. Everything Muse-specific lives in `muse/`, `scripts/build-muse*.sh` and `hooks/muse-adapter*`, which upstream never touches.

`muse/PORTING.md` has the full layout, every rewrite rule, the hook mapping and how each was checked against the Muse CLI.

## License

Same as kru: see `LICENSE` and `NOTICE`.
