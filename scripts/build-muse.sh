#!/bin/bash
# builds the Muse Code plugin from this tree, generated each time and never committed.
#   build-muse.sh <out-dir>                 the plugin tree: manifest, skills, seats, hooks
#   build-muse.sh --no-hooks <out-dir>      same tree without hooks/ (for hooks-free staging)
#   build-muse.sh --root <path> <out-dir>   resolve <plugin-root> directly to <path> instead of leaving it symbolic
#   build-muse.sh --install <muse-home>     build into <muse-home>/.local/share/kru-muse/plugin and install it
#                                           there with `muse plugins install --scope user` (HOME and the XDG
#                                           folders point at <muse-home>). accepts --no-hooks and --force; an
#                                           install matching this version and hook mode writes nothing
#   build-muse.sh --check <dir>             scan a built tree: manifest, skill names, seats (Muse model tiers,
#                                           Muse tool names), hooks (unless built with --no-hooks), leftover
#                                           Claude Code names, plugin-root paths
#   build-muse.sh --live-check <dir>        validate a built tree with the installed Muse CLI, install it in a
#                                           temp home and read back its skills, seats and hooks
#   build-muse.sh --verify                  build standard and --no-hooks trees into temp dirs, check both (and
#                                           run --live-check when `muse` is on PATH or MUSE_BIN is set), remove
#   build-muse.sh --help                    this text, on stdout
# exit: 0 done · 1 failed: a broken source tree, an output path it won't replace, --check or
# --live-check problems, a missing or old python3 · 64 bad flags or arguments.
# needs bash and python3 3.11+. the same input builds the same bytes. a build goes into a temp sibling
# and moves into place whole, so a failed run leaves the previous tree as it was and a rerun replaces
# the tree it made and nothing else. every mapping is explained in muse/PORTING.md.
set -u
repo=$(cd "$(dirname "$0")/.." && pwd)
python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))' 2>/dev/null || {
  echo "build-muse: needs python3 3.11 or newer; found: $(python3 --version 2>&1 || echo none)" >&2
  exit 1
}
KRU_REPO=$repo exec python3 - "$@" <<'PY'
import json, os, re, shutil, subprocess, sys, tempfile
from pathlib import Path

REPO = Path(os.environ["KRU_REPO"])
MARKER = ".kru-muse-build"           # a tree this script made; the only kind it replaces
PLUGIN = "kru"                       # the plugin id Muse lists it under; skills are plugin:kru:<name>
ROOT_TOKEN = "<plugin-root>"         # stands for the plugin directory until an install knows it

# ---------------------------------------------------------------------------------------------
# the rewrite rules: every Claude Code name that becomes a Muse one, in one place. the build
# applies them and --check reads the same tables, so a name added to the repo with no rule here
# fails verify instead of shipping.
# ---------------------------------------------------------------------------------------------

# Muse model tiers by Claude family. a seat's `model:` passes through Muse unchanged, so the seat
# file carries the Muse id itself
MUSE_MODELS = {
    "opus": "muse-wonder-full-1.0",
    "fable": "muse-wonder-full-1.0",
    "sonnet": "muse-spark-1.3",
    "haiku": "muse-spark-1.3",
}
# the tool names a Muse session offers the model. a seat's tools line may name these, or an MCP
# tool as mcp__<server>__<tool>; Muse accepts any other name without a word and the seat then
# lacks the tool, so --check refuses it
MUSE_TOOLS = {
    "bash", "read_file", "edit_file", "write_file", "apply_patch", "search", "web_search", "web_fetch",
    "read_skill", "tool_search", "write_todos", "update_plan", "request_user_input",
    "subagent_spawn", "subagent_wait", "subagent_read_result", "subagent_send_message",
    "subagent_status", "subagent_cancel",
}
MCP_TOOL = re.compile(r"mcp__[A-Za-z0-9_-]+__[A-Za-z0-9_-]+")
# a seat's Claude Code tools line, name by name. a name that maps to nothing stops the build
SEAT_TOOLS = {
    "Read": ["read_file"],
    "Grep": ["search"],
    "Glob": ["search"],
    "Bash": ["bash"],
    "Edit": ["edit_file"],
    "MultiEdit": ["edit_file"],
    "NotebookEdit": ["edit_file"],
    "Write": ["write_file"],
    "WebFetch": ["web_fetch"],
    "WebSearch": ["web_search"],
    "Skill": ["read_skill"],
    "TodoWrite": ["write_todos"],
    "ToolSearch": ["tool_search"],
    "AskUserQuestion": ["request_user_input"],
    "Agent": ["subagent_spawn", "subagent_wait", "subagent_read_result"],
}
# a backticked tool name, as the model sees it in a skill or seat prompt
TOOL_NAMES = {
    "Agent": "`subagent_spawn`",
    "Bash": "`bash`",
    "Edit": "`edit_file`",
    "MultiEdit": "`edit_file`",
    "NotebookEdit": "`edit_file`",
    "Write": "`write_file`",
    "Read": "`read_file`",
    "Grep": "`search`",
    "Glob": "`search`",
    "WebFetch": "`web_fetch`",
    "WebSearch": "`web_search`",
    "Skill": "`read_skill`",
    "ToolSearch": "`tool_search`",
    "AskUserQuestion": "`request_user_input`",
    "SendMessage": "`subagent_send_message`",
    "TaskCreate": "`write_todos`",
    "TaskUpdate": "`write_todos`",
    "TaskList": "`write_todos`",
    "TaskGet": "`write_todos`",
    "TodoWrite": "`write_todos`",
    "TaskOutput": "`subagent_wait`",
    "TaskStop": "`subagent_cancel`",
    # Muse ships no built-in exploring or planning agent: a general subagent does that work
    "Explore": "an explore subagent",
    "Plan": "a planning subagent",
}
# --check fails when one of these is left behind, backticked, in a document the model reads
CLAUDE_ONLY = set(TOOL_NAMES) | {"Task"}
# skills about other platforms use these words as their own vocabulary (Cloudflare's `Agent` and
# `Workflow` classes), and the update skill's Claude Code page names Claude Code's own tools, so the
# tool-name rules skip them
OWN_VOCABULARY = ("skills/workers-best-practices/", "skills/agents-sdk/", "skills/cloudflare/",
                  "skills/durable-objects/", "skills/nextjs-on-cloudflare/", "skills/update/claude.md")
