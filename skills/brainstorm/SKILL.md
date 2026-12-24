---
name: brainstorm
description: Grill an idea like brief does, grounded in the current codebase, and write nothing until the user approves it.
disable-model-invocation: true
---

`brief` without the pen. Same grill, same codebase grounding, **nothing written** until the user approves it — so an idea can be tried on and dropped at no cost.

The invoking task carries the idea. If it names none, return one line asking what to grill.

## Grill

Read `${CLAUDE_PLUGIN_ROOT}/skills/brief/SKILL.md` and run its preamble, §1 and §2 on the idea, read-only: §1's deletions and rewrites wait for persist approval.

**Write nothing** — no repo file, no store entry, no builder dispatched. Every settled answer lives in the session and is the hand-off.

When the frontier is empty, or the PM stops answering, one line: *nothing's saved — say "write the brief" to keep it as a brief, or "park it" to keep it as a todo.*

## Persist

Approval is a user message sent after the grill starts that is exactly `go`, `brief it`, `write the brief` or `persist the brief`; the starting request approves nothing, even one that asks for the brief. `hooks/brainstorm-guard.sh` refuses every write until then, so when approval comes in other words, ask for one of those. `park it` approves too, and runs `skills/todo/SKILL.md` instead of the brief.

On any approval but `park it`, run the brief's §1 writes, then §3 and §4, with the grill's settled answers as `Decisions resolved` — none re-asked. A frontier still open at persist runs as brief rounds first.
