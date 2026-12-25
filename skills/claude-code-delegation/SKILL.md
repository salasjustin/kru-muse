---
name: claude-code-delegation
description: "Delegating work to Claude Code. Use when handing off a build, fix, refactor or review, when choosing cloud or local headless, or before a merge that needs an independent review. Work that stays in this session is out."
user-invocable: false
---

# Delegating to Claude Code

Claude Code (`claude`) runs the work. Choose where that run happens, and hand it a complete brief.

## Where it runs

- **Cloud** (`claude --cloud "<task>"`) for a long or heavy build, a large refactor, a full test suite, or anything that can work from a pushed branch. Attach later with `claude --cloud <session_id or claude.ai/code URL>`, or resume with `--teleport`.
- **Local headless** (`claude -p "<task>"`) for a quick task, or work that needs files only on this machine, a login, a running local app, or a read of a local clone. *A local headless run* below has the command and how to read its result.

When the cloud reports an auth or plan error, run the work locally and review it locally, and report that the cloud needs a claude.ai login.

Done when the place matches the constraint the work actually has: a pushed branch can go to the cloud; a file, login or process that exists only locally stays on the machine.

## The brief

The task states the goal, the constraints, the done-check and the proof to return. That shape is [`reliable-work`](../reliable-work/SKILL.md). Put the done-check last, because the run's final message is what comes back.

For a long step, the brief has the run write a marker file when the step ends and wait for that file. Waiting on `pgrep -f` can match the waiting shell itself and never end.

## A local headless run

Write the brief to a file and run it from a local clone, on its own branch. Keep the brief and the result outside the clone, so neither lands in a commit:

```
env -u ANTHROPIC_API_KEY claude -p --permission-mode acceptEdits --output-format json < <brief file> > <result file>
```

- **Login.** With `-p`, an `ANTHROPIC_API_KEY` in the shell always wins over the subscription login, so `env -u` takes it out. Leave `env -u` off when the run should use the key.
- **Permissions.** Nobody is there to approve a call, so one that needs approval is denied. `acceptEdits` covers file edits and common filesystem commands (`mkdir`, `mv`, `cp`) inside the working directory. Allow every other command the brief needs, such as the test command, with `--allowedTools "Bash(<command> *)"`, or the run stops short of its done-check. The brief says to change files with `Edit` and `Write`, since a patch made from a `python` command needs approval.
- **Protected paths.** `acceptEdits` leaves out writes to `.claude/`, `.husky/`, `.npmrc`, `.mcp.json` and other files that configure tools, and an allow rule in settings does not approve them. Make those edits in this session.
- **Memory.** Runs on one machine share it, so run one heavy job (a full test suite, a build) at a time.
- **Background seats.** The run waits 10 minutes for background subagents after its last turn. Then it stops them, prints a notice on stderr and exits 0, with the text before their reports as its result. For a run that dispatches seats, set `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS` to the longest wait you accept in milliseconds (`0` waits without a limit), and read stderr before you count it as done.

Read the result file before you count the run as done:

- `is_error: true` means the run failed, even when `subtype` is `success`. `.result` holds the failure text; with no `.result`, read `subtype` and `errors`.
- A non-empty `permission_denials` lists calls the run could not make. Allow them and run again, make a protected edit yourself, or report each as a gap.
- When background work started another turn, `.result` holds only the last turn's text, and the earlier answers are in `earlier_results`.
- The result file stays empty until the run exits. Still empty after that, the run never started or was killed, often for memory. A bad flag or argument is named on stderr: fix the command and run again. After a kill, read `git status` and the diff for the work it left on disk, commit that work, then write the next brief from what you read, with a smaller step.

**Kru's own checks.** When the task asks for `/kru:reflect` or `/kru:text-fix`, start each as its own run after the build, `/kru:reflect` first. The slash command is the prompt, and the build's brief stays out of it:

```
CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0 env -u ANTHROPIC_API_KEY claude -p "/kru:reflect <branch>" --permission-mode acceptEdits --allowedTools "Bash(<command> *)" --output-format json < /dev/null > <check result file>
```

The first setting keeps the check's seats running until they report. A check can take longer than one foreground command may, so start it in the background. Commit all the work before each one, the first check's fixes included, because a check reads the branch you name. Only `Reflect: full pass` or `Text-fix: full pass` in the report counts; an `incomplete pass` line, no pass line, or a seat marked `unverified:` is a gap to report.

Done when the result has no error, every denied call is allowed and run again, made by you, or reported, and the done-check's proof is in it.

## Review before merge

Before a merge, run `claude ultrareview [PR number | base branch]` from the clone. It is a cloud-hosted multi-agent review, independent of the builder. Fix each finding, or dismiss it with a reason, and put a short summary of the review in a comment on the merge request.

Done when every finding is fixed or dismissed with a reason, and the summary is in that comment.

## After the run

Stop the local dev servers and processes the run started.

Done when those processes have exited.