# Muse runs a plugin skill as /skill plugin:<plugin>:<name>
SLASH_SKILL = (re.compile(r"(?<![\w/.:$-])/kru:([a-z][a-z0-9-]*)"), r"/skill plugin:kru:\1")
# an article the Explore and Plan wording doubles up ("your own an explore subagent")
DOUBLE_ARTICLE = re.compile(r"\b(No|no|own|the|The|your|a|an) an? (explore|planning) subagent")
# targeted Muse-native rewords. every pair must match in its source file or the build stops, so an
# upstream edit that moves a passage is caught during sync instead of shipping Claude wording.
REWORDS = {
    "ROSTER.md": [
        ("It delegates to the specialists below and to built-in agents (`Explore`, `Plan`) and skills (the built-in code-review skill),",
         "It delegates to the specialists below, which Muse runs as Agent Definitions (`kru/<seat>`), and to general subagents (`subagent_spawn` with no `subagent_type`) for exploring and planning,"),
        ("Built-ins: `Explore` (codebase mapping), `Plan` (architecture).",
         "Built-ins: none. A general subagent (`subagent_spawn` with no `subagent_type`) maps the codebase or drafts the architecture."),
    ],
    "skills/lead/SKILL.md": [
        ("The lead never runs the bundled Claude Code `design` skill (designer loads), mockups, or a design step.",
         "The lead never runs mockups or a design step (designer loads)."),
        ("It binds you too, and your stack is Claude Code itself. Subagent dispatch and context isolation,\nworktrees, model selection, skill invocation, parallel tool calls",
         "It binds you too, and your stack is Muse Code itself. Agent Definition dispatch (`subagent_spawn`\nwith `subagent_type: \"kru/<seat>\"`, `subagent_wait`, `subagent_read_result`, `subagent_send_message`,\n`subagent_status`, `subagent_cancel`), the worklist (`write_todos`), `read_file`, `edit_file`,\n`write_file`, `bash`, `search`, `request_user_input`, Muse model tiers, and\n`/skill plugin:kru:<skill>` invocation"),
        ("Keep a running worklist in the task tools (`TaskCreate` ·\n`TaskUpdate`, or `TodoWrite` where those are off).",
         "Keep a running worklist with `write_todos`. Dispatch a seat with `subagent_spawn` and its\n`subagent_type` (`kru/<seat>`), collect it with `subagent_wait` and `subagent_read_result`, steer a\nrunning one with `subagent_send_message`, and stop one with `subagent_cancel`. In a workspace Muse\ndoes not trust, `subagent_spawn` is off: start the seat from a `workflow` script with\n`host.agent({ input, agentType: \"kru/<seat>\" })` instead."),
        ("A repo that has run **`skills/setup/SKILL.md`** carries its **answers** in `.agents/rules/kru.md` (imported by `.claude/CLAUDE.md` and pointed to from `AGENTS.md`; older repos carry them directly in `.claude/CLAUDE.md`) — already in your context before you loaded this skill, written in the repo's own voice and stamped with the plugin version they came from.",
         "A repo that has run **`skills/setup/SKILL.md`** carries its **answers** in `.agents/rules/kru.md` (pointed to from `AGENTS.md`; older repos carry them in `.claude/CLAUDE.md`), written in the repo's own voice and stamped with the plugin version they came from. Muse does not load that file by itself: before planning, editing, or dispatching, read it, the root `AGENTS.md` and `CLAUDE.md` (if present) and the nearest nested ones in any touched app or package, and pass the relevant repo doc and skill paths in every subagent brief."),
    ],
    "skills/lead/references/dispatch-brief.md": [
        ("A rule restated from a file the seat already loads — its prompt's shared blocks, a CLAUDE.md, a skill it carries — is that paraphrase: cut it and leave the pointer.",
         "A rule restated from a file the seat loads or a doc path the brief points at — its prompt's shared blocks, a repo doc or skill path, a skill it carries — is that paraphrase: cut it and leave the pointer."),
        ("every rule an always-loaded CLAUDE.md carries — the working repo's, or the user's own `~/.claude/CLAUDE.md`: its machine budget, its comment standard, its dependency policy, whatever it states). Point at it or say nothing — and a CLAUDE.md section, repo or user, loads into every seat on its own, so there saying nothing is the whole move.",
         "every rule a repo instruction file carries — `.agents/rules/kru.md` (or legacy `.claude/CLAUDE.md`), root/nested `AGENTS.md`/`CLAUDE.md`, or user-level rules: its machine budget, its comment standard, its dependency policy, whatever it states). Point at the file path — a seat does not load `.agents/rules/kru.md` or `.claude/CLAUDE.md` by itself, so pass the relevant repo doc and skill paths in every brief instead of leaving them implicit or paraphrasing their text."),
    ],
    "skills/setup/SKILL.md": [
        ("A seat's source chain names an MCP server or a plugin, and both are enabled **per project** — so a repo\nthat never enabled one leaves that seat holding the tool names and none of the tools. Run\n`claude mcp list` and `claude plugin list`, diff against what the step-1 seats reach for\n(**`${CLAUDE_PLUGIN_ROOT}/SOURCES.md`**), and wire the gap.\n\n**Scope is the server's blast radius, not habit.** A server encoding a fact about *this* project —\nSentry, Stripe, an auth provider, a queue — is project-scoped: `claude mcp add --scope local`, and\n`claude plugin enable --scope project` (`--scope local` in a shared repo, so it stays out of the\ncommit). The cache is one shared copy, so a per-project entry costs a line of JSON rather than disk.\nUser scope is for a server genuinely reached from every engagement, and that set stays small — today\n`kru`, `context7`, `typescript-lsp`, `chrome-devtools`. **Count the footprint before promoting one**:\na config byte-identical across twenty repos is the duplication the project rule prevents, not an\ninstance of it, and a server sitting in one repo's list out of twenty is a project fact wearing a\nuser-scope coat.\n\n**The lead's board is user-scoped too.** The task tools it tracks work in ship off on newer models,\nand their one switch is `CLAUDE_CODE_ENABLE_TODO_TOOLS=1` in `~/.claude/settings.json` → `env`. Check\n`env`; unset, hand the user the line `${CLAUDE_PLUGIN_ROOT}/hooks/check-task-tools.sh` prints — it\nlands on their next restart.",
         "A seat's source chain names an MCP server or a plugin, so a workspace that never wired one leaves\nthat seat holding the tool names and none of the tools. Run `muse mcp list` and `muse plugins list`,\ndiff against what the step-1 seats reach for (**`${CLAUDE_PLUGIN_ROOT}/SOURCES.md`**), and wire the\ngap with `muse mcp add` in user or workspace config — never commit plugins or local settings into\nthe repo.\n\n**Scope is the server's blast radius, not habit.** Keep a server encoding a fact about *this*\nproject (Sentry, Stripe, an auth provider, a queue) in the workspace config for that project, and\nkeep user-level servers to the small set reached from every engagement — today `context7`,\n`typescript-lsp`, `chrome-devtools`. **Count the footprint before promoting one**: a config\nbyte-identical across twenty repos is the duplication the project rule prevents, and a server\nsitting in one repo's list out of twenty is a project fact."),
    ],
    "skills/setup/references/grants.md": [
        ("either the plugin's *Store repo* option\n(`claude plugin configure kru`) or `~/.claude/settings.json` → `env` carries it, so both ends sync\none store. Check both. Unset in both and the user runs cloud sessions: offer it. On a yes, add\n`\"KRU_STORE_REPO\": \"<owner>/<store-repo>\"` to that `env`",
         "the `KRU_STORE_REPO` environment variable in your shell or runtime config carries it, so both ends sync\none store. If `KRU_STORE_REPO` is unset and the user runs cloud sessions: offer it. On a yes, export\n`KRU_STORE_REPO=\"<owner>/<store-repo>\"` in your shell or runtime config"),
        ("a `CLAUDE.md` line would be the cache bar",
         "a sheet line would be the cache bar"),
    ],
    "skills/reflect/SKILL.md": [
        ("4. **Dispatch in waves, parallel inside a wave.** Every seat in a wave goes out in a single message; the next wave waits.",
         "4. **Dispatch in waves, parallel inside a wave.** Spawn every seat in a wave in one turn with `subagent_spawn` (`subagent_type: \"kru/<seat>\"`), collect each return with `subagent_wait` and `subagent_read_result` (use `subagent_send_message` if a seat omits its `Look-back:` line); the next wave waits."),
        ("This binds however reflect is invoked, `claude -p` included: a headless caller has no record but the last message, and reads `.result` from it.",
         "This binds however reflect is invoked, headless `muse exec` runs included: a non-interactive caller has no record but the final message."),
    ],
    "skills/lead/references/from-scratch.md": [
        ("Then spawn **`Plan`** (built-in) for the architecture",
         "Then spawn a planning subagent (`subagent_spawn`, no `subagent_type`) for the architecture"),
    ],
    "SOURCES.md": [
        ("| **Orchestration / harness mechanics** (the `lead` skill's own stack: subagent dispatch + context isolation, worktrees, the task tools (`TaskCreate` · `TodoWrite`), `SendMessage`/resume semantics, model tiers, plugin-root resolution, skill invocation, parallel tool calls, hooks/permissions) → **`lead`** | **`claude-code-guide`** (built-in agent) → the **Claude Code + Agent SDK docs** (`code.claude.com/docs`; hooks at `code.claude.com/docs/en/hooks`) → the **`claude-api` skill** for model ids/pricing/tool-use/caching → **`writing-for-agents`** for any document handed to an agent | The one seat whose stack isn't a framework: everything the lead *does* is harness behavior, so *official sources first* binds it like any builder. Reach for this before asserting a harness fact (what a subagent can spawn, what `SendMessage` reuses, what a worktree isolates, what `${CLAUDE_PLUGIN_ROOT}` resolves to on web) and before a **model-tier choice** in a dispatch — \"cheap for mechanical checks, capable for judgment\" is a routing decision with prices behind it, and `claude-api` holds the current ids and rates. `claude-code-guide` is a built-in, same category as `Explore`/`Plan`: **check for a running or recent one and continue it via `SendMessage`** rather than spawning a second. A gate that needs judgment a grep can't hold reaches for the hooks reference's `type: \"prompt\"` (a fast model answers) or `type: \"agent\"` hook before any outside classifier, and starts on trial like any new scan, its verdicts logged before they refuse (`skills/roster/learn.md` → the refusal log). Why a row rather than cached prose in the skill: these docs move, and a cached mechanic goes stale silently while reading identical to a checked one — the failure the corollary above describes. A handoff brief is also an agent document, which is what puts `writing-for-agents` in this chain and not only in the row below. |",
         "| **Orchestration / harness mechanics** (the `lead` skill's own stack: Agent Definition dispatch (`subagent_spawn` with `subagent_type`, `subagent_wait`, `subagent_read_result`, `subagent_send_message`, `subagent_cancel`), the worklist (`write_todos`), Muse model tiers, plugin-root resolution, `/skill plugin:kru:<skill>` invocation, hooks/permissions) → **`lead`** | **`muse --help`** and each subcommand's `--help` (`muse plugins`, `muse skills`, `muse exec --list-models`) for the installed runtime → **`muse schema`** for the plugin manifest → **`writing-for-agents`** for any document handed to an agent | The one seat whose stack isn't a framework: everything the lead *does* is harness behavior, so *official sources first* binds it like any builder. Reach for this before asserting a harness fact (what `subagent_spawn` accepts, what a seat's tools line narrows, how plugins, Agent Definitions and hooks load, which model tier a seat runs on). Why a row rather than cached prose in the skill: Muse's runtime moves, and a cached mechanic goes stale silently while reading identical to a checked one — the failure the corollary above describes. A handoff brief is also an agent document, which is what puts `writing-for-agents` in this chain and not only in the row below. |"),
    ],
}
# a Claude model name never reaches the output: ROSTER.md's model section is replaced
# (roster_models); elsewhere an id or a display name becomes the Muse tier of its family
CLAUDE_MODEL_ID = re.compile(r"claude-(opus|sonnet|haiku|fable)-[0-9][0-9.-]*[0-9]")
CLAUDE_MODEL_NAME = re.compile(r"\b(?:Claude )?(Opus|Sonnet|Haiku|Fable)(?: [0-9]+(?:\.[0-9]+)*)?\b")
CLAUDE_MODEL_ALIAS = re.compile(r"`(opus|sonnet|haiku|fable)`")
CLAUDE_MODEL_LEFT = re.compile(r"claude-(?:opus|sonnet|haiku|fable)|\b(?:Opus|Sonnet|Haiku|Fable)\b")
ROOT_NOTE_HOOKS = ("`<plugin-root>` below is the kru plugin directory: the one that holds `skills/`, "
                   "`references/` and `hooks/`.\n\n")
