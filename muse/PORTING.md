# The Muse build

`scripts/build-muse.sh` generates a Muse Code plugin from this tree. Nothing it writes is committed, so the build cannot fall behind the Claude Code plugin: both come from the same skills, seat files and hook scripts. `scripts/verify.sh` builds into temp dirs and checks the result on every run.

This file says what each part becomes, every rewrite rule, and what does not carry over. How to build and install it is in the root `README.md`. Muse ships as a binary with no published source, so each fact below comes from the installed CLI: its `--help` text, `muse schema`, `muse plugins validate` and `muse plugins inspect` output, and the tool calls and hook payloads of headless `muse exec` sessions with the plugin installed. They were read against Muse Code 1.5.0 and rechecked against 1.5.1.

```
scripts/build-muse.sh [--no-hooks] [--root <path>] <out-dir>  build the plugin tree
scripts/build-muse.sh --install <muse-home> [--no-hooks] [--force]
                                                              build into <muse-home>/.local/share/kru-muse/plugin
                                                              and install or update it with `muse plugins`
scripts/build-muse.sh --check <dir>                           the offline checks verify runs on a build
scripts/build-muse.sh --live-check <dir>                      validate a built tree with the muse CLI and
                                                              install it into a temp home
scripts/build-muse.sh --verify                                build standard and --no-hooks trees, check both (and
                                                              live-check when muse is on PATH or MUSE_BIN is set)
```

## Layout

Muse imports a Claude-compatible plugin as it is: `muse plugins validate` reports `manifest_family: claude` for a tree with `.claude-plugin/plugin.json`, and finds `skills/`, `agents/` and `hooks/hooks.json` in their default places. So the build keeps kru's layout and changes what is inside the files.

| kru path | Muse path | what changes |
|---|---|---|
| `.claude-plugin/plugin.json` | the same | Cut to `name`, `version` and `description`. Muse warns that `author`, `keywords`, `license` and `repository` are presentation-only and that `userConfig` is unsupported; every warning counts as a diagnostic in `--live-check`. |
| `skills/<name>/` | the same | See *Skills*. |
| `agents/<seat>.md` | the same, as an Agent Definition | See *Seats*. Kept under `--no-hooks` too: the seats are the team, not hook data. |
| `hooks/hooks.json` | generated (omitted under `--no-hooks`) | See *Hooks*. |
| `hooks/*.sh` (not `*.test.sh`) | the same | Byte for byte, except the one line in *Hook scripts*. |
| (new) `hooks/muse-adapter.sh` | `hooks/muse-adapter.sh` | The one reshaping layer between Muse's hook payloads and those scripts. |
| `references/`, `ROSTER.md`, `SOURCES.md`, `TRACKER.md`, `PREFERENCES.md`, `scripts/kru-store.sh`, `scripts/kru-merge-lines.sh`, `scripts/asset/`, `LICENSE`, `NOTICE`, `VERSION` | same paths | Skills and hooks point at them. `--check` fails when a plugin-root path that exists in the source is missing from the build. |
| `.claude/`, `brand/`, `evals/`, the other `scripts/`, tests | not shipped | They serve this repository, not an installed plugin. |

### Install and trust

`muse plugins install <path> --scope user` copies the tree into Muse's own cache (`<data>/muse/plugins/cache/local/kru/<hash>/package`) and records the source path. `muse plugins update kru` refreshes the copy from that path. `--install` reads `muse plugins list --json`: it installs when no `kru` is there, updates when `kru` came from its own build path, and refuses when `kru` came from another path. A marker in the build (`.kru-muse-build`) records the version, root and hook mode, so an install that matches writes nothing.

Muse imports kru as a third-party plugin (`provenance: foreign-import`). `muse plugins list` warns: "hooks and Agent Definitions require review before activation; skills are active without review while the plugin is enabled". After an install the 41 Agent Definitions are `review_needed`; `muse plugins approve kru` makes them `trusted_enabled`. An update that leaves the files unchanged keeps the approval, and one that changes them returns every definition to review.

Hooks get `MUSE_PLUGIN_ROOT`, `CLAUDE_PLUGIN_ROOT` and `PLUGIN_ROOT` set to the cache copy, plus `MUSE_PLUGIN_DATA_DIR` and `MUSE_PLUGIN_ID`. A skill or seat body the model reads has no such variable, so the build writes a path into it (*Rewrite rules*, plugin root).

## Skills

