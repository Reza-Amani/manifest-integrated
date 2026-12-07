---
name: sdd-criteria
description: "Turn a plan, behavioral spec, verbal prompt, or single epic phase into behavioral and narrative acceptance criteria at .agents/plans/<stem>/<stem>.criteria.md (or <epic>/<01-phase-slug>.criteria.md) plus verified pre-implementation red tests using existing test infrastructure, without editing specs, plans, or production code. Use when the user asks for acceptance criteria, pre-implementation red tests, verifiable completion checks, or invokes /sdd-criteria."
---

# SDD Criteria

Turn intended behavior (and optional plan scope) into a plain-language acceptance contract (`<stem>.criteria.md`) plus verified pre-implementation **red** tests where supported. Owns `<stem>.criteria.md` and new pre-implementation tests only — never edit `<stem>.spec.md`, `<stem>.planning.md`, production code, flows, or manifest docs.

## 1. Resolve Target Repo, Inputs, and Spec Source

- **Target repo:** Single open repo → that repo. Two open folders (`manifest-integrated` + another repo) → the other repo. Ambiguous multi-root workspace → ask before writing. Never write another project's criteria or tests inside `manifest-integrated` or a hub/template repo.
- **Coding only:** For repeatable operational procedures, suggest `flow-write` instead of `.agents/plans/`.
- **Inputs:** `<stem>.planning.md`, `<stem>.spec.md`, a verbal prompt, or one named phase from `<epic>.master.md`. Reject a whole `<epic>.master.md` — ask the user to pick one numbered phase first. When both `sdd-plan` and `sdd-criteria` are used, `sdd-plan` runs first.
- **Spec resolution (single source of truth):**
  - **`<stem>.spec.md` exists** (direct or linked from `<stem>.planning.md`): sole behavioral authority. Link to it relatively (and to `<stem>.planning.md` when present); never copy or edit either file. Report blocking contradictions and pause (under `sdd-auto`, escalate to the main agent).
  - **`<stem>.planning.md` exists, no `<stem>.spec.md`:** Build criteria from the plan's embedded `## Spec` section and link to `<stem>.planning.md`; do not write a second spec.
  - **Neither exists (verbal prompt or direct phase):** Ask brief clarifying questions only if too vague to verify safely (reuse settled answers from chat or `<stem>.initial.md` when present), then write a concise plain-language `## Spec` near the top of `<stem>.criteria.md` and build criteria from it.

## 2. Study Manifest and Test Infrastructure

1. Read target `AGENTS.md` and `.agents/rules/routing.rule.md`, then open relevant `.agents/adr/*.adr.md`, `.agents/rules/` (including `terms.rule.md`), and `.agents/reference/*.ref.md` (especially `commands.ref.md` and affected subsystem refs) before inspecting raw code or tests.
2. Inspect the repo's existing test setup: commands, config, nearby integration/E2E/API/CLI and unit tests, fixtures/helpers, layer ownership, relevant suite baseline, and external/environment limits. Note any unit-test limitations flagged in `<stem>.planning.md`.
3. **Production-integrity rule:** Never trade production readability, performance, design integrity, code size, or speed for unit tests or coverage. Never edit production code — no hooks, wider visibility, exports, shims, or test-only paths — and never install a new test framework without user approval.
4. Classify the change and record evidence:
   - **Normal change:** Expressible through existing test architecture without invalidating all or effectively all of the relevant suite.
   - **Test-invalidating redesign:** Deliberately replaces core boundaries so broadly that all or effectively all relevant existing unit tests become obsolete. Do not call merely difficult testing a redesign.
   - **No suitable test infrastructure:** No existing framework or stable automated boundary can express the delta.

## 3. Author and Verify Pre-Implementation Red Tests

Apply strictly by classification and whether `<stem>.planning.md` exists:

- **Normal change WITH `<stem>.planning.md`:** Prefer **integration or high-level tests** through stable public boundaries first. Add a focused **unit test** only for an important remaining behavioral proof gap where planned boundaries and signatures are clear (state the gap it closes; never duplicate integration proof or write one test per function/branch/step).
  - **Per-behavior deferral:** When a needed unit test is premature (internal interface/signature/boundary not yet settled, or testing requires test-only production changes), keep the normal-change classification, do not guess signatures, and add an `Implement-time unit-test note` specifying: deferral reason, required cases and observable outcomes, likely boundary/file if known, unresolved interface decision, interim proof (integration/command/inspection/manual check), and residual coverage gap. If a mandatory coverage gate conflicts, report the blocker rather than weakening the gate.
