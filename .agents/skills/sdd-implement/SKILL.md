---
name: sdd-implement
description: "Build and verify a planned coding task or single epic phase from <stem>.planning.md, <stem>.criteria.md, and/or <stem>.spec.md, reproducing red criteria tests when present, enforcing production integrity and strict test protection, and updating affected reference docs on standalone closeout. Use when the user asks to implement a plan, criteria, or spec, build a phase, or invokes /sdd-implement."
---

# SDD Implement

Build and verify one coding task or single epic phase from its `.agents/plans/` artifacts, honoring repo ADRs, production integrity, and protected test contracts. Follow [`sdd-lifecycle.ref.md`](../../reference/sdd-lifecycle.ref.md).

## 1. Resolve Target Repo and Inputs

- **Target repo:** Single open repo → that repo. Two open folders (`manifest-integrated` + another repo) → the other repo. Ambiguous multi-root workspace → ask before editing. Never edit a template or hub repo for another project's task.
- **Inputs:** Any combination of `<stem>.planning.md`, `<stem>.criteria.md`, and/or `<stem>.spec.md` (at least one). Reject `<epic>.master.md` as direct input — ask for one named phase (`01-<phase-slug>`). For an epic phase, read `<epic>.master.md` for phase boundaries and verify prerequisite phases are complete without expanding into other phases. Under `sdd-auto`, also read `<stem>.auto.md` to honor chosen Step 2 options.
- **Spec resolution:** Resolve intended behavior from linked/direct `<stem>.spec.md` first, else embedded `## Spec` inside `<stem>.planning.md` or `<stem>.criteria.md`. If two artifacts contradict each other on intended behavior, stop and ask before changing code or planning files.

## 2. Prepare

1. Read target `AGENTS.md` and `.agents/rules/routing.rule.md`, then open relevant `.agents/adr/*.adr.md`, `.agents/rules/` (including `terms.rule.md` and domain rules), and matching `.agents/reference/*.ref.md` docs before diving into raw source code.
2. Read all present `<stem>.*` artifacts and inspect affected code, tests, and commands.
3. **If `<stem>.criteria.md` exists**, read its `Pre-implementation test contract` and follow its classification (if the classification is missing, stop and recommend rerunning `sdd-criteria`):
   - **Normal change:** Inspect named red tests, expected red failures, deferred `Implement-time unit-test note` items, and per-behavior production-integrity fallbacks. Unless implementation already started, run the exact narrow red test command before editing production code to confirm it fails for missing behavior rather than an unrelated baseline defect. If a red test unexpectedly passes beforehand, investigate (already built, non-discriminating, or work started) without forcing it red; stop for user input if it invalidates scope or the contract.
   - **Test-invalidating redesign:** Honor the recorded test-authoring skip; do not invent unplanned replacement tests or silently delete/disable obsolete suites unless in scope.
   - **No suitable test infrastructure:** Honor the recorded limitation and non-unit proof; never install a test framework without user approval.
4. **If no `<stem>.criteria.md` exists:** Do not create one or block; verify via relevant existing tests, build/lint commands, and behavioral checks.
5. **Ephemerals:** Put temporary backups, baselines, or comparison outputs strictly under top-level `scratch/<stem>/`, created only when needed. Note any user request to retain them.

## 3. Build

- **With `<stem>.planning.md`:** Execute todos in order — smallest coherent change per todo, run the narrowest relevant check or red test, verify before moving on, and defer status/checkbox edits to closeout.
- **Without `<stem>.planning.md`:** Research affected modules via references and code, follow existing repo architecture, helpers, and style, and build in small coherent increments against the resolved spec and criteria.
- **Deferred unit tests:** Once an interface named in an `Implement-time unit-test note` settles, add the specified unit cases and verify their desired outcomes; if the boundary remains unsuitable under production integrity, run the note's interim proof and report the residual gap.
- **Production integrity:** Never alter production code solely to ease unit testing or chase coverage (no test-only hooks, widened visibility, mock-only indirection, or coverage-driven refactors). Use existing boundaries or test-side helpers instead; if still blocked, report the alternative proof and residual risk rather than compromising production design.
- **Protected tests (strict):** Treat all pre-existing and criteria-authored tests as a protected contract and make them pass strictly through production behavior. If any pre-existing or criteria-authored test must change (test flaw, no-plan boundary adjustment, or scope change), **stop, explain why, and obtain user permission** (or escalate to the main agent under `sdd-auto`) before modifying it.
- **Protected planning files:** Never silently edit spec prose, plan requirements/steps, or criteria requirements/test contracts; stop and ask if an artifact is wrong or contradictory.

## 4. Verify

- **With `<stem>.criteria.md`:** Confirm all criteria red tests are green, run named validation commands and feasible manual checks, verify narrative/design requirements against real code/config/docs, execute recorded fallbacks and size/timing checks, and run broader regression checks when required (skipping broader post-build test runs under `sdd-auto` if declined in Step 2).
- **Without `<stem>.criteria.md`:** Validate against the resolved spec using relevant existing tests (unless broader post-build tests were declined under `sdd-auto`), build/lint commands, and observable behavioral checks.
- **Production-diff audit:** Inspect the production diff and remove any change made in this run that lacks independent production justification. Do not add unrequested unit tests beyond criteria-derived or deferred-note cases unless asked.
- **Honest evidence:** Never mark an unrunnable or human-only check as passed — record what could not run and why. If a failure stems from wrong production behavior, fix and rerun until green or genuinely blocked.

## 5. Closeout and Handoff

### Standalone

Proceed only after applicable checks pass (with any unavailable checks explicitly recorded):

1. **Proactive manifest updates:** Update every affected `.agents/reference/*.ref.md` (creating a new `<topic>.ref.md` and adding its `routing.rule.md` row if a lasting subsystem or command surface was added), apply other in-scope manifest updates (`commands.ref.md`, `terms.rule.md`, `routing.rule.md`), fix any affected `.agents/flows/` whose interface or behavior changed and list them, and ask the user before creating or editing an ADR in `.agents/adr/`.
2. **Clean `scratch/<stem>/`:** Preserve durable evidence outside scratch first, verify the resolved path is strictly `<target-repo>/scratch/<stem>/`, and delete disposable contents unless the user asked to retain them.
3. **Update status markers:** Update `<stem>.planning.md` YAML `todos` and checkboxes, record truthful verification status in `<stem>.criteria.md` without altering requirements, and (for an epic) mark **only** the matching phase in `<epic>.master.md`.
4. **Report:** List changed files, verification commands and results, updated manifest/flow files, retained scratch (if any), and residual risks. Suggest `sdd-wrapup` next to archive.

### Under `sdd-auto`

Do **not** clean `scratch/<stem>/`, archive, or mark final plan/master completion statuses — leave final status updates, reference/flow updates, and scratch cleanup to `sdd-wrapup` after optional post-implementation tests and pre-wrapup review. Return to the main agent: changed files, a concise design summary (changed interfaces, commands, and behavior for reviewer and `sdd-wrapup`), checks run and results, pending human checks, blockers, and residual risks.