Every `skills/<name>/` is built. Files in a skill folder other than `SKILL.md` are copied, with the rules below applied to the Markdown ones. The frontmatter keeps `name`, `description`, `disable-model-invocation`, `user-invocable`, `license` and `metadata`; `allowed-tools` is dropped, because Muse records it as advisory and warns. `--check` fails when the folder name differs from the frontmatter `name` and when a skill's activation differs from its source.

A plugin skill is listed as `plugin:kru:<name>`, and the user runs it with `/skill plugin:kru:<name>`. The model loads one with the `read_skill` tool.

### Manual-only skills

Muse reads `disable-model-invocation: true` as it is: `muse skills list --source plugin --json` shows such a skill with `activation: "user-invocable-only"`, and every other kru skill with `activation: "on"`. So the 33 manual-only skills, `reflect` and `text-fix` among them, need no extra file. `--live-check` compares each skill's listed activation with its source.

Headless runs cannot invoke one by name. `muse exec` has no slash-command step: a prompt (argument or `--prompt-file`) that opens with `/skill plugin:kru:text-fix` reaches the model as text, and the model's `read_skill` call then fails with `disabled-skill: skill is disabled: plugin:kru:text-fix`. The route that works is a file read: the prompt tells the exec session, or one seat it starts with `subagent_spawn` (which `--trust-workspace` makes available), to read the built tree's `skills/<name>/SKILL.md` with `read_file` and follow it, reading each standard it points at from the same tree. The plugin is found in the user Muse home it was installed into; `muse exec` takes no plugin-dir flag. The root `README.md` gives the command.

### Rewrite rules

All of them live in the tables at the top of `scripts/build-muse.sh`, which `--check` reads too. A name added to the repo with no rule there fails `verify`.

| rule | in | out | why |
|---|---|---|---|
| plugin root | `${CLAUDE_PLUGIN_ROOT}` | the explicit `--root <path>`, or `<plugin-root>` with a one-line note after the frontmatter saying what it is | The variable is set for hook commands only, and Muse runs the cache copy, whose path changes with each update. |
| tool names, in backticks | `Agent` | `subagent_spawn` | The tool names a Muse session offers the model. |
| | `Bash` | `bash` | |
| | `Read` | `read_file` | |
| | `Edit`, `MultiEdit`, `NotebookEdit` | `edit_file` | |
| | `Write` | `write_file` | |
| | `Grep`, `Glob` | `search` | |
| | `WebFetch`, `WebSearch` | `web_fetch`, `web_search` | |
| | `Skill` | `read_skill` | |
| | `ToolSearch` | `tool_search` | |
| | `AskUserQuestion` | `request_user_input` | |
| | `SendMessage` | `subagent_send_message` | |
| | `TaskCreate`, `TaskUpdate`, `TaskList`, `TaskGet`, `TodoWrite` | `write_todos` | |
| | `TaskOutput`, `TaskStop` | `subagent_wait`, `subagent_cancel` | |
| | `Explore`, `Plan` | an explore subagent, a planning subagent | Muse ships no built-in exploring or planning agent; a general subagent (`subagent_spawn` with no `subagent_type`) does that work. |
| permission patterns | `Bash(...)`, `Read(...)` | unchanged | They are Claude Code settings syntax, quoted by the skills that explain them. |
| slash form | `/kru:<skill>` | `/skill plugin:kru:<skill>` | The form a Muse session runs a plugin skill in. |
| model ids and names | `claude-opus-…`, `Opus`, `fable`, … | the Muse tier of the family | See *Models*. |

Skills about other platforms use some of these words as their own vocabulary (`Agent` and `Workflow` are Cloudflare classes), and the update skill's Claude Code page names Claude Code's own tools, so the tool-name rules skip `workers-best-practices`, `agents-sdk`, `cloudflare`, `durable-objects`, `nextjs-on-cloudflare` and `skills/update/claude.md`. The rest of the rules still apply to them.

The rules are mechanical. A skill whose subject is Claude Code itself (`update`, `eval-review`, `sky`, `claude-code-delegation`) is rewritten by the same rules and can read oddly where it quotes Claude Code's own tools or models.

### Native Muse passages