ROOT_NOTE_NO_HOOKS = ("`<plugin-root>` below is the kru plugin directory: the one that holds `skills/` "
                      "and `references/`.\n\n")
FORCE = False                         # --force: install builds even when the installed tree is current
NO_HOOKS = False                      # --no-hooks: omit hooks/ from the plugin tree
EXPLICIT_ROOT = None                  # --root <path>: resolve <plugin-root> to <path> directly
REWORDS_USED = set()

# seat frontmatter Muse reads; the rest (experimental) it warns about and ignores
SEAT_KEYS = ("name", "description", "model", "effort", "memory", "tools")
# skill frontmatter Muse reads; allowed-tools it records as advisory and warns about
SKILL_KEYS = ("disable-model-invocation", "user-invocable", "license", "metadata")

# the Muse build's hooks, as (event, matcher, hook, script args, timeout in s). each runs through
# hooks/muse-adapter.sh, which reshapes the payload and calls the same script the Claude Code hook
# runs, or for an ADAPTER_HOOKS entry answers itself. matchers name Muse tools.
HOOKS = [
    ("SessionStart", "startup", "setup-nudge", [], 10),
    ("SessionStart", "startup|clear|resume|compact|fork", "lead-first", [], 10),
    ("SessionStart", None, "store-sync", ["start"], 60),
    ("UserPromptSubmit", None, "record-prompt", [], 10),
    ("PreToolUse", "*", "require-lead", [], 10),
    ("PreToolUse", "subagent_spawn", "check-handoff", [], 10),
    ("PreToolUse", "write_file|edit_file|apply_patch|bash", "brainstorm-guard", [], 10),
    ("PostToolUse", "subagent_spawn", "log-dispatch", [], 10),
    ("PostToolUse", "bash|read_file|read_skill", "record-read", [], 10),
    ("SubagentStop", None, "log-return", [], 10),
    ("Stop", None, "nudge-audit", [], 10),
    ("Stop", None, "store-sync", ["stop"], 30),
]
ADAPTER = "muse-adapter.sh"
# the hook scripts run unchanged except here: a seat file's tools line carries Muse tool names, and
# check-handoff decides whether a seat can edit from that line. every anchor must match or the
# build stops
HOOK_REWORDS = {
    "check-handoff.sh": [
        ("grep -qvE '\\b(Edit|Write)\\b' && readonly_seat=true",
         "grep -qvE '\\b(Edit|Write|edit_file|write_file|apply_patch)\\b' && readonly_seat=true"),
    ],
}
# hooks the adapter answers itself, with no script of their own: they write the shadow transcript
ADAPTER_HOOKS = ("record-prompt", "record-read")
# source hooks the Muse build leaves out, as (event, hook): Muse has no task tools to switch on
DROPPED_HOOKS = {("SessionStart", "check-task-tools")}
# a source tool-event matcher in Muse tool names, by tool; Muse has no notebook tool
HOOK_MATCHER_TOOLS = {"*": ["*"], "Agent": ["subagent_spawn"], "Write": ["write_file"],
                      "Edit": ["edit_file", "apply_patch"], "NotebookEdit": [], "Bash": ["bash"]}

# what the plugin carries beyond skills/, agents/ and hooks/: files skills point at, and the files hooks read
ROOT_DOCS = ["ROSTER.md", "SOURCES.md", "TRACKER.md", "PREFERENCES.md"]
COPY_DIRS = ["references", "scripts/asset"]
RUNTIME_SCRIPTS = ["scripts/kru-store.sh", "scripts/kru-merge-lines.sh"]
LEGAL = ["LICENSE", "NOTICE", "VERSION"]

# ---------------------------------------------------------------------------------------------

def die(msg):
    print(f"build-muse: {msg}", file=sys.stderr)
    sys.exit(1)

def split_fm(text, where):
    if not text.startswith("---\n"):
        die(f"{where}: no frontmatter")
    end = text.find("\n---\n", 4)
    if end < 0:
        die(f"{where}: frontmatter not closed")
    return text[4:end], text[end + 5:]

