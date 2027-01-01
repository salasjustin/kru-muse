---
name: break-ui
description: Stress-test a rendered component or screen with realistic data extremes. Compare the usual and worst valid inputs and report observed failures with evidence.
disable-model-invocation: true
---

<!-- Adapted from emilkowalski/skills at 3ee2f06, skills/break-ui, MIT © 2026 Emil Kowalski.
     Keep the report-only workflow, existing preview and synthetic inputs on refresh. -->

# Break UI

Run this on a named component or screen, independently or during visual review. Use the real component in a local preview. Use `${CLAUDE_PLUGIN_ROOT}/skills/local-browser/SKILL.md` for browser controls and proof. If the preview or a safe way to supply data is missing, name the missing piece and mark that case untested.

## Choose values that can reach the screen

Trace each displayed value to its source. Record its type, optionality and limits from the form, schema and API. Include derived labels, counts, media and list length. Flag disagreements separately. A short input limit might still allow a much longer imported record. Where a limit is unknown, label the assumption and choose a plausible value.

Build one synthetic fixture combining the extremes that can coexist. Use the same props, mock or fixture loader as the normal data. Put competing values in the same row when possible. Run mutually exclusive states separately.

| When the component shows | Try |
|---|---|
| Names, labels or identifiers | Empty where allowed, one character, a paragraph, the longest valid unbroken value, expanded translations, emoji alone and in text, mixed directions and tall scripts with accents. Check that similar names remain distinguishable. |
| Money, counts or dates | Zero, the largest formatted amount, negatives where valid, a date near midnight in two supported time zones. Check precision, units and alignment. Expand one status and verify the amounts still share an edge. |
| Optional fields or images | Missing values, a failed image request and extreme aspect ratios. Check fallbacks and reserved space. |
| Collections | Empty, one, typical and ten times typical within the real page limit. Check singular labels, scrolling and the last action. |

## Compare and report

1. Switch between normal and stress data using existing preview controls or repeat the same render with each fixture. Keep the component, styles and viewport fixed. Leave production code and real records untouched.
2. Compare at the actual container width, at 320px, at the widest supported size and at 200% zoom. Include supported locales and themes. During visual review, reuse the same captures for matching cases.
3. Read the values, operate the controls and inspect for clipping, overlap, lost meaning, unexpected scroll and broken fallbacks. Isolate the smallest input combination that reproduces each failure.
4. Report each observed failure once with the input, width, visible effect, evidence, responsible source line when known and smallest proposed fix. List the cases that held and those you could not run. Restore the normal fixture and stop before editing the component.