`REWORDS` in `scripts/build-muse.sh` replaces the harness-specific passages in `ROSTER.md`, `SOURCES.md`, `skills/lead/SKILL.md`, `skills/lead/references/dispatch-brief.md`, `skills/lead/references/from-scratch.md`, `skills/setup/SKILL.md`, `skills/setup/references/grants.md` and `skills/reflect/SKILL.md` with Muse ones: Agent Definition dispatch (`subagent_spawn` with `subagent_type: "kru/<seat>"`, `subagent_wait`, `subagent_read_result`, `subagent_send_message`, `subagent_cancel`, and the `workflow` route below), the `write_todos` worklist, headless `muse exec` runs, `muse mcp list`/`add` and `muse plugins list` in setup, the `muse` CLI help as the lead's source for harness facts, and an explicit read of `.agents/rules/kru.md` (or legacy `.claude/CLAUDE.md`) and the repo's `AGENTS.md`/`CLAUDE.md` files in `lead`, since Muse loads none of them by itself. Every anchor must match during a build or the build fails, which catches an upstream edit before it ships Claude wording. `--check` confirms the Muse wording in `lead`, `reflect` and `setup`, and fails when a replaced passage or a `claude mcp`/`claude plugin` command is left.

## Seats

Each `agents/<seat>.md` stays a Markdown file with frontmatter, which Muse registers as the Agent Definition `kru/<seat>` (`scoped_definition_id` in `muse plugins inspect`).

| key | from |
|---|---|
| `name` | the seat's `name`, which must equal the file name |
| `description` | the seat's description, on one line |
| `model` | the Muse tier of the seat's model family; see *Models* |
| `effort`, `memory` | kept when the seat sets them |
| `tools` | each Claude Code tool mapped to Muse names, in order, each once: `Read` → `read_file`, `Grep` and `Glob` → `search`, `Bash` → `bash`, `Edit`, `MultiEdit` and `NotebookEdit` → `edit_file`, `Write` → `write_file`, `WebFetch` → `web_fetch`, `WebSearch` → `web_search`, `Skill` → `read_skill`, `TodoWrite` → `write_todos`, `ToolSearch` → `tool_search`, `AskUserQuestion` → `request_user_input`, `Agent` → `subagent_spawn`, `subagent_wait` and `subagent_read_result`. MCP tools (`mcp__<server>__<tool>`) pass as they are. |

The body is rewritten by the same rules as a skill. Not carried: `experimental`, which Muse warns about and ignores. A seat with no `tools:` line gets the session's tools, as on Claude Code.

Muse accepts any tool name in a seat's `tools:` line without a warning, and the seat then lacks that tool. So the build stops on a Claude Code tool with no mapping, and `--check` fails a built seat whose tools line names anything but a Muse tool or an MCP tool.

### Dispatch

`subagent_spawn` names the Agent Definition in `subagent_type`, the same field name as Claude Code's `Agent` tool, so that word is not rewritten; only the value form changes, from `kru:<seat>` to `kru/<seat>`. Its other arguments are `objective`, `task_name`, `role` and `command_id`, and its result carries the new `subagent_id`, which `subagent_wait` and `subagent_read_result` take.

Muse offers `subagent_spawn` only in a workspace it trusts. In an untrusted one it reports "Agent delegation: auto unavailable: workspace is untrusted", and the model starts a seat from a `workflow` script instead: `host.agent({ input, agentType: "kru/<seat>", label })`. Both routes load the Agent Definition; a `kru/test-writer` started either way ran on that seat's tier. The `lead` passage names both.

### Models

A seat's `model:` reaches Muse unchanged, so the seat carries the Muse id itself. The tier follows the Claude family: `opus` and `fable` become `muse-wonder-full-1.0`, `sonnet` and `haiku` become `muse-spark-1.3`. The build stops on a seat whose model has no tier.

`ROSTER.md`'s model section, from the *Model tiers* heading through the paragraph starting "Fable N is the premium tier" (any Fable version), is replaced by a table of which seat runs on which tier, generated from the seat files. The build fails, naming both anchors, when either anchor is missing, appears twice or comes out of order, or when a heading sits between them. Elsewhere in documents, a Claude model id, alias or display name becomes the Muse tier of its family. `--check` fails when a Claude model name appears anywhere in the build, scripts and hooks included.

## Hooks

Muse runs hooks of Claude Code's wire shape: a command reads the event as JSON on stdin and answers with an exit status and JSON on stdout, and exit status 2 with a reason on stderr blocks a `PreToolUse` call. The events it accepts in a plugin's `hooks/hooks.json` include `SessionStart`, `UserPromptSubmit`, `PreToolUse`, `PermissionRequest`, `PostToolUse`, `PostToolUseFailure`, `PreCompact`, `PostCompact`, `SubagentStart`, `SubagentStop`, `Notification`, `Stop` and `SessionEnd`.