def parse_fm(fm):
    """top-level keys of a frontmatter block, as strings; block scalars and wrapped values joined."""
    out, key, val = {}, None, []
    def flush():
        if key is not None:
            first, rest = val[0], [v.strip() for v in val[1:] if v.strip()]
            if first in (">", "|", ">-", "|-", ">+", "|+"):
                out[key] = " ".join(rest)
            else:
                s = " ".join([first] + rest).strip()
                if len(s) >= 2 and s[0] == s[-1] and s[0] in "'\"":
                    s = json.loads(s) if s[0] == '"' else s[1:-1].replace("''", "'")
                out[key] = s
    for line in fm.split("\n"):
        m = re.match(r"^([A-Za-z0-9_-]+):\s*(.*)$", line)
        if m:
            flush(); key, val = m.group(1), [m.group(2).strip()]
        elif key is not None:
            val.append(line)
    flush()
    return out

def keep_keys(fm, keys):
    """a frontmatter block cut to the named top-level keys, each with its wrapped lines."""
    out, keep = [], False
    for line in fm.split("\n"):
        m = re.match(r"^([A-Za-z0-9_-]+):", line)
        if m:
            keep = m.group(1) in keys
        if keep:
            out.append(line)
    return "\n".join(out)

def one_line(s):
    return " ".join(s.split())

def rewrite_root(text, root):
    return text.replace("${CLAUDE_PLUGIN_ROOT}", root).replace("$CLAUDE_PLUGIN_ROOT", root)

# ROSTER.md's model section pins seats to Claude ids. the build swaps it, from its heading through
# the closing "Fable N is the premium tier" paragraph (any Fable version), for the Muse tier each seat runs on. both
# anchors must be found, once each, in order and with no heading between them, or the build stops:
# an upstream edit that moves them would otherwise ship the Claude table
ROSTER_MODEL_START = "## Model tiers\n"
ROSTER_MODEL_END = "Fable N is the premium tier"
ROSTER_MODEL_END_RE = r"Fable [0-9]+(?:\.[0-9]+)* is the premium tier"

def seat_tiers():
    """{muse model id: [seat names]} from the seat sources, in id order."""
    tiers = {}
    for f in sorted((REPO / "agents").glob("*.md")):
        fm = parse_fm(split_fm(f.read_text(encoding="utf-8"), f.name)[0])
        tiers.setdefault(muse_model(fm.get("model", ""), f.name), []).append(fm.get("name", f.stem))
    return dict(sorted(tiers.items()))

def roster_model_section():
    rows = "".join(f"| {', '.join(f'`{s}`' for s in seats)} | **`{model}`** |\n"
                   for model, seats in seat_tiers().items())
    return (ROSTER_MODEL_START + "\nEvery seat is an Agent Definition pinned to a Muse model tier in its "
            "`model:` line, so the team's cost does not follow the session's model. The judgment and "
            "building seats run on `muse-wonder-full-1.0`; the bounded review, test and checklist seats "
            "run on `muse-spark-1.3`. `muse exec --list-models` lists the models this install offers.\n\n"
            "| Seat(s) | `model:` |\n|---|---|\n" + rows + "\n"
            "**Effort is pinned where the output *is* a judgment, and inherited everywhere else.** A seat's "
            "`effort:` line keeps its pin (`high` on the review and planning seats, `medium` on the "
            "mechanical ones); every other seat moves with the session.\n")

def roster_models(text):
    """ROSTER.md with its Claude model-pin section replaced by the Muse tier table."""
    starts = [m.start() for m in re.finditer(r"(?m)^" + re.escape(ROSTER_MODEL_START), text)]
    ends = [m.start() for m in re.finditer(r"(?m)^" + ROSTER_MODEL_END_RE, text)]
    if len(starts) != 1 or len(ends) != 1 or ends[0] < starts[0]:
        die(f"ROSTER.md: the model section needs one {ROSTER_MODEL_START.strip()!r} heading followed by one "
            f"paragraph starting {ROSTER_MODEL_END!r} (found {len(starts)} and {len(ends)}); "
            "update ROSTER_MODEL_START / ROSTER_MODEL_END_RE in scripts/build-muse.sh to match ROSTER.md")
    blank = re.compile(r"\n[ \t]*\n").search(text, ends[0])
    start, end = starts[0], (blank.start() + 1 if blank else len(text))
    between = text[start + len(ROSTER_MODEL_START):ends[0]]
    if re.search(r"(?m)^#{1,6} ", between):
        die(f"ROSTER.md: a heading sits between {ROSTER_MODEL_START.strip()!r} and the paragraph starting "
            f"{ROSTER_MODEL_END!r}; the model section would swallow it. update ROSTER_MODEL_START / "
            "ROSTER_MODEL_END_RE in scripts/build-muse.sh to match ROSTER.md")
    return text[:start] + roster_model_section() + text[end:]

# source documents the build changes before the rules apply, by path
DOC_TRANSFORMS = {"ROSTER.md": roster_models}

def muse_model(value, where):
    """the Muse tier for a seat's Claude model id or alias."""
    m = re.fullmatch(r"(?:claude-)?(opus|sonnet|haiku|fable)(?:-[0-9][0-9.-]*)?", value.strip())
    if not m:
        die(f"{where}: model {value!r} has no Muse tier; add its family to MUSE_MODELS")
    return MUSE_MODELS[m.group(1)]

def rewrite_models(text):
    text = CLAUDE_MODEL_ID.sub(lambda m: MUSE_MODELS[m.group(1)], text)
    text = CLAUDE_MODEL_ALIAS.sub(lambda m: f"`{MUSE_MODELS[m.group(1)]}`", text)
    return CLAUDE_MODEL_NAME.sub(lambda m: MUSE_MODELS[m.group(1).lower()], text)

def root_note():
    return ROOT_NOTE_NO_HOOKS if NO_HOOKS else ROOT_NOTE_HOOKS

def rewrite(text, root, rel):
    """every rule, for a markdown file the model reads."""
    for old, new in REWORDS.get(rel, []):
        if old in text:
            text = text.replace(old, new)
            REWORDS_USED.add((rel, old))
    text = rewrite_models(rewrite_root(text, root))
    text = SLASH_SKILL[0].sub(SLASH_SKILL[1], text)
    if rel.startswith(OWN_VOCABULARY):
        return text
    text = re.sub(r"`(" + "|".join(TOOL_NAMES) + r")`", lambda m: TOOL_NAMES[m.group(1)], text)
    text = DOUBLE_ARTICLE.sub(lambda m: f"{m.group(1)} {m.group(2)} subagent", text)
    return text

def is_text(path):
    try:
        path.read_text(encoding="utf-8"); return True
    except (UnicodeDecodeError, OSError):
        return False

def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")

def tracked(f):
    return not {"node_modules", ".DS_Store"} & set(f.parts)

def prepend_note(text, note):
    """after a frontmatter block when there is one, else at the top."""
    if text.startswith("---\n"):
        end = text.find("\n---\n", 4)
        if end >= 0:
            cut = end + 5
            return text[:cut] + "\n" + note.rstrip("\n") + "\n" + text[cut:]
    return note + text

def with_note(text, root):
    if root == ROOT_TOKEN and ROOT_TOKEN in text and "install dir" not in text:
        return prepend_note(text, root_note())
    return text

def copy_file(src, dst, root, rel):
    dst.parent.mkdir(parents=True, exist_ok=True)
    if is_text(src):
        text = src.read_text(encoding="utf-8")
        if rel in DOC_TRANSFORMS:
            text = DOC_TRANSFORMS[rel](text)
        if src.suffix == ".md":
            text = with_note(rewrite(text, root, rel), root)
        else:
            text = rewrite_root(text, root)
        write(dst, text)
        shutil.copymode(src, dst)
    else:
        shutil.copy2(src, dst)

# ---- skills -----------------------------------------------------------------------------------

