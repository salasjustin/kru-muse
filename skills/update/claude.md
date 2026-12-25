# claude — what shipped to Claude Code

Claude Code ships most weekdays, and a release can change the ground under a plugin. The installed CLI is the authority: a shipped entry can be gated to early access or to a plan the user isn't on, so a candidate is confirmed against `claude --version` and by running it (Step 5) before it earns a verdict.

## Do

1. **Find the mark.** `reviewed.md` → *Claude Code* → *Swept through*. task names a version → sweep back to that one instead.
2. **Get the releases.**

   ```bash
   curl -sL https://raw.githubusercontent.com/anthropics/claude-code/main/CHANGELOG.md -o <scratchpad>/CHANGELOG.md   # ~6k lines: save it, don't stream it into context
   claude --version
   ```

   Installed version below the newest entry → say so once: entries above it are announced, not yet running here.
3. **Cut to the unswept range** — everything above the mark's `## <version>` heading. Nothing above it → report *swept through <version>, nothing new* and stop.
4. **Keep only what touches the team.** An entry earns a read when it names one of these surfaces:

   | Surface | Where it lands here |
   |---|---|
   | agent frontmatter (`model` · `effort` · `tools` · `maxTurns` · `hooks` · `isolation` · `experimental.*`) | `agents/*.md` |
   | skill / slash-command frontmatter (`disable-model-invocation` · `allowed-tools` · `context` · `background` · `argument-hint`) | `skills/*/SKILL.md` |
   | plugin + marketplace manifest, install, loading, `${CLAUDE_PLUGIN_ROOT}` | `.claude-plugin/*.json`, README → *Install* |
   | subagent dispatch — concurrency caps, spawn depth, partial results, worktree isolation, `SendMessage` | `lead` SKILL.md → Steps 3–4 |
   | the built-ins the team delegates to — `Explore`, `Plan`, the built-in code-review and `simplify` skills, `/run`, `/skill-doctor`, `/doctor prompt-audit` | `lead` SKILL.md, `agents/code-reviewer.md`, `skills/tdd/SKILL.md`, `skills/roster/audit.md`, `ROSTER.md` → *Reused, not owned* |
   | hook events and their payloads | `agents/*.md` frontmatter, target-repo gates |
   | tool and permission names a seat lists | every `tools:` / `allowed-tools:` line |
   | MCP config for `chrome-devtools` and `context7` | README → *Requirements*, `SOURCES.md` |
   | model IDs, effort levels, prompt-cache knobs, pricing | `ROSTER.md` → *Model tiers* |
   | the `claude plugin` CLI (`details` · `validate` · `eval`) | `skills/roster/audit.md` |

   Read the kept entries; the rest of the range is done.
5. **Confirm each candidate is reachable**, before it earns a verdict:
   - a **frontmatter or manifest key** — run it. The program is compiled since 2.1.339, so its schema is no longer readable text, and a name found in it proves only that the word exists. Its setting descriptions are still text, and often give the shape:

     ```bash
     R=$(readlink -f "$(which claude)"); LC_ALL=C command grep -aoE '[ -~]{0,200}<words from the changelog entry>[ -~]{0,200}' "$R" | head -2
     ```

     No hit → `$R` may be a small wrapper script; search the program it starts. Then put the key in a throwaway plugin and watch what it does: `claude -p --plugin-dir <fixture>`, with a hook that logs its payload when the effect shows there (`effort`, `model` and `last_assistant_message` do). `claude plugin validate` passes any unknown agent key, even with `--strict`, so it answers a different question. The loader's `--debug` log names an unrecognized agent key (`skills/roster/audit.md` → *Floor*), which says a key is misspelled, not that a real one does anything.
   - a **CLI subcommand** — run its `--help`. Early access replies `<feature> is currently in early access` and that is the verdict for this install.
   - a **built-in's behavior** — check what the team's own text claims about it, and correct the claim.
6. **Give every kept entry one verdict** (`SKILL.md` → *The verdicts*). The action verdict here is **Adopt** — the change is small, reversible, and the team's existing doctrine already argues for it. Say which line moves.
7. **Check the floor.** An adopted feature that needs a newer CLI moves README → *Requirements* → the **≥ version** line. Name the version and the feature that forced it.
8. **Record and report.** Rewrite `reviewed.md` → *Claude Code*: the mark to the newest version read, and one line per verdict under its bucket. Then wire every **Adopt** through PM loads `skills/roster/hire.md`, `author.md`, or `learn.md` in the same turn, one at a time, without asking. The user hears only the **Consider** items, each in outcome terms, plus one counted clause for the rest ("plus 3 adopted, 12 declined").

