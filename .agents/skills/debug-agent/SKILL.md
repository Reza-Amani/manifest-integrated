---
name: debug-agent
description: "Diagnose and fix a specific bug, failed check, or performance regression using runtime evidence, temporary instrumentation, and a regression test when feasible. Use when the user points to an issue to debug."
---

# Debug Agent

Debug one specific issue in the repository that contains the affected code. Prefer runtime evidence to explanations inferred from code alone. Keep the fix and regression test; remove temporary diagnostics after confirmation.

## Required inputs

- **Issue:** Start with something concrete: an issue link, failing test, error, reproduction steps, screenshot, log, or affected file or symbol. If no specific issue is identified, ask for one and for the intended behavior.
- **Intended behavior:** Look for the relevant `*.spec.md` or another authoritative description. A `*.planning.md` or `*.criteria.md` may link to the spec or contain it under `## Spec`. Ask only if the expected behavior is still unclear and the answer would change the fix.
- **Repository:** When several repos are open, identify the one containing the affected code. A template or coordination hub is not the target unless the issue is in that repo.

## 1. Load relevant context

1. Read the repo's root [`AGENTS.md`](../../../AGENTS.md) and [routing rule](../../rules/routing.rule.md). Open the ADRs, rules, `reference/*.ref.md` files (such as subsystem mechanics and `commands.ref.md`), and vocabulary relevant to the affected behavior before digging through code alone. ADRs override references.
2. Read the issue and the authoritative behavior description. If the issue, spec, plan, or code disagrees in a way that changes the scope or intended behavior, show the conflict and resolve it with the user before editing.
3. Check Git status and relevant diffs before editing. Preserve all pre-existing work, including any diagnostics the user added.

## 2. Establish a red-to-green check

Build the fastest check that exercises the real failing path and distinguishes the reported symptom from unrelated failures. Use a focused test, CLI or API check, browser check, captured request or event replay, temporary harness, stress or differential test, bisection, or a controlled run of the program.

Run the check and record the command, inputs, and exact failure. Reproduce the original symptom more than once where practical, then minimise the inputs, configuration, callers, and steps one at a time. For intermittent issues, measure the reproduction rate. For performance regressions, establish a measured baseline before adding probes.

Do not settle on a root cause before you have runtime evidence. If you cannot build a trustworthy check, report what you tried and ask for the specific access, logs, trace, or reproduction needed to proceed.

## 3. Test hypotheses

Rank three to five plausible, falsifiable hypotheses and show the user what evidence would support or rule out each. Proceed unless new information changes the ranking.

1. Pick one hypothesis and state the expected observation.
2. Add the narrowest probe that distinguishes it. Prefer breakpoints, watches, or runtime inspection. When source instrumentation is more useful, use targeted logs, assertions, counters, or timing probes. For performance, prefer a profiler, query plan, or timing harness to broad logging.
3. Run the check, compare the result with the prediction, and reject, refine, or confirm the hypothesis. Change one variable at a time.

Use Cursor Debug Mode's local debug server when available, or the equivalent debugger or local diagnostic sink. If only the user can reproduce the issue, give them exact steps and use the resulting evidence.

Use one unique prefix such as `[DEBUG-a4f2]` for all temporary source markers. Keep an inventory of temporary files and edited hunks, and put disposable working files under `scratch/` when available. Never log secrets, credentials, or unnecessary personal data. Get explicit permission before instrumenting a shared or production environment.

## 4. Fix and verify

1. Where there is a suitable test seam, turn the minimal reproduction into a durable regression test and confirm it fails for the expected reason before changing production behavior. If no suitable seam exists, explain why and validate with the strongest available check.
2. Make the smallest fix consistent with the intended behavior, ADRs, and architecture. Do not weaken existing tests or redefine behavior to make them pass.
3. Verify that the regression test passes, rerun the original unminimised check, and run proportionate checks for adjacent behavior.

## 5. Confirm and clean up

Report the confirmed root cause, the fix, the red-to-green command and results, and any manual reproduction steps. Ask the user to confirm the original issue is resolved before removing temporary diagnostics or reporting completion. If the issue persists, capture the new observation and return to the relevant step.

After confirmation, remove only the temporary edits and files from this run. Search for the **exact** run prefix and verify none of its markers remain. Preserve the fix, durable tests, and pre-existing work; use surgical edits, not a bulk Git restore. If the fix altered documented behavior, commands, or wiring — or if debugging uncovered stale facts or important caveats in an existing `reference/*.ref.md` — proactively update that reference file (and `routing.rule.md` if needed) so future sessions start with accurate docs. Rerun the original check, regression test, and relevant checks after cleanup. Report changed files (including any updated references), validation results, and any remaining limits.