Every hook command is `bash "${MUSE_PLUGIN_ROOT}/hooks/muse-adapter.sh" <Event> <hook> [args] "${MUSE_PLUGIN_ROOT}"`. The adapter reshapes the payload, runs `hooks/<hook>.sh` unchanged, and reshapes what comes back.

### What the adapter changes

On the way in:

| Muse sends | the script reads |
|---|---|
| a `subagent_spawn` call, `tool_input` with `subagent_type`, `objective`, `task_name` and `role` | `tool_input.subagent_type` with the `kru/` prefix taken off, `prompt` from `objective`, `description` from `task_name` (or `role`) |
| a `SubagentStop`, which names the child only by `subagent_id` | `agent_type` set to the seat that `subagent_spawn` started under that id, without `kru/`, and for a look-back brief `agent_transcript_path` to a shadow holding it; see *Seat map* |
| `read_file` with `path` | `Read` with `file_path` |
| `edit_file`, `apply_patch` | `Edit` |
| `write_file` | `Write` |
| `search` | `Grep` |
| `bash` | `Bash` |
| `read_skill` of `plugin:kru:<name>` | a `Skill` call for `kru:<name>`; for `record-read`, a `Read` of that skill's `SKILL.md` |
| a `bash` command that only reads a lead, designer, brainstorm or brief `SKILL.md` (`cat`, `head`, `tail`, `nl`, `bat`, `sed -n`), one path, bare or quoted. A `;`, `&&`, pipe, redirect, `$`, backtick, backslash or second argument anywhere means it is not a read. | for `require-lead` and `record-read` only, a `Read` of that file; the scripts still check the path is the plugin's own. Every other hook gets the `Bash` call. |
| `transcript_path: null` | a shadow transcript the adapter keeps; see below |

On the way out: an `updatedInput` from `check-handoff` gets `permissionDecision: "allow"` beside it, and the changed `prompt` goes back into `objective` on a copy of the call's original arguments, so `subagent_type`, `task_name` and `role` survive. The adapter also rewrites hook messages on stdout JSON (`additionalContext`, `systemMessage`, `reason`) and on stderr from Claude Code terms to Muse ones: `read_file`, `read_skill plugin:kru:<name>`, `/skill plugin:kru:<name>`, `subagent_spawn` with `subagent_type "kru/<seat>"`, `subagent_wait`, `bash`, `search`, `edit_file`, `write_file`. Exit status and every other JSON field pass through. The adapter fails open: no `jq`, an unknown hook or an unwritable store means the hook did nothing.

### Hook scripts

`check-handoff.sh` decides whether a seat can edit from its file's `tools:` line, looking for `Edit` or `Write`. In this build that line carries Muse names, so `HOOK_REWORDS` in `scripts/build-muse.sh` widens that one test to `Edit|Write|edit_file|write_file|apply_patch`. The anchor must match once or the build fails, and `--check` fails a built script without the change. Every other script is copied byte for byte.

### The mapping

| kru hook | Claude Code event and matcher | Muse event and matcher | status |
|---|---|---|---|
| `setup-nudge` | `SessionStart` `startup` | `SessionStart` `startup` | ported |
| `lead-first` | `SessionStart` `startup\|clear\|resume\|compact\|fork` | the same | ported |
| `store-sync start` | `SessionStart` | `SessionStart` | ported |
| `store-sync stop` | `Stop` | `Stop` | ported |
| `nudge-audit` | `Stop` | `Stop` | ported; its message names `subagent_spawn` and `subagent_wait` |
| `check-handoff` | `PreToolUse` `Agent` | `PreToolUse` `subagent_spawn` | ported, payload and output reshaped as above |
| `log-dispatch` | `PostToolUse` `Agent` | `PostToolUse` `subagent_spawn` | ported, payload reshaped as above |
| `log-return` | `SubagentStop` | `SubagentStop` | ported; the seat comes from the seat map |
| `require-lead` | `PreToolUse` `*` | `PreToolUse` `*` | ported; its transcript scan reads the shadow transcript |
| `brainstorm-guard` | `PreToolUse` `Write\|Edit\|NotebookEdit\|Bash` | `PreToolUse` `write_file\|edit_file\|apply_patch\|bash` | ported; its transcript scan reads the shadow transcript |
| (adapter) `record-prompt` | n/a | `UserPromptSubmit` | new; writes the shadow transcript |
| (adapter) `record-read` | n/a | `PostToolUse` `bash\|read_file\|read_skill` | new; writes the shadow transcript |
| `check-task-tools` | `SessionStart` `startup` | none | dropped: it warns that Claude Code's task tools are switched off, and Muse has no such switch (its worklist tool is `write_todos`) |

