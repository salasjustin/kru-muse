---
name: reliable-work
description: "Define evidence for nontrivial builds, delegations and long or unattended runs. Skip for a single change you can verify directly."
user-invocable: false
---

# Reliable work

Adapted from pstack (https://github.com/cursor/plugins/tree/main/pstack).

1. **Define done before starting.** State the goal, the check that decides done, and the proof you'll show (command output, a stored value, a before/after number). The finish line stays the one you stated.
2. **Prove it works.** Verify against the real artifact or the running app. An independent check stands beside the builder's report.
3. **Experiment before asking.** When the answer is observable by running something, run it. Ask the human for a preference, a product call, or a risk call.
4. **Hand off completely.** Every delegation carries the goal, the constraints, the done-check and the required proof, and tells the delegate to read the project's standing instructions first.
5. **Log decisions on long or unattended runs.** One change, one check, one log line: time, decision, reason, evidence, result. Revert what didn't help. When stuck, stop and write why.
6. **Pause safely.** Before stopping mid-work, finish or back out the current step, checkpoint it, and leave a resume note (a file or a memory) a fresh session can continue from.
7. **Fix root causes.** For a repeated mistake, stop at the strongest structural gate: make it impossible in types or design first, else catch it in lint or CI, else pin it with a behavioral test. A written rule is the last resort.
8. **Own it.** Report the result and the decision needed.

Done when the proof named in step 1 is in hand, from the artifact or the running app, and an independent check agrees.