def build_skills(out, root):
    count = 0
    for sdir in sorted(p for p in (REPO / "skills").iterdir() if p.is_dir()):
        skill = sdir / "SKILL.md"
        if not skill.is_file():
            die(f"{sdir.relative_to(REPO)}: no SKILL.md")
        for f in sorted(sdir.rglob("*")):
            if f.is_file() and tracked(f) and f != skill:
                rel = f.relative_to(REPO).as_posix()
                copy_file(f, out / rel, root, rel)
        rel = skill.relative_to(REPO).as_posix()
        fm_text, body = split_fm(skill.read_text(encoding="utf-8"), rel)
        fm = parse_fm(fm_text)
        if fm.get("name") != sdir.name:
            die(f"{rel}: frontmatter name {fm.get('name')!r} differs from the folder name")
        desc = SLASH_SKILL[0].sub(SLASH_SKILL[1], rewrite_models(one_line(fm["description"])))
        # Muse reads disable-model-invocation as "user-invocable only"; allowed-tools is dropped
        rest = keep_keys(fm_text, SKILL_KEYS)
        head = f"---\nname: {fm['name']}\ndescription: {json.dumps(desc, ensure_ascii=False)}\n" + \
               (rest + "\n" if rest else "") + "---\n"
        write(out / rel, with_note(head + rewrite(body, root, rel), root))
        count += 1
    return count

# ---- seats ---------------------------------------------------------------------------------------

def seat_tools(value, where):
    """a Claude Code tools line as Muse tool names, in order, each once."""
    out = []
    for name in (t.strip() for t in value.split(",")):
        if not name:
            continue
        if MCP_TOOL.fullmatch(name):
            mapped = [name]
        elif name in SEAT_TOOLS:
            mapped = SEAT_TOOLS[name]
        else:
            die(f"{where}: tool {name!r} has no Muse counterpart; add it to SEAT_TOOLS")
        out += [m for m in mapped if m not in out]
    return out

def build_seats(out, root):
    count = 0
    for f in sorted((REPO / "agents").glob("*.md")):
        rel = f.relative_to(REPO).as_posix()
        fm_text, body = split_fm(f.read_text(encoding="utf-8"), rel)
        fm = parse_fm(fm_text)
        if fm.get("name") != f.stem:
            die(f"{rel}: name {fm.get('name')!r} differs from the file name")
        lines = [f"name: {fm['name']}",
                 f"description: {json.dumps(rewrite_models(one_line(fm['description'])), ensure_ascii=False)}",
                 f"model: {muse_model(fm.get('model', ''), rel)}"]
        for key in ("effort", "memory"):
            if fm.get(key):
                lines.append(f"{key}: {fm[key]}")
        if fm.get("tools"):
            lines.append(f"tools: {', '.join(seat_tools(fm['tools'], rel))}")
        body = rewrite(body, root, rel).strip("\n")
        if root == ROOT_TOKEN and ROOT_TOKEN in body:
            body = root_note().rstrip("\n") + "\n\n" + body
        write(out / rel, "---\n" + "\n".join(lines) + "\n---\n\n" + body + "\n")
        count += 1
    return count

# ---- hooks ---------------------------------------------------------------------------------------

def hooks_json():
    events = {}
    for event, matcher, hook, args, timeout in HOOKS:
        cmd = " ".join([f'bash "${{MUSE_PLUGIN_ROOT}}/hooks/{ADAPTER}"', event, hook] + args + ['"${MUSE_PLUGIN_ROOT}"'])
        group = {"hooks": [{"type": "command", "command": cmd, "timeout": timeout}]}
        if matcher:
            group = {"matcher": matcher, **group}
        events.setdefault(event, []).append(group)
    return {"description": f"kru's hooks, run through hooks/{ADAPTER}", "hooks": events}

def source_hooks():
    """(event, matcher in Muse tool names, hook, args, timeout) for each command in the source hooks.json"""
    try:
        groups = json.loads((REPO / "hooks/hooks.json").read_text(encoding="utf-8"))["hooks"]
    except (OSError, ValueError, KeyError) as e:
        die(f"hooks/hooks.json: {e}")
    found = set()
    for event, gs in groups.items():
        for g in gs:
            matcher = g.get("matcher")
            if matcher and event in ("PreToolUse", "PostToolUse"):
                tools = []
                for name in matcher.split("|"):
                    if name not in HOOK_MATCHER_TOOLS:
                        die(f"hooks/hooks.json {event}: matcher tool {name!r} has no Muse counterpart; "
                            "add it to HOOK_MATCHER_TOOLS")
                    tools += [n for n in HOOK_MATCHER_TOOLS[name] if n not in tools]
                no_tool, matcher = not tools, "|".join(tools)
            else:
                no_tool = False
            for h in g.get("hooks", []):
                m = re.fullmatch(r'bash "\$\{CLAUDE_PLUGIN_ROOT\}/hooks/([a-z0-9-]+)\.sh"((?: [^ ]+)*?)(?: "\$\{CLAUDE_PLUGIN_ROOT\}")?',
                                 h.get("command", ""))
                if not m:
                    die(f"hooks/hooks.json {event}: unreadable command {h.get('command')!r}; "
                        "update scripts/build-muse.sh to read it")
                if (event, m.group(1)) in DROPPED_HOOKS:
                    continue
                if no_tool:
                    die(f"hooks/hooks.json {event}: matcher {g['matcher']!r} names no tool Muse has; "
                        f"add ({event!r}, {m.group(1)!r}) to DROPPED_HOOKS")
                found.add((event, matcher, m.group(1), tuple(m.group(2).split()), h.get("timeout")))
    return found

def check_hook_list():
    # HOOKS is a hand map of the source hooks.json; a hook added, removed, or moved to another event,
    # matcher, argument or timeout upstream stops the build until HOOKS or DROPPED_HOOKS follows it
    def show(e, m, h, a, s):
        return f"{e}{f' [{m}]' if m else ''} {' '.join((h,) + a)} (timeout {s})"
    src = source_hooks()
    ours = {(e, m, h, tuple(a), s) for e, m, h, a, s in HOOKS if h not in ADAPTER_HOOKS}
    for k in sorted(src - ours, key=repr):
        die(f"hooks/hooks.json: {show(*k)} has no matching Muse entry; update HOOKS or DROPPED_HOOKS")
    for k in sorted(ours - src, key=repr):
        die(f"HOOKS: {show(*k)} is not in hooks/hooks.json; update HOOKS")

def build_hooks(out):
    check_hook_list()
    (out / "hooks").mkdir(exist_ok=True)
    for f in sorted((REPO / "hooks").glob("*.sh")):
        if f.name.endswith(".test.sh"):
            continue
        dst = out / "hooks" / f.name
        pairs = HOOK_REWORDS.get(f.name)
        if pairs:
            text = f.read_text(encoding="utf-8")
            for old, new in pairs:
                if text.count(old) != 1:
                    die(f"hooks/{f.name}: HOOK_REWORDS anchor not found once (update scripts/build-muse.sh "
                        f"to match source): {old!r}")
                text = text.replace(old, new)
            write(dst, text)
        else:
            shutil.copyfile(f, dst)
        shutil.copymode(f, dst)
    write(out / "hooks/hooks.json", json.dumps(hooks_json(), indent=2) + "\n")

# ---- the plugin ----------------------------------------------------------------------------------

def marker_fields(marker):
    out = {}
    for line in Path(marker).read_text(encoding="utf-8").split("\n"):
        if "=" in line:
            k, v = line.split("=", 1)
            out[k] = v
    return out

def up_to_date(tree, root):
    """true when tree is a current Muse build for this root, hook mode and VERSION."""
    if FORCE:
        return False
    marker = Path(tree) / MARKER
    if not marker.is_file():
        return False
    fields = marker_fields(marker)
    return (fields.get("target") == "muse" and fields.get("hooks") == ("0" if NO_HOOKS else "1")
            and fields.get("root") == root
            and fields.get("version") == (REPO / "VERSION").read_text(encoding="utf-8").strip())