- **Normal change WITHOUT `<stem>.planning.md` (spec or prompt only):** Write **high-level red tests** (integration, E2E, API, or CLI) if suitable infrastructure exists. **Never write unit tests without a plan**, so `sdd-implement` stays free to design internal module boundaries.
- **Test-invalidating redesign:** Skip pre-implementation test authoring. Name the invalidated suite and reason; keep all behavioral, narrative, build/lint, regression, and manual checks in `<stem>.criteria.md`.
- **No suitable test infrastructure:** Skip test authoring; write precise command-based or manual checks instead.

When authoring tests:
- Derive every assertion from intended post-change behavior; do not add characterization tests freezing old code. Keep preserve-current-behavior in narrative criteria or existing regression commands unless inseparable from the new behavior.
- Cover key normal, boundary, error, permission, and retry/idempotency outcomes concisely using existing fixtures and patterns.
- Run the narrow test command and confirm new tests fail for the expected missing behavior (compile failure on a not-yet-built planned API counts as red). Record exact test paths, command, intended behavior, and red output.
- Separate unrelated baseline failures from intentional red failures; report a blocker if baseline failures prevent reliable proof. If a new test unexpectedly passes, investigate whether it is non-discriminating, already implemented, or based on a stale spec/plan — never manufacture a failure; ask the user if scope changes.

## 4. Write `<stem>.criteria.md`

- **Standalone task:** `.agents/plans/<task>/<task>.criteria.md` (dash-case `<task>`; reuse `<stem>` and its folder if `.spec.md`, `.planning.md`, or `.initial.md` exists; never place loose in `.agents/plans/`).
- **Epic phase:** `.agents/plans/<epic>/<01-phase-slug>.criteria.md` using the exact numbered phase ID from `<epic>.master.md`.
- If `<stem>.criteria.md` already exists, update it in place without discarding valid criteria or recorded evidence.

Keep Markdown prose unwrapped (one line per paragraph). Never write secret values or sensitive data into `.agents/`. Never write vague criteria like "works correctly" or "tests pass" — state input/precondition, action, and observable outcome, or the artifact and exact constraint.

```markdown
# <Title> Criteria

Sources: [`<stem>.spec.md`](<stem>.spec.md) | [`<stem>.planning.md`](<stem>.planning.md)
_(Omit whichever source does not exist. Link `<epic>.master.md` or `<stem>.initial.md` if applicable. If neither `.spec.md` nor `.planning.md` exists, replace this line with a concise plain-language `## Spec` section.)_

## Acceptance criteria

### Behavioral criteria

- [ ] When <precondition/input> and <action>, <observable outcome> — **Proof:** `<test path / command / manual check>`.
- [ ] Cover normal, alternative, boundary, permission, failure, recovery, and preserve-current-behavior scenarios from the spec.

### Narrative and design criteria

- [ ] <Concrete architecture, boundary, compatibility, migration, security, performance, or usability constraint> — **Proof:** code inspection / `<command or manual check>`.
- [ ] Manifest updates applied during implementation/wrap-up: list affected or new `.agents/reference/*.ref.md`, `commands.ref.md`, `terms.rule.md`, `routing.rule.md`, affected `.agents/flows/`, and ADR candidates (or `None.`).

### Pre-implementation test contract

- **Classification:** `Normal change` | `Test-invalidating redesign` | `No suitable test infrastructure` — short evidence.
- **Authored red tests** _(or explicit skip reason + invalidated suite / infrastructure limit)_:
  - `<path/to/test>` — covers <behavior> (if unit test, state distinct gap closed). Command: `<narrow cmd>`. Observed red result: `<exact expected failure>`.
- **Deferred unit tests (`Implement-time unit-test note`):** _(Omit if none.)_
  - `<behavior>`: why premature; required cases and desired observable outcomes; likely boundary/file; unresolved interface decision; interim proof; residual coverage gap.
- **Existing regression commands:** `<commands>` _(listed separately; never presented as proof of the new delta)_.

### Final validation

- **Agent-executable checks:**
  - [ ] `<build / typecheck / lint / migration / integration tests (before unit tests) / regression commands>`
- **Human-required checks:** _(Omit or write `None.` if all checks are agent-executable; pending human checks are never passing evidence.)_
  - [ ] <Exact steps and expected observable result>.
```

## 5. Handoff and Guardrails

- **Standalone:** Report `<stem>.criteria.md` path, classification, authored test paths + narrow red command/result (or skip reason), any `Implement-time unit-test note` entries, and blockers. Suggest `sdd-implement` next without starting implementation.
- **Under `sdd-auto`:** Return the criteria path, classification, authored test paths/commands/red results, deferred notes, human-required checks, and blockers to the main agent without asking for document approval or starting implementation.
- **Strict boundary:** Edit only `<stem>.criteria.md` and new/extended pre-implementation test files. Leave `<stem>.spec.md`, `<stem>.planning.md`, `<stem>.initial.md`, `<epic>.master.md`, production code, flows, and manifest docs byte-for-byte unchanged.
