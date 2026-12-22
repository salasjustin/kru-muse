# Grilling and planning — the round, persisting, and `planner`

Steps 2.5 and 2.6 of `${CLAUDE_PLUGIN_ROOT}/skills/lead/SKILL.md`. The decision whether to grill stays in `SKILL.md`; this file is what you do once you have decided to, and when the work outgrows one context.

## Step 2.5 — when you grill

**When you do grill, the round is the procedure: `${CLAUDE_PLUGIN_ROOT}/skills/brief/SKILL.md` → *The round*.** The frontier a round at a time, your recommended answer on every question, facts and two-way doors kept off the round entirely. It reads the same there; only the record differs — here it stays **in-session**, feeding Plan and the builders and dying with the session.

**Answers start work; a grill doesn't end in a sign-off.** The grilling skill's closing "confirm shared understanding" doesn't run here: once the answers settle a branch, the work that branch allows is dispatched, and the round carries on over the rest. Only the product calls still open return to the caller.

**A risk or safety net raised in the grill goes to the check, not the round.** An idea whose case is that something could go wrong, or a guard for a rare case, second layer behind a working check, fallback, retry, failover or reconciliation someone proposes takes `${CLAUDE_PLUGIN_ROOT}/skills/lead/references/gates.md` → *Edge-case guards and backup paths*; only what that check sends to the user reaches them.

**Persisting it is `skills/brief/SKILL.md`'s.** Only when the work will span sessions — or `planner` will slice it — ask in outcome terms ("keep this plan past today?"); when the task approves persist, load brief and write. It never blocks building: what the plan can't change is already running.

## Step 2.6 — persist the plan when it outgrows one context (`planner`)

Most work goes straight from grilling/`Plan` to a builder. But when the change **won't fit one context window** — spans many sessions or parallel agents, or you want a durable plan that survives resets — spawn **`planner`** to write the plan of record into the plan store (`plan/<effort>/` under the project root, via `TRACKER.md`):
- **Have a discussed feature, no written spec** → `planner` (to-spec mode) writes the PRD (`spec.md`).
- **Have a plan/spec, need it sliced** → `planner` (to-tickets mode) writes tracer-bullet slices as one file per ticket under `tickets/` (`id`/`status`/`blocked_by` frontmatter, edges by id); you then dispatch the **frontier** (`status != done` tickets whose blockers are all done) to builders one at a time — execution is sequential (one shared store per project, so parallel worktree dispatch would race its state).
- **Too big/foggy to slice up front** → `planner` (wayfinder mode) charts a map + initial **decision tickets** (questions whose resolution is a decision, not build slices); work it one ticket per session, except the research tickets, which the charting session fires off to built-in `/research` subagents in parallel.

`planner` is **AFK** — it synthesizes and publishes, but the human loops stay yours: `planner` reads a written `brief.md`, never a spec-less prompt (`hooks/check-handoff.sh` refuses a `planner` brief that names no `brief.md`), so get one by Step 2.5's persist line, dispatching meanwhile whatever doesn't hang on the plan. Slicing — ticket size, blocking edges, merge/split — is the team's: `planner` publishes it, and the user hears of a ticket only when it changes what ships. Run its **open questions** through the bar and take back the product calls and one-way doors, answering the rest yourself before building. It returns drafts (not published) when a decision is unresolved.