def claim(out):
    """die unless out is absent, an empty directory, or a tree this script built."""
    if not out.exists():
        return
    if not out.is_dir():
        die(f"{out} is not a directory")
    if any(out.iterdir()) and not (out / MARKER).is_file():
        die(f"{out} exists and is not a tree this script built; pick an empty directory")

def build(out, root):
    out = Path(out)
    claim(out)
    out.parent.mkdir(parents=True, exist_ok=True)
    tmp = Path(tempfile.mkdtemp(prefix=f".{out.name}.", suffix=".kru-tmp", dir=out.parent))
    old = tmp.with_name(tmp.name + ".old")
    try:
        umask = os.umask(0); os.umask(umask)
        tmp.chmod(0o777 & ~umask)            # mkdtemp makes it 0700; out gets what mkdir would give it
        counts = build_tree(tmp, root)
        if out.exists():
            out.rename(old)
        tmp.rename(out)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
        shutil.rmtree(old, ignore_errors=True)
    return counts

def manifest():
    claude = json.loads((REPO / ".claude-plugin/plugin.json").read_text())
    # name, version and description only: Muse warns that author, keywords, license and repository
    # are presentation-only and that userConfig is unsupported, and finds skills/, agents/ and
    # hooks/hooks.json in their default places
    return {"name": PLUGIN, "version": (REPO / "VERSION").read_text().strip(), "description": claude["description"]}

def build_tree(out, root):
    REWORDS_USED.clear()
    man = manifest()
    write(out / ".claude-plugin/plugin.json", json.dumps(man, indent=2) + "\n")
    skills = build_skills(out, root)
    seats = build_seats(out, root)
    if not NO_HOOKS:
        build_hooks(out)
    for name in ROOT_DOCS:
        copy_file(REPO / name, out / name, root, name)
    for d in COPY_DIRS:
        for f in sorted((REPO / d).rglob("*")):
            if f.is_file() and tracked(f):
                rel = f.relative_to(REPO).as_posix()
                copy_file(f, out / rel, root, rel)
    for s in RUNTIME_SCRIPTS:
        copy_file(REPO / s, out / s, root, s)
    for name in LEGAL:
        shutil.copyfile(REPO / name, out / name)
    missing = [f"{rel}: {old.splitlines()[0]!r}" for rel, pairs in REWORDS.items()
               for old, _ in pairs if (rel, old) not in REWORDS_USED]
    if missing:
        die("unmatched REWORDS anchor(s) (update scripts/build-muse.sh to match source):\n  "
            + "\n  ".join(missing))
    write(out / MARKER, f"target=muse\nroot={root}\nversion={man['version']}\nhooks={'0' if NO_HOOKS else '1'}\n")
    return skills, seats

# ---- muse ----------------------------------------------------------------------------------------

def find_muse():
    env_bin = os.environ.get("MUSE_BIN", "").strip()
    if env_bin:
        return env_bin if os.path.isfile(env_bin) and os.access(env_bin, os.X_OK) else None
    return shutil.which("muse")

def home_env(home):
    """an environment whose Muse reads and writes only under home."""
    env = os.environ.copy()
    home = Path(home)
    env.update(HOME=str(home), XDG_DATA_HOME=str(home / ".local/share"), XDG_CONFIG_HOME=str(home / ".config"),
               XDG_STATE_HOME=str(home / ".local/state"), XDG_CACHE_HOME=str(home / ".cache"))
    return env

def muse_json(muse, args, env=None, ok_codes=(0,)):
    run = subprocess.run([muse] + args + ["--json"], capture_output=True, text=True, env=env, timeout=120)
    if run.returncode not in ok_codes:
        detail = (run.stderr.strip() or run.stdout.strip())[-600:]
        die(f"muse {' '.join(args)} failed (exit {run.returncode}): {detail}")
    try:
        return json.loads(run.stdout)
    except ValueError:
        die(f"muse {' '.join(args)} printed no JSON: {run.stdout.strip()[-300:]}")

def install(home):
    home = Path(home).resolve()
    muse = find_muse()
    if not muse:
        die("--install requires `muse` on PATH (or MUSE_BIN)")
    plugin = home / ".local/share/kru-muse/plugin"
    env = home_env(home)
    version = (REPO / "VERSION").read_text().strip()
    # `plugins list` gives {plugins: [{plugin: {id, version}, record: {source: {path}}}]}
    listed = muse_json(muse, ["plugins", "list"], env)
    installed = [p for p in listed.get("plugins", []) if (p.get("plugin") or {}).get("id") == PLUGIN]
    if installed:
        source = ((installed[0].get("record") or {}).get("source") or {}).get("path")
        if source != str(plugin):
            die(f"a plugin named {PLUGIN} is already installed in {home} from {source}; remove it first with "
                f"`muse plugins remove {PLUGIN}`")
    if installed and up_to_date(plugin, str(plugin)) and installed[0]["plugin"].get("version") == version:
        print(f"kru {version} is already installed in {home}")
        print(f"  plugin  {plugin}")
        print("Nothing was written. Pass --force to build it again, which a source change that keeps")
        print("the same version needs.")
        return
    skills, seats = build(plugin, str(plugin))
    # Muse runs a copy of the tree from its own cache; update refreshes that copy from the source path
    if installed:
        muse_json(muse, ["plugins", "update", PLUGIN], env)
    else:
        muse_json(muse, ["plugins", "install", str(plugin), "--scope", "user"], env)
    print(f"installed kru {version} for Muse ({skills} skills, {seats} seats{', hooks-free' if NO_HOOKS else ''})")
    print(f"  plugin  {plugin}")
    print(f"Its seats{'' if NO_HOOKS else ' and hooks'} wait for review. To turn them on, run:")
    print(f"  muse plugins approve {PLUGIN}")

# ---- check ---------------------------------------------------------------------------------------