This table is `HOOKS` and `DROPPED_HOOKS` in `scripts/build-muse.sh`, and the build checks them against the source `hooks/hooks.json`: a hook added or removed upstream, or one moved to another event, matcher, argument or timeout, stops the build until one of the two lists follows it. A tool matcher is compared in Muse names (`HOOK_MATCHER_TOOLS`: `Agent` is `subagent_spawn`, `Edit` is `edit_file` and `apply_patch`, `NotebookEdit` has no counterpart), and a tool with no entry there stops the build too.

`readonly-bash.sh` is sourced by two of the scripts and is not a hook. The tests for the ported hooks are in `hooks/muse-adapter.test.sh`, one section each, run with payloads shaped like Muse's.

### The shadow transcript

`require-lead` and `brainstorm-guard` decide from the session's transcript: whether the lead contract was loaded, whether a brainstorm is locked. Muse sends `transcript_path: null`, so the adapter keeps the facts they read in a file of its own, `tmp/muse-transcripts/<session>.jsonl` under the kru home, and drops files older than seven days:

- `record-prompt`, on every `UserPromptSubmit`, appends the prompt as a user line. A `/skill plugin:kru:<skill>` of a skill the plugin ships also leaves the `<command-name>/kru:<skill></command-name>` tag a slash command would have, which is what the gates look for: `lead` and `designer` load the lead contract, `brainstorm` locks writes, and any other kru skill run is exempt from the lead gate while it is the latest prompt, as on Claude Code.
- `record-read`, on every `PostToolUse` for `bash`, `read_file` or `read_skill`, appends a `Read` line for a read of a kru skill file. It fires only after the call has run, so a read that any hook refused is never recorded.

The scripts then run unchanged on a transcript that has what they scan for. A skill loaded some other way is not seen, and the lead gate then fires once, as the first call of any unloaded session does; its message says what to load.

### Payloads

What a live session sent, beyond the Claude Code fields the scripts read:

- Hook commands get `MUSE_PLUGIN_ROOT`, `CLAUDE_PLUGIN_ROOT`, `PLUGIN_ROOT`, `MUSE_PLUGIN_DATA_DIR`, `CLAUDE_PLUGIN_DATA`, `PLUGIN_DATA`, `MUSE_PLUGIN_ID`, `MUSE_SESSION_ID` and `MUSE_THREAD_ID`, plus `HOME` and `PATH`. Variables exported in the shell that started `muse` were not passed.
- Every event carries `session_id`, `cwd`, `model`, `model_provider`, `permission_mode` and `turn_id`, with `transcript_path: null`. `SessionStart` has `source`, `UserPromptSubmit` has `prompt`, `Stop` has `last_assistant_message`.
- `PreToolUse` and `PostToolUse` carry `tool_name` as the Muse tool name (`bash`, `read_file`, `subagent_spawn`) and the call's own `tool_input`. A `PostToolUse` `tool_response` is the tool's result as a JSON string.
- `SubagentStart` and `SubagentStop` carry `subagent_id` and `child_session_id`, and `SubagentStop` adds `last_assistant_message` and `stop_hook_active`. Neither names the Agent Definition.
- A call made inside a `workflow` child carries `agent_id` and `agent_type: "workflow-subagent"`, whatever Agent Definition the child runs.
- Muse runs its own `goal-reminder` subagent at the end of a turn; it fires `SubagentStart` and `SubagentStop` with `subagent_id: "goal-reminder"` and calls `submit_reminder_decision`.

### Seat map

`log-return` needs to know which seat stopped. The adapter keeps `tmp/muse-transcripts/<session>.seats.jsonl` beside the shadow transcript: on each `subagent_spawn` `PostToolUse` it records the `subagent_id` from the result with the call's `subagent_type`, and on a `SubagentStop` with no `agent_type` it sets the one recorded for that `subagent_id`. An id it never recorded, such as `goal-reminder`, stays without one, and `log-return` lets it go.

