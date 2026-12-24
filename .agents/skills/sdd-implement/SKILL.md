---
name: sdd-implement
description: "Build and verify a planned coding task or single epic phase from <stem>.planning.md, <stem>.criteria.md, and/or <stem>.spec.md, reproducing red criteria tests when present, enforcing production integrity and strict test protection, and updating affected reference docs on standalone closeout. Use when the user asks to implement a plan, criteria, or spec, build a phase, or invokes /sdd-implement."
---

# SDD Implement

Build and verify one coding task or single epic phase from its `.agents/plans/` artifacts, honoring repo ADRs, production integrity, and protected test contracts. Follow [`sdd-lifecycle.ref.md`](../../reference/sdd-lifecycle.ref.md).

## 1. Resolve Target Repo and Inputs

- **Inputs:** Any combination of `<stem>.planning.md`, `<stem>.criteria.md`, and/or `<stem>.spec.md` (at least one). Reject `<epic>.master.md` as direct input — ask for one named phase (`01-<phase-slug>`). For an epic phase, read `<epic>.master.md` for phase boundaries and verify prerequisite phases are complete without expanding into other phases. Under `sdd-auto`, also read `<stem>.auto.md` to honor chosen Step 2 options.
- **Spec resolution:** Resolve intended behavior from linked/direct `<stem>.spec.md` first, else embedded `## Spec` inside `<stem>.planning.md` or `<stem>.criteria.md`. If two artifacts contradict each other on intended behavior, stop and ask before changing code or planning files.

## 2. Prepare

1. Read target `AGENTS.md` and `.agents/rules/routing.rule.md`, then open **`.agents/rules/testing.rule.md` (when present)** alongside relevant `.agents/adr/*.adr.md`, `.agents/rules/` (including `terms.rule.md` and domain rules), and matching `.agents/reference/*.ref.md` docs before diving into raw source code.
2. Read all present `<stem>.*` artifacts and inspect affected code, tests, verification harnesses, and commands.
3. **If** `<stem>.criteria.md` **exists**, read its `Verification strategy` (or legacy `Pre-implementation test contract`) and follow the chosen proof tiers:
   - **Authored red tests / harness scripts:** Inspect named tests, expected red failures, and deferred `Implement-time test note` items. For agent-runnable red tests, unless implementation already started, run the exact narrow red test command before editing production code to confirm it fails for missing behavior rather than an unrelated baseline defect. If a red test unexpectedly passes beforehand, investigate (already built, non-discriminating, or work started) without forcing it red; stop for user input if it invalidates scope or the contract.
   - **HIL / on-device / human-executed primary:** Honor the recorded hardware/live verification procedures (and wire any planned in-repo HIL scripts); never pad with mock-heavy unit tests as a substitute.
   - **No new automated tests warranted:** Honor the recorded policy rationale; validate via the named static, regression, smoke, or manual checks without inventing unrequested unit tests.
   - **Test-invalidating redesign:** Honor the recorded test-authoring skip; do not invent unplanned replacement tests or silently delete/disable obsolete suites unless approved.
   - **Test pruning candidates:** Review any flagged low-value existing unit tests and ask the user for approval before deleting or consolidating them (under `sdd-auto`, escalate to the main agent).
4. **If no** `<stem>.criteria.md` **exists:** Do not create one or block; verify per `.agents/rules/testing.rule.md` (when present) via relevant build/static checks, existing integration/regression tests, and observable behavioral checks — do not write unrequested unit tests.
5. **Ephemerals:** Put temporary backups, baselines, or comparison outputs strictly under top-level `scratch/<stem>/`, created only when needed. Note any user request to retain them.

## 3. Build