def check(out):
    out = Path(out)
    bad = []
    def fail(msg): bad.append(msg)
    marker = out / MARKER
    if not out.is_dir():
        die(f"{out} is not a directory")
    if not marker.is_file():
        die(f"{out} is not a tree this script built")
    fields = marker_fields(marker)
    if fields.get("target") != "muse":
        die(f"{out} is not a Muse tree this script built")
    hooks_flag = fields.get("hooks", "1")
    if hooks_flag not in ("0", "1"):
        fail(f"marker has invalid hooks value {hooks_flag!r}")
    has_hooks = hooks_flag == "1"
    root = fields.get("root", "")
    if not root:
        fail("marker has no root")
    try:
        man = json.loads((out / ".claude-plugin/plugin.json").read_text())
    except Exception as e:
        die(f"manifest does not parse: {e}")
    if man.get("name") != PLUGIN:
        fail(f"manifest name is {man.get('name')!r}, expected {PLUGIN!r}")
    if man.get("version") != (REPO / "VERSION").read_text().strip():
        fail(f"manifest version {man.get('version')!r} differs from VERSION")
    for key, value in man.items():
        for p in (value if isinstance(value, list) else [value]):
            if isinstance(p, str) and p.startswith("./") and not (out / p[2:]).exists():
                fail(f"manifest {key} path {p!r} is not in the tree")
    for key in ("skills", "agents", "hooks", "commands", "mcpServers"):
        if key in man and not isinstance(man[key], (str, list)):
            fail(f"manifest {key} is not a path")
    if has_hooks != (out / "hooks/hooks.json").is_file():
        fail("hooks/hooks.json " + ("missing" if has_hooks else "present in a hooks-free build"))
    # skills: folder name = frontmatter name, a description, the source's activation, no allowed-tools
    src_skills = {p.name: p for p in (REPO / "skills").iterdir() if p.is_dir()}
    built = {p.name: p for p in (out / "skills").iterdir() if p.is_dir()}
    if set(src_skills) != set(built):
        fail(f"skills differ from the source: {sorted(set(src_skills) ^ set(built))}")
    for name, d in sorted(built.items()):
        fm_text = split_fm((d / "SKILL.md").read_text(encoding="utf-8"), name)[0]
        fm = parse_fm(fm_text)
        if fm.get("name") != name:
            fail(f"skill folder {name}: frontmatter name is {fm.get('name')!r}")
        if len(fm.get("name", "")) > 64 or not fm.get("description"):
            fail(f"skill {name}: name over 64 characters or no description")
        if "allowed-tools" in fm:
            fail(f"skill {name}: allowed-tools left (Muse does not enforce it)")
        if name in src_skills:
            src_fm = parse_fm(split_fm((src_skills[name] / "SKILL.md").read_text(encoding="utf-8"), name)[0])
            for key in ("disable-model-invocation", "user-invocable"):
                if src_fm.get(key, "").lower() != fm.get(key, "").lower():
                    fail(f"skill {name}: {key} differs from the source")
    # seats: one per source seat, a Muse tier, Muse tool names, only keys Muse reads
    seats = sorted((out / "agents").glob("*.md")) if (out / "agents").is_dir() else []
    if [f.name for f in seats] != sorted(f.name for f in (REPO / "agents").glob("*.md")):
        fail("seats differ from the source seats")
    tiers = set(MUSE_MODELS.values())
    for f in seats:
        fm_text = split_fm(f.read_text(encoding="utf-8"), f.name)[0]
        fm = parse_fm(fm_text)
        if fm.get("name") != f.stem or not fm.get("description"):
            fail(f"agents/{f.name}: needs name = file name and a description")
        if fm.get("model") not in tiers:
            fail(f"agents/{f.name}: model {fm.get('model')!r} is not a Muse tier")
        for key in parse_fm(fm_text):
            if key not in SEAT_KEYS:
                fail(f"agents/{f.name}: frontmatter key {key!r} is not one Muse reads")
        for tool in (t.strip() for t in fm.get("tools", "").split(",") if t.strip()):
            if tool not in MUSE_TOOLS and not MCP_TOOL.fullmatch(tool):
                fail(f"agents/{f.name}: tool {tool!r} is not a Muse tool")
    roster = out / "ROSTER.md"
    if not roster.is_file() or roster_model_section() not in roster.read_text(encoding="utf-8"):
        fail("ROSTER.md: expected the Muse model tier section")
    for native_skill, must_have in (
        ("lead", ("your stack is Muse Code itself", "`write_todos`", "Muse does not load that file by itself",
                  "`subagent_type` (`kru/<seat>`)", "`host.agent({ input, agentType: \"kru/<seat>\" })`")),
        ("reflect", ("`subagent_spawn` (`subagent_type: \"kru/<seat>\"`)", "`subagent_wait`", "`muse exec`")),
        ("setup", ("`muse mcp list`",)),
    ):
        spath = out / "skills" / native_skill / "SKILL.md"
        stext = spath.read_text(encoding="utf-8") if spath.is_file() else ""
        for needle in must_have:
            if needle not in stext:
                fail(f"skills/{native_skill}/SKILL.md: missing Muse-native {needle}")
    claude_cli_re = re.compile(r"\bclaude\s+(?:mcp|plugin)\b|\bCLAUDE_CODE_ENABLE_TODO_TOOLS\b")
    for sf in sorted((out / "skills/setup").rglob("*.md")) if (out / "skills/setup").is_dir() else []:
        m = claude_cli_re.search(sf.read_text(encoding="utf-8"))
        if m:
            fail(f"{sf.relative_to(out).as_posix()}: Claude-only CLI/switch {m.group(0)!r} left")
    # hooks: parses, and every command names an adapter hook or a script that is in the tree
    hook_count = 0
    if has_hooks:
        try:
            hj = json.loads((out / "hooks/hooks.json").read_text())
            for event, groups in hj["hooks"].items():
                for g in groups:
                    for h in g["hooks"]:
                        hook_count += 1
                        m = re.search(re.escape(ADAPTER) + r"\" (\w+) ([\w-]+)", h["command"])
                        if not m or m.group(1) != event:
                            fail(f"hooks.json {event}: unreadable command {h['command']!r}")
                        elif m.group(2) not in ADAPTER_HOOKS and not (out / "hooks" / f"{m.group(2)}.sh").is_file():
                            fail(f"hooks.json {event}: no hooks/{m.group(2)}.sh in the tree")
            if not (out / "hooks" / ADAPTER).is_file():
                fail(f"hooks/{ADAPTER}: missing")
            for name, pairs in HOOK_REWORDS.items():
                hp = out / "hooks" / name
                htext = hp.read_text(encoding="utf-8") if hp.is_file() else ""
                for _, want in pairs:
                    if want not in htext:
                        fail(f"hooks/{name}: missing the Muse tool-name rewrite {want[:60]!r}")
        except Exception as e:
            fail(f"hooks.json: {e}")
    # leftovers, in what Muse or the model reads: skills, seats, references, root docs, the manifest.
    # hooks/ and scripts/ are programs run as they are
    scan = [out / ".claude-plugin/plugin.json"] + seats + [out / d for d in ROOT_DOCS]
    for base in ("skills", "references"):
        scan += [f for f in sorted((out / base).rglob("*")) if f.is_file()]
    ticked = re.compile(r"`(" + "|".join(sorted(CLAUDE_ONLY)) + r")`")
    for f in scan:
        if not f.is_file() or not is_text(f):
            continue
        rel = f.relative_to(out).as_posix()
        text = f.read_text(encoding="utf-8")
        if "CLAUDE_PLUGIN_ROOT" in text:
            fail(f"{rel}: CLAUDE_PLUGIN_ROOT left")
        if SLASH_SKILL[0].search(text):
            fail(f"{rel}: a /kru: skill command left")
        if rel.startswith(OWN_VOCABULARY) or f.suffix != ".md":
            continue
        for m in ticked.finditer(text):
            fail(f"{rel}: Claude Code tool name `{m.group(1)}` left")
        for old, _ in REWORDS.get(rel, []):
            if old in text:
                fail(f"{rel}: a Claude-only passage is left: {old[:50]!r}")
    # no Claude model name anywhere in the tree, scripts and hooks included
    for f in sorted(out.rglob("*")):
        if f.is_file() and is_text(f):
            m = CLAUDE_MODEL_LEFT.search(f.read_text(encoding="utf-8"))
            if m:
                fail(f"{f.relative_to(out).as_posix()}: Claude model name {m.group(0)!r} left")
    # a path under the plugin root that resolves in the source resolves in the build
    if root:
        ref = re.compile(re.escape(root) + r"/([A-Za-z0-9_][A-Za-z0-9_./-]*)")
        for f in scan:
            if not f.is_file() or not is_text(f):
                continue
            for m in ref.finditer(f.read_text(encoding="utf-8")):
                path = m.group(1).rstrip(".")
                if not has_hooks and path.startswith("hooks/"):
                    continue
                if (REPO / path).exists() and not (out / path).exists():
                    fail(f"{f.relative_to(out).as_posix()}: {root}/{path} exists in the source but not in the build")
    if bad:
        print("\n".join(sorted(set(bad))))
        print(f"build-muse: {len(set(bad))} problem(s)")
        sys.exit(1)
    print(f"build-muse: ok ({len(built)} skills, {len(seats)} seats, {hook_count} hook commands)")

# ---- live check ----------------------------------------------------------------------------------

