---
name: sdd-criteria
description: "Turn a plan, behavioral spec, verbal prompt, or single epic phase into behavioral and narrative acceptance criteria at .agents/plans/<stem>/<stem>.criteria.md (or <epic>/<01-phase-slug>.criteria.md) plus the highest-value verification checks guided by .agents/rules/testing.rule.md — integration, simulator, HIL/on-device procedures, targeted pure-core unit tests only where justified, or zero new automated tests — without editing specs, plans, or production code. Use when the user asks for acceptance criteria, verification strategy, pre-implementation red tests, verifiable completion checks, or invokes /sdd-criteria."
---

# SDD Criteria

Turn intended behavior (and optional plan scope) into a plain-language acceptance contract (`<stem>.criteria.md`) plus the **highest-value verification checks** guided by `.agents/rules/testing.rule.md` (when present) — preferring real integration, simulator, HIL, or on-device proof over unit tests, writing pre-implementation **red** automated tests only where they add durable signal, and accepting zero unit tests (or zero new automated tests) when justified. Owns `<stem>.criteria.md` and newly authored pre-implementation tests or HIL/harness scripts only — never edit `<stem>.spec.md`, `<stem>.planning.md`, production code, existing tests, flows, or manifest docs.

## 1. Resolve Target Repo, Inputs, and Spec Source

- **Inputs:** `<stem>.planning.md`, `<stem>.spec.md`, a verbal prompt, or one named phase from `<epic>.master.md`. Reject a whole `<epic>.master.md` — ask the user to pick one numbered phase first. When both `sdd-plan` and `sdd-criteria` are used, `sdd-plan` runs first.
- **Spec resolution (single source of truth):**
  - `<stem>.spec.md` **exists** (direct or linked from `<stem>.planning.md`): sole behavioral authority. Link to it relatively (and to `<stem>.planning.md` when present); never copy or edit either file. Report blocking contradictions and pause (under `sdd-auto`, escalate to the main agent).
  - `<stem>.planning.md` **exists, no** `<stem>.spec.md`**:** Build criteria from the plan's embedded `## Spec` section and link to `<stem>.planning.md`; do not write a second spec.
  - **Neither exists (verbal prompt or direct phase):** Ask brief clarifying questions only if too vague to verify safely (reuse settled answers from chat or `<stem>.initial.md` when present), then write a concise plain-language `## Spec` near the top of `<stem>.criteria.md` and build criteria from it.

## 2. Study Manifest, Testing Policy, and Verification Setup

1. Read target `AGENTS.md` and `.agents/rules/routing.rule.md`, then open **`.agents/rules/testing.rule.md` (when present)** alongside relevant `.agents/adr/*.adr.md`, `.agents/rules/` (including `terms.rule.md`), and `.agents/reference/*.ref.md` (especially `commands.ref.md` and affected subsystem refs) before inspecting raw code or tests.
   - **When `.agents/rules/testing.rule.md` exists:** Treat it as the binding policy for verification hierarchy, module-level test expectations, unit-test bar, banned anti-patterns, test timing, HIL/on-device verification standards, and test-pruning policy.
   - **When `.agents/rules/testing.rule.md` does not exist:** Apply value-first defaults — prioritize real integration, E2E, API, CLI, simulator, HIL, or on-device proof over unit tests; write unit tests only for non-trivial pure logic/invariants with little or no mocking; never write mock-heavy glue tests or chase coverage; accept zero unit tests (or zero new automated tests) when static checks, existing suites, or direct smoke/device checks cover the risk. Note in the handoff that authoring `.agents/rules/testing.rule.md` (per `.agents/reference/testing-rule-guide.ref.md`) with a strong model will tailor future runs.