`log-return` also tells a look-back from its brief: a seat whose brief asks for a `Look-back:` line owes that line, and the brief is the first user message of the seat's own transcript, which Muse does not send. So when a spawn's `objective` holds `Look-back:`, the adapter writes it as a one-line shadow, `<session>.<subagent_id>.brief.jsonl`, records its path in the map, and sets `agent_transcript_path` to it on that seat's `SubagentStop`. Any other spawn gets no shadow, since the brief's own mention of `Return pass:` would read as the seat's line.

### Not hooked

- **The `workflow` route.** A seat started from a `workflow` script is a `workflow` tool call whose seat sits inside the script text, so `check-handoff` and `log-dispatch` do not see it, and its `SubagentStop` has no recorded seat, so `log-return` lets it go. Rewriting a brief inside a script is not safe, so the build does not try. In a trusted workspace dispatch goes through `subagent_spawn` and every gate applies.
- **The `KRU_*` switches.** See *What does not carry over*.
- **`Stop` before a background child ends.** A `workflow` launch returns at once, so the session's `Stop` can fire while its child still runs.

## What does not carry over

- **Hook and seat trust.** Muse holds a third-party plugin's hooks and Agent Definitions for review; `muse plugins approve kru` after each install that changed the build. Skills need no review.
- **Plugin options.** The Claude plugin's settings screen (`KRU_STORE_REPO` and the four `KRU_NO_*` switches) has no counterpart, and exporting them does not help the hooks: `KRU_NO_AUDIT` and a test variable, both exported in the shell that started `muse`, did not reach a plugin hook, and the user setting `managed_hooks_env_vars` did not pass them either. So under Muse the hooks run with every switch off and no store repo, and `store-sync` keeps the store local. To turn a hook off, use `--no-hooks` or `muse plugins reject` on that hook.
- **The repo sheet.** `skills/setup` uses the cross-harness `.agents/` layout (`skills/setup/references/layout.md`). Because Muse does not load `.agents/rules/*.md` or `.claude/CLAUDE.md` by itself, `lead` reads them before planning and passes the relevant repo doc and skill paths in every subagent brief.
- **Skill text about Claude Code.** Rewritten mechanically; see *Rewrite rules*.

`--check` scans skills, references, the root documents, the seat files and the manifest for `CLAUDE_PLUGIN_ROOT`, `/kru:` commands and Claude Code tool names. `hooks/` and `scripts/` are programs run as they are, so they are not scanned for those; the model-name check covers the whole tree.

## How it was checked

`--live-check` (run by `--verify` when `muse` is on `PATH` or `MUSE_BIN` is set) runs `muse plugins validate` on the tree and `muse skills validate` on every skill and fails on any diagnostic, warnings included. It then installs the tree into a temp home, approves it, and reads back `muse skills list --source plugin` (127 `plugin:kru:*` skills, 33 of them `user-invocable-only`) and `muse plugins inspect kru` (41 `kru/<seat>` Agent Definitions, all `trusted_enabled`, and the expected hook count). Both standard and `--no-hooks` builds pass with zero diagnostics.

Dispatch and the hook payloads above were read from headless `muse exec --json` sessions with a hooks-free build and a hook that records each payload, once in an untrusted workspace (the `workflow` route) and once with `--trust-workspace` (`subagent_spawn`, `subagent_wait`, `subagent_read_result`). In both, a `kru/test-writer` seat started on its tier and answered.

The manual-only route in *Manual-only skills* was checked the same way on Muse 1.5.1, in a trusted workspace with the plugin installed in the user home. Two runs that opened with `/skill plugin:kru:text-fix`, one as the prompt argument and one by `--prompt-file`, both stopped at `disabled-skill: skill is disabled: plugin:kru:text-fix` and ran no pass. Runs whose prompt named a built tree's `skills/text-fix/SKILL.md` for `read_file` completed the pass read-only over the worktree's diff and reported its files, passes and verdict. Another had the exec session dispatch `kru/toolchain-engineer` with an objective naming the same file; the seat ran the pass and the session quoted its verdict. Neither passing run edited a file, as instructed.

A third session ran the standard build in a trusted workspace and started `kru/toolchain-engineer` with `subagent_spawn`. What it showed:

- Muse ran the seat with the brief `check-handoff` returned: the call's `PostToolUse` carried the objective with the learnings line added.
- `log-dispatch` wrote the ledger.
- `log-return`, through the seat map, held the seat's first stop, which had no return-pass line. The seat went on and stopped again with `stop_hook_active: true` and a `Return pass:` line.
- `nudge-audit` held the session's stop. The model then started `kru/dispatch-auditor`, which audited one dispatch, and its stop removed the ledger.