def live_check(out, muse=None):
    """validate a built tree with the installed Muse CLI, then install it into a temp home and read
    back what Muse registered."""
    out = Path(out).resolve()
    if not out.is_dir() or not (out / MARKER).is_file():
        die(f"{out} is not a tree this script built")
    muse = muse or find_muse()
    if not muse:
        die("live-check requires `muse` on PATH (or MUSE_BIN)")
    has_hooks = marker_fields(out / MARKER).get("hooks") != "0"
    want_skills = sorted(p.name for p in (out / "skills").iterdir() if p.is_dir())
    want_seats = sorted(f.stem for f in (out / "agents").glob("*.md"))
    want_hooks = (sum(len(g["hooks"]) for gs in json.loads((out / "hooks/hooks.json").read_text())["hooks"].values()
                      for g in gs) if has_hooks else 0)
    manual = {n for n in want_skills if parse_fm(split_fm((out / "skills" / n / "SKILL.md").read_text(
        encoding="utf-8"), n)[0]).get("disable-model-invocation", "").lower() == "true"}
    tmp = Path(tempfile.mkdtemp(prefix="kru-muse-live-"))
    try:
        env = home_env(tmp)
        # every diagnostic counts, warnings included
        v = muse_json(muse, ["plugins", "validate", str(out)], env, ok_codes=(0, 1))
        if not v.get("valid") or v.get("diagnostics"):
            die(f"muse plugins validate: {json.dumps(v.get('diagnostics'))[:1500]}")
        for name in want_skills:
            s = muse_json(muse, ["skills", "validate", str(out / "skills" / name)], env, ok_codes=(0, 1))
            if s.get("diagnostics") or s.get("error"):
                die(f"muse skills validate skills/{name}: {json.dumps(s.get('diagnostics') or s.get('error'))[:800]}")
        plugin = tmp / "kru"
        shutil.copytree(out, plugin)
        muse_json(muse, ["plugins", "install", str(plugin), "--scope", "user"], env)
        muse_json(muse, ["plugins", "approve", PLUGIN], env)
        listed = muse_json(muse, ["skills", "list", "--source", "plugin"], env)
        got = {s["id"]: s for s in listed.get("skills", []) if s.get("id", "").startswith(f"plugin:{PLUGIN}:")}
        if sorted(got) != [f"plugin:{PLUGIN}:{n}" for n in want_skills]:
            die(f"muse lists {len(got)} kru skills, expected {len(want_skills)}")
        for n in want_skills:
            want = "user-invocable-only" if n in manual else "on"
            if got[f"plugin:{PLUGIN}:{n}"].get("activation") != want:
                die(f"muse lists plugin:{PLUGIN}:{n} as {got[f'plugin:{PLUGIN}:{n}'].get('activation')!r}, expected {want!r}")
        insp = muse_json(muse, ["plugins", "inspect", PLUGIN], env)
        seats = {a["candidate"]["scoped_definition_id"]: a["status"] for a in insp.get("agent_inventory", [])}
        if sorted(seats) != [f"{PLUGIN}/{s}" for s in want_seats]:
            die(f"muse registered {len(seats)} kru seats, expected {len(want_seats)}")
        off = sorted(k for k, st in seats.items() if st != "trusted_enabled")
        if off:
            die(f"seats not enabled after approve: {off[:5]}")
        hooks = insp.get("plugin", {}).get("capabilities", {}).get("hooks", [])
        if len(hooks) != want_hooks:
            die(f"muse registered {len(hooks)} kru hooks, expected {want_hooks}")
        ver = subprocess.run([muse, "--version"], capture_output=True, text=True, timeout=10).stdout.strip()
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    mode = "with hooks" if has_hooks else "hooks-free"
    print(f"build-muse: live-check ok ({ver or 'muse'}, {mode}, {len(want_skills)} skills "
          f"({len(manual)} user-invocable only), {len(want_seats)} seats enabled, {want_hooks} hooks, 0 diagnostics)")

USAGE = """\
usage: build-muse.sh [--no-hooks] [--root <path>] <out-dir>
                                              build the plugin tree into <out-dir>
       build-muse.sh --install <muse-home> [--no-hooks] [--force]
                                              build into <muse-home>/.local/share/kru-muse/plugin and
                                              install it with `muse plugins install --scope user`;
                                              writes nothing when that install matches this version
                                              and hook mode (--force rebuilds anyway)
       build-muse.sh --check <dir>            scan a built tree
       build-muse.sh --live-check <dir>       validate a built tree with the installed Muse CLI
       build-muse.sh --verify                 build standard and --no-hooks trees into temp dirs,
                                              check both (and live-check if muse is on PATH), remove
exit: 0 done (an install with nothing to do included), 1 failed (source tree, output path, --check
      or --live-check problems), 64 bad flags or arguments
"""

def bad_usage(msg=None):
    if msg:
        print(f"build-muse: {msg}\nRun 'build-muse.sh --help' for more.", file=sys.stderr)
    else:
        print("build-muse: usage: build-muse.sh [--no-hooks] [--root <path>] <out-dir> | "
              "--install <muse-home> [--no-hooks] [--force] | --check <dir> | --live-check <dir> | --verify\n"
              "Run 'build-muse.sh --help' for more.", file=sys.stderr)
    sys.exit(64)

def main(argv):
    global FORCE, NO_HOOKS, EXPLICIT_ROOT
    args = argv[1:]
    pos = []
    i = 0
    while i < len(args):
        a = args[i]
        if a == "--force":
            FORCE = True
            i += 1
        elif a == "--no-hooks":
            NO_HOOKS = True
            i += 1
        elif a == "--root":
            if i + 1 >= len(args) or not args[i + 1] or args[i + 1].startswith("-"):
                bad_usage("--root requires a path")
            EXPLICIT_ROOT = args[i + 1]
            i += 2
        else:
            pos.append(a)
            i += 1
    if len(pos) == 1 and pos[0] in ("-h", "--help") and not FORCE and not NO_HOOKS and EXPLICIT_ROOT is None:
        sys.stdout.write(USAGE)
        return
    if FORCE and (len(pos) < 1 or pos[0] != "--install"):
        bad_usage("--force goes with --install")
    if EXPLICIT_ROOT is not None and (len(pos) != 1 or not pos[0] or pos[0].startswith("-")):
        bad_usage("--root goes with <out-dir>")
    if NO_HOOKS and len(pos) >= 1 and pos[0] in ("--check", "--live-check", "--verify"):
        bad_usage(f"--no-hooks does not go with {pos[0]}")
    if len(pos) == 1 and pos[0] and not pos[0].startswith("-"):
        skills, seats = build(pos[0], EXPLICIT_ROOT if EXPLICIT_ROOT is not None else ROOT_TOKEN)
        version = (REPO / "VERSION").read_text(encoding="utf-8").strip()
        suffix = ", hooks-free" if NO_HOOKS else ""
        print(f"built kru {version} for Muse into {pos[0]} ({skills} skills, {seats} seats{suffix})")
    elif len(pos) == 2 and pos[0] == "--install" and pos[1] and not pos[1].startswith("-"):
        install(pos[1])
    elif len(pos) == 2 and pos[0] == "--check" and pos[1] and not pos[1].startswith("-"):
        check(pos[1])
    elif len(pos) == 2 and pos[0] == "--live-check" and pos[1] and not pos[1].startswith("-"):
        live_check(pos[1])
    elif len(pos) == 1 and pos[0] == "--verify":
        if os.environ.get("MUSE_BIN", "").strip() and not find_muse():
            die(f"MUSE_BIN is set but not executable: {os.environ['MUSE_BIN']!r}")
        muse = find_muse()
        tmp = tempfile.mkdtemp()
        try:
            for no_hooks, name in ((False, "std"), (True, "no-hooks")):
                NO_HOOKS = no_hooks
                tree = Path(tmp) / name
                build(tree, ROOT_TOKEN)
                check(tree)
                if muse:
                    live_check(tree, muse)
        finally:
            NO_HOOKS = False
            shutil.rmtree(tmp, ignore_errors=True)
        if not muse:
            print("build-muse: muse is not on PATH (or MUSE_BIN): skipped muse plugins validate, "
                  "muse skills validate and the install read-back")
    else:
        bad_usage()

try:
    main(sys.argv)
except (OSError, subprocess.SubprocessError) as e:  # path or child failure: one line, not a traceback
    die(str(e))
PY