2. Inspect **all** available verification surfaces in the repo: build/typecheck/lint/sanitizer commands, integration/E2E/API/CLI suites, simulators, HIL or on-device harnesses and scripts, existing unit tests, fixtures/helpers, baseline health, and hardware/environment limits. Note verification considerations or test-pruning hints flagged in `<stem>.planning.md`.
3. **Production-integrity rule:** Never trade production readability, performance, design integrity, code size, or speed for tests or coverage. Never edit production code — no hooks, wider visibility, exports, shims, or test-only paths — and never install a new test framework without user approval.
4. **Select the verification strategy** per `.agents/rules/testing.rule.md` (a single task may combine tiers across different criteria, e.g., an integration test for CLI wiring, a pure-core unit test for a parser, and a HIL check for hardware timing):
   - **Automated proof (pre-implementation red):** One or more criteria warrant automated tests through a stable, runnable boundary (integration, E2E, API, CLI, simulator, automated HIL, or a clearly justified pure-core unit/property test).
   - **Automated proof (deferred to implementation):** Automated proof is warranted per `testing.rule.md`, but internal boundaries, signatures, or wiring are not settled enough to write red tests pre-implementation without guessing or freezing internal design; record an `Implement-time test note` instead.
   - **HIL / on-device / human-executed primary:** Per `testing.rule.md`, the authoritative proof runs on a HIL rig, physical device, or live environment the agent cannot execute autonomously. Treat it as **first-class proof** (exact setup, build/flash/run command, inputs/stimuli, observable measurements/logs, pass/fail thresholds — plus in-repo HIL script updates when applicable); never substitute mock-heavy unit tests.
   - **No new automated tests warranted:** Per `testing.rule.md` (or low-risk glue/wrapper/UI/config/script work already covered by static checks, existing regression suites, or a direct smoke/manual check). State the rationale clearly — zero new automated tests (or zero unit tests) is a normal, healthy outcome.
   - **Test-invalidating redesign:** Core boundaries are deliberately replaced so broadly that all or effectively all relevant existing tests become obsolete (do not call merely difficult testing a redesign). Skip pre-implementation test authoring, name invalidated suites, and keep behavioral, narrative, build/lint, integration/HIL, and manual checks.

## 3. Select and Author Verification Checks

Follow the verification hierarchy in `.agents/rules/testing.rule.md` (or value-first defaults when absent):

- **Higher-level realistic boundaries first:** When automated proof is warranted and suitable infrastructure exists, prefer **integration, E2E, API, CLI, simulator, or automated HIL tests** through stable public boundaries. Do not duplicate that proof with lower-level unit tests.
- **HIL / on-device / live-environment proof as first-class checks:** When hardware or live-environment verification is available and authoritative per `testing.rule.md`, give it primary attention in `<stem>.criteria.md`. Write crisp, repeatable procedures (exact commands, board/rig preconditions, inputs/stimuli, measurements or log assertions, pass/fail criteria). Author or extend runnable in-repo HIL/device harness scripts when the repo maintains them and the external contract is settled.
- **Unit / property tests — high bar only:** Author a focused unit or property test **only** when **all** of the following hold:
  1. `<stem>.planning.md` exists (**never write unit tests without a plan**, so `sdd-implement` stays free to design internal module boundaries).
  2. `.agents/rules/testing.rule.md` allows unit tests for the touched module (or, if absent, the logic is non-trivial pure math, parsing/codec, state machine, or critical invariant that higher-level tests cannot cheaply cover exhaustively).
  3. The test uses plain data inputs with **zero or trivial mocking** (never mock multiple collaborators, HAL/hardware registers, DB/API wrappers, or assert internal call order/counts; never write one test per function/branch/wrapper or chase coverage).
  4. The target signature and boundary are already clear and unlikely to simplify during implementation — otherwise **defer** via an `Implement-time test note` specifying deferral reason, required cases and observable outcomes, likely boundary/file, unresolved interface decision, and interim proof. If a mandatory CI/coverage gate conflicts with production integrity, report the blocker rather than weakening the gate.
- **Zero unit tests / zero new automated tests:** Do not invent tests just to fill a section. If higher-level tests, HIL/on-device checks, static checks, or existing regression suites already prove the change proportionally, skip authoring new automated tests and state why.
- **Test-pruning scan (read-only proposal):** While inspecting touched modules, if you find existing unit tests that violate `.agents/rules/testing.rule.md` (sit in a "no unit tests" module, rely on heavy mocking, mirror internals, or duplicate existing integration/HIL proof), list them under **Test pruning candidates (requires user approval)** in `<stem>.criteria.md` with file path and reason. Never edit or delete existing tests during `sdd-criteria`.