- **With** `<stem>.planning.md`**:** Execute todos in order — smallest coherent change per todo, run the narrowest relevant check or red test, verify before moving on, and defer status/checkbox edits to closeout.
- **Without** `<stem>.planning.md`**:** Research affected modules via references and code, follow existing repo architecture, helpers, and style, and build in small coherent increments against the resolved spec and criteria. Smaller and simpler code is preferred over complex patterns.
- **Deferred tests:** Once an interface or wiring named in an `Implement-time test note` (or legacy `Implement-time unit-test note`) settles, add the specified test cases following `.agents/rules/testing.rule.md` and verify their desired outcomes; if the boundary remains unsuitable under production integrity or `testing.rule.md`, run the note's interim proof and report the residual gap.
- **Production integrity:** Never alter production code solely to ease unit testing or chase coverage (no test-only hooks, widened visibility, mock-only indirection, or coverage-driven refactors). Use existing boundaries or test-side helpers instead; if still blocked, report the alternative proof and residual risk rather than compromising production design.
- **Protected tests and intentional pruning:**
  - **High-level behavioral, integration, contract, and HIL tests** are strongly protected: make them pass through real production behavior and avoid changing them unless the spec/scope changed or the test itself is genuinely broken (explain why and get user approval first).
  - **Unit tests:** Never silently edit or delete a unit test to hide a broken behavior. However, if a pre-existing or criteria-authored unit test has a flaw, broke solely from a clean internal refactor or no-plan boundary adjustment, forces an unnecessarily complex production design over a simpler equivalent, or violates `.agents/rules/testing.rule.md` (mock-heavy glue, redundant with integration/HIL, or sits in a non-unit-tested module), **explain why and propose editing or removing it — revert if the user denies**. No test edit or deletion may go unnoticed.
  - **Pruning low-value tests:** For `Test pruning candidates` recorded in `<stem>.criteria.md` (or low-value unit tests spotted on touched modules that conflict with `testing.rule.md`), present the list and rationale and delete them only once the user approves.
- **Protected planning files:** Never silently edit spec prose, plan requirements/steps; stop and ask if an artifact is wrong or contradictory.

## 4. Verify

- **With** `<stem>.criteria.md`**:** Confirm all runnable criteria red tests are green, run named validation commands in `.agents/rules/testing.rule.md` priority order (static/build/lint → integration/simulator/automated HIL → focused unit tests if any → broader regression checks, skipping broader post-build test runs under `sdd-auto` if declined in Step 2), verify narrative/design requirements against real code/config/docs, and prepare any HIL/on-device/human checks cleanly.
- **Without** `<stem>.criteria.md`**:** Validate against the resolved spec following `.agents/rules/testing.rule.md` (when present) using build/static/lint commands, relevant existing integration or unit tests (unless broader post-build tests were declined under `sdd-auto`), and observable behavioral checks.
- **Production-diff and test-diff audit:** Inspect the diff and remove any production change made in this run that lacks independent production justification. Do not add unrequested unit tests, mock-heavy glue tests, or coverage padding beyond `.agents/rules/testing.rule.md` and `<stem>.criteria.md`.
- **Honest evidence:** Never mark an unrunnable, HIL/on-device, or human-only check as passed — record exact steps, what could not run, and why. If a failure stems from wrong production behavior, fix and rerun until green or genuinely blocked.

## 5. Closeout and Handoff

### Standalone

Proceed only after applicable checks pass (with any unavailable checks explicitly recorded):

1. **Proactive manifest updates:** Update every affected `.agents/reference/*.ref.md` (creating a new `<topic>.ref.md` and adding its `routing.rule.md` row if a lasting subsystem or command surface was added), apply other in-scope manifest updates (`commands.ref.md`, `terms.rule.md`, `routing.rule.md`), fix any affected `.agents/flows/` whose interface or behavior changed and list them, and ask the user before creating or editing an ADR in `.agents/adr/`.
2. **Clean** `scratch/<stem>/`**:** Preserve durable evidence outside scratch first, verify the resolved path is strictly `<target-repo>/scratch/<stem>/`, and delete disposable contents unless the user asked to retain them.
3. **Update status markers:** Update `<stem>.planning.md` YAML `todos` and checkboxes, record truthful verification status in `<stem>.criteria.md` without altering requirements, and (for an epic) mark **only** the matching phase in `<epic>.master.md`.
4. **Report:** List changed files, verification commands and results, updated manifest/flow files, retained scratch (if any), and residual risks. Suggest `sdd-wrapup` next to archive.

### Under `sdd-auto`

Do **not** clean `scratch/<stem>/`, archive, or mark final plan/master completion statuses — leave final status updates, reference/flow updates, and scratch cleanup to `sdd-wrapup` after optional post-implementation tests and pre-wrapup review. Return to the main agent: changed files, a concise design summary (changed interfaces, commands, and behavior for reviewer and `sdd-wrapup`), checks run and results, pending human checks, blockers, and residual risks.