When authoring runnable pre-implementation red tests:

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

- [ ] When <precondition/input> and <action>, <observable outcome> — **Proof:** `<integration/HIL/device procedure / unit test path / command / manual check>`.
- [ ] Cover normal, alternative, boundary, permission, failure, recovery, and preserve-current-behavior scenarios from the spec.

### Narrative and design criteria

- [ ] <Concrete architecture, boundary, compatibility, migration, security, performance, or usability constraint> — **Proof:** code inspection / `<command or manual check>`.
- [ ] Manifest updates applied during implementation/wrap-up: list affected or new `.agents/reference/*.ref.md`, `commands.ref.md`, `terms.rule.md`, `routing.rule.md`, affected `.agents/flows/`, and ADR candidates (or `None.`).

### Verification strategy

- **Testing policy:** [`.agents/rules/testing.rule.md`](../../rules/testing.rule.md) _(or `Default value-first heuristics — no testing.rule.md present`)_.
- **Strategy & proof tiers:** `<Automated red | Deferred to implementation | HIL/on-device/human primary | No new automated tests | Test-invalidating redesign (may combine tiers)>` — concise rationale grounded in `testing.rule.md` (explicitly state why unit tests or new automated tests were omitted when omitted).
- **Authored red tests / harness scripts:** _(or explicit skip reason + invalidated suite / policy rationale)_
  - `<path/to/test>` — tier (`integration` | `simulator` | `HIL script` | `pure-core unit`), covers `<behavior>` (if unit test, state distinct gap closed beyond higher tiers). Command: `<narrow cmd>`. Observed red result: `<exact expected failure or "run on HIL/device during verification">`.
- **Deferred tests (`Implement-time test note`):** _(Omit if none.)_
  - `<behavior>`: tier; why deferred; required cases and desired observable outcomes; likely boundary/file; unresolved interface decision; interim proof.
- **HIL / on-device / human verification procedures:** _(Omit or write `None.` When present, treat as first-class proof: exact setup/preconditions, build/flash/run command, inputs/stimuli, observable measurements/logs, and pass/fail thresholds.)_
- **Test pruning candidates (requires user approval):** _(Omit if none.)_
  - `<path/to/existing/test>` — why it violates `testing.rule.md` (mock-heavy glue, non-unit-tested module, redundant with integration/HIL, or obsolete) and recommended action (`remove` | `replace with integration/HIL`).
- **Existing regression and static checks:** `<commands>` _(listed separately; never presented as proof of the new delta)_.

### Final validation

- **Agent-executable checks (in `testing.rule.md` priority order):**
  - [ ] `<build / typecheck / lint / sanitizers / integration or simulator tests / automated HIL / focused unit tests (if any) / regression commands>`
- **HIL / on-device / human-required checks:** _(Omit or write `None.` if all checks are agent-executable; pending human/device checks are never passing evidence.)_
  - [ ] <Exact setup, command/stimulus, and expected observable result>.
```

## 5. Handoff and Guardrails

- **Standalone:** Report `<stem>.criteria.md` path, chosen verification strategy and proof tiers (including any intentional omission of unit tests), authored test/script paths + narrow red command/result (or skip reason), any `Implement-time test note` entries, HIL/on-device procedures, test pruning candidates (if any), blockers, and (if `.agents/rules/testing.rule.md` was absent) a brief note that authoring one per `.agents/reference/testing-rule-guide.ref.md` will tailor future runs. Suggest `sdd-implement` next without starting implementation.
- **Under** `sdd-auto`**:** Return the criteria path, verification strategy, authored test paths/commands/red results, deferred notes, HIL/on-device/human checks, test pruning candidates, and blockers to the main agent without asking for document approval or starting implementation.
- **Strict boundary:** Edit only `<stem>.criteria.md` and newly authored pre-implementation test or HIL harness files. Leave `<stem>.spec.md`, `<stem>.planning.md`, `<stem>.initial.md`, `<epic>.master.md`, production code, pre-existing tests, flows, and manifest docs byte-for-byte unchanged.
