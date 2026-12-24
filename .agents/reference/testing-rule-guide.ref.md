# Testing Rule Authoring Guide

This guide explains how a **strong (large) model working collaboratively with the human** authors and maintains a target repository's `.agents/rules/testing.rule.md`. The goal is **smarter, higher-signal verification with less friction** — not higher unit-test counts or coverage percentages.

Every coding repository has different failure costs, different real verification environments (integration suites, simulators, HIL rigs, physical devices, staging, or fast manual checks), and different module shapes. Writing one tailored `.agents/rules/testing.rule.md` lets downstream skills (`sdd-criteria`, `sdd-implement`, `sdd-plan`, `sdd-auto`, `debug-code`, `review-changes`, and `pr-ready`) choose the right proof level per change — including deliberately writing **zero unit tests**, writing **zero new automated tests**, prioritizing **HIL or on-device verification**, or **proposing removal of low-value legacy unit tests**.

## Why Default Unit-Testing Habits Fail in Agent-Coded Repos

When agents write most of the code without a project-specific testing policy, they fall back on generic "write unit tests for everything" habits that create high friction and low signal:

- **Mock-heavy tests mirror the implementation instead of proving behavior.** When an agent mocks collaborators and asserts internal calls, the mock encodes the same assumptions as the code it just wrote. The test passes while real wiring, wire protocols, SQL queries, OS paths, hardware registers, or library quirks fail.
- **Internal refactors trigger constant test churn.** Unit tests bound to internal helper signatures break whenever code is simplified, forcing agents to burn turns repairing mocks or twisting production code to satisfy brittle assertions.
- **Pre-implementation unit tests freeze premature internal seams.** Authoring unit tests before code exists locks yesterday's decomposition before the cleanest shape emerges.
- **Low-value tests become permanent anchors.** Because agents treat pre-existing tests as protected contracts, one noisy unit test written months ago drags down every future session touching that module.

The cure is not "never write unit tests." It is deciding **explicitly, per project and per module**, which proof tier gives the highest real confidence per unit of maintenance cost.

## What Unit-Test Value Actually Depends On

Before drafting `.agents/rules/testing.rule.md`, weigh these six dimensions together:

| Dimension | Unit tests add high value when… | Unit tests are mostly wasteful when… |
| --- | --- | --- |
| **1. Higher-level proof (integration, E2E, simulator, HIL, on-device)** | Real environment is slow, scarce, destructive, costly, non-deterministic, or cannot easily inject rare faults (brownout, corrupted packet, flash bit-flip, race, boundary date) — so fast isolated tests cover the fault matrix. | Fast, realistic integration, CLI/API, simulator, or automated HIL tests already exercise the real stack and catch real boundary bugs directly. |
| **2. Pure core vs. glue/orchestration** | The module is pure or deterministic data-in → data-out logic with tricky branching, math, or state transitions: parsers, protocol codecs, state machines, DSP/control math, billing/tax, permission evaluators, safety interlocks, diff/merge engines. | The module is glue, orchestration, thin CRUD/repository wrappers, HAL register sequencing, CLI argument wiring, DTO mappers, UI layout, or thin adapters around third-party APIs. |
| **3. Cost of silent failure (blast radius)** | Bugs can damage hardware, risk safety, lose/corrupt data, lose money, break security/auth boundaries, or break external SDK consumers. | Bugs are cheap, obvious on first run, and easy to fix (solo tools, prototypes, local utilities, internal scripts, visual UI tweaks). |
| **4. Boundary stability vs. churn** | The interface is mature and stable, so input → output tests stay green across internal rewrites. | Internal modules are evolving rapidly; tests belong only at stable outer contracts (CLI, HTTP API, wire protocol, device behavior) or wait until seams settle. |
| **5. Static guarantees already in place** | Dynamic or weakly typed paths where invalid shapes, missing fields, or bad conversions only surface at runtime. | Strict compilers, static types, exhaustive matches, linters, schema validators, or sanitizers (ASan/UBSan) already eliminate that bug class. |
| **6. Mock burden ("Mock Smell" test)** | The unit can be tested with plain data inputs and zero (or trivial pure-data) test doubles, asserting observable outputs only. | Testing requires mocking 2+ collaborators, patching internals, widening visibility, or asserting call counts/order — a clear signal to move up to integration/HIL/device proof or drop the test. |

### Special Note on HIL and On-Device Testing

When a project has a **HIL bench, physical device, or real hardware-backed integration harness**, give it **primary verification authority** over unit tests:

- **Let HIL / on-device / integration prove real behavior:** wiring, timing, hardware/OS/driver interactions, protocols over the real bus, end-to-end state transitions, and regressions on real hardware.
- **Do not fake hardware proof with mocked unit tests:** if an agent cannot flash a board or trigger a bench run itself, writing mock-heavy HAL unit tests creates false confidence and maintenance drag. Treat a **concrete, repeatable HIL or on-device test procedure** (or an in-repo HIL script the human triggers) as first-class acceptance proof.
- **Keep surgical unit tests only for the hard-to-trigger pure core:** protocol framing/CRC, fault-recovery state machines, safety interlocks, calibration/control math, or corrupted-input handling that are painful, slow, or unsafe to exercise exhaustively on live hardware.

## How to Author or Revise `testing.rule.md`

Authoring `.agents/rules/testing.rule.md` is a **high-leverage judgment task**. Always run it with a **strong (large) model working with the human** — never let a small model auto-fill generic testing boilerplate during bootstrap before the codebase and harnesses are real. Revisit the file whenever test friction rises, a new harness (such as a HIL rig or simulator) is added, or real bugs slip past current checks.

### Step 1 — Survey the Repository (Read-Only)

Before asking the human anything, inspect:

1. **Architecture and module map:** read `.agents/reference/*.ref.md`, ADRs, and top-level code directories to identify pure algorithmic cores vs. glue/adapters/HAL/UI layers.
2. **Existing verification surfaces:** check `.agents/reference/commands.ref.md`, build files, CI configs, static analyzers/sanitizers, integration/E2E/CLI suites, simulators, HIL or device-test scripts, manual checklists, and unit test folders.
3. **Actual speed, reliability, and pain:** note which suites run fast locally, which require external services or hardware, and spot existing low-value or mock-heavy unit tests that look like pruning candidates.

### Step 2 — Interview the Human Briefly

Ask concise questions (one topic at a time or one compact grouped prompt, always with a recommended answer inferred from Step 1) only for what files cannot reveal:

1. **Failure sensitivity:** Which failures actually hurt (safety, hardware damage, data loss, money, security, external users), and which parts are low-risk?
2. **Real verification environments:** What integration, simulator, HIL, on-device, or staging setups exist? Which can agents run locally vs. which must the human execute?
3. **Current test friction and pruning appetite:** Which existing unit tests waste time or break on clean refactors? Should agents proactively propose deleting low-value unit tests in modules where higher-level proof is stronger?
4. **Hard constraints:** Are there external CI gates, compliance requirements, or mandatory coverage floors that cannot be relaxed?

### Step 3 — Write a Short, Binding `.agents/rules/testing.rule.md`

Keep the finished rule **1–2 pages max**, concrete, and opinionated. Name **real directories, real harnesses, and real commands** (or link to `.agents/reference/commands.ref.md`). Vague essays ("write good tests where appropriate") cause midsize models in `sdd-criteria` to revert to generic unit-test bloat.

Include these seven sections (dropping only what truly does not apply):

1. **Verification Hierarchy (Priority Order):** Ranked list of proof tiers available in this repo — from highest-signal to lowest — noting who executes each tier (agent vs. human) and what lower tiers must not duplicate.
2. **Module / Layer Test Map:** Concrete table mapping repo paths or subsystems to their required proof tier (including explicit **"No unit tests"** rows!).
3. **Unit-Test Bar and Banned Anti-Patterns:** Exact conditions a unit test must meet to earn its place, plus explicit bans (mock-heavy glue tests, mirroring internal calls, testing compiler-guaranteed types, coverage chasing).
4. **When Zero New Automated Tests Is Expected:** Explicit list of change types where static checks, existing suites, or direct smoke/device checks suffice without adding any new automated test.
5. **Pre-Implementation vs. Implement-Time Timing:** Which stable outer boundaries allow pre-implementation red tests in `sdd-criteria`, and which tests (especially pure-core unit tests) should be deferred to implementation time or skipped.
6. **HIL / On-Device / Human-Only Verification Standard:** Exact format required when hardware or human execution is the primary proof (setup, build/flash/run commands, stimulus, observable measurements/logs, pass/fail thresholds), and the explicit rule never to substitute fake mocked unit tests for hardware checks.
7. **Test Protection and Pruning Policy:** Separate **high-level behavioral/integration/HIL contract tests** (strongly protected; never weaken to mask a bug) from **low-value, mock-heavy, or obsolete unit tests** (actively flag and propose removal or replacement with user approval; never silently delete to hide a failure).

### Step 4 — Wire Into Routing

Add `.agents/rules/testing.rule.md` to `.agents/rules/routing.rule.md` under **Rules → Read when triggered**, for example:

```markdown
- Planning, writing acceptance criteria, implementing, debugging, or reviewing code or tests → [`testing.rule.md`](testing.rule.md)
```

Do not put `testing.rule.md` in `Always read` unless the repo is purely coding and every session touches code or tests; keeping it triggered avoids loading it on non-coding or operational-flow sessions.

## Example `testing.rule.md`

Below is a complete, realistic example for a fictional **embedded motor-controller firmware + host CLI** repository with a HIL bench. Copy and adapt its structure — never copy its fictional paths, tools, or thresholds verbatim into a target repo.

```markdown
# Testing Policy

This rule governs how agents choose, write, run, and prune tests in this repository. Our goal is **high-signal proof on real boundaries with minimal maintenance friction**, not unit-test coverage numbers. Zero unit tests — or zero new automated tests — is a valid outcome whenever a higher-priority proof tier already covers the risk.

Commands for each tier live in [`commands.ref.md`](../reference/commands.ref.md).

## 1. Verification Hierarchy (Priority Order)

Choose the **highest applicable tier** that proves the intended behavior. Do not duplicate proof at a lower tier unless that lower tier covers a concrete fault or edge-case matrix the higher tier cannot practically exercise.

1. **Static and build checks (always, agent-run):** Strict C/C++ warnings (`-Wall -Wextra -Werror`), firmware size/RAM budget check, host CLI typecheck/lint, and ASan/UBSan on host-compiled targets. Never write tests for invariants the compiler already enforces.
2. **HIL bench suite (primary system proof, human-triggered or bench-runner):** Real MCU flashing and closed-loop actuator/sensor scenarios in `tests/hil/`. Authoritative proof for timing, CAN bus framing on the wire, driver/HAL behavior, watchdog recovery, and end-to-end command handling.
3. **On-device smoke / bench check (human-run when no HIL scenario exists):** Structured manual verification on a dev board (exact flash command, stimulus, scope/log observation, pass/fail criteria). First-class proof — never replace with mocked HAL unit tests.
4. **Host simulator & CLI integration tests (agent-run):** Real host CLI against the simulated controller process in `tests/integration/`. Primary automated agent loop for protocol handshakes, CLI UX, config parsing, and multi-step command flows.
5. **Focused pure-core unit / property tests (agent-run, selective only):** Fast, zero-mock table-driven or property tests in `tests/unit/` strictly for high-risk algorithmic or fault-handling logic listed in Section 2.

## 2. Module / Layer Test Map

| Path / Subsystem | Primary Proof | Unit Tests? | Notes |
| --- | --- | --- | --- |
| `source/firmware/safety/` (interlocks, thermal/current cutoffs, fault state machine) | HIL bench + focused unit/property tests | **Yes (selective)** | Unit/property tests cover fault combinations and boundary limits unsafe or slow to trigger on live hardware. |
| `source/shared/protocol/` (wire framing, CRC, binary serialization) | Host integration + focused unit/property tests | **Yes (selective)** | Pure data-in/data-out; table-driven tests for malformed, truncated, and corrupted frames. |
| `source/firmware/control/` (PID/FOC math, calibration filters) | HIL bench + numeric unit tests | **Yes (selective)** | Test numeric stability, saturation, and NaN/overflow clamping on host; let HIL prove closed-loop dynamics. |
| `source/firmware/hal/` and `drivers/` (SPI, CAN, PWM, GPIO, flash wrappers) | HIL bench or on-device check | **No unit tests** | Mocking hardware registers tests our guesses about silicon; prove on real hardware. |
| `source/firmware/app/` (main loop wiring, task scheduling glue) | HIL bench / on-device check | **No unit tests** | Prove real scheduling and timing on hardware or simulator. |
| `source/host/cli/` (argument parsing, formatting, subcommand wiring) | Host CLI integration tests (`tests/integration/`) | **No unit tests** | Exercise real CLI binary end-to-end; do not unit-test arg parsers or thin wrappers. |
| `scripts/` (dev/flash/release helpers) | Build/lint + safe dry-run or smoke check | **No unit tests** | Keep scripts small and verify directly. |

## 3. Unit-Test Bar and Banned Anti-Patterns

A unit test is allowed **only** when **all** of the following hold:

- The module sits in a **Yes (selective)** row of Section 2 (or the user explicitly asks for one).
- The test proves a tricky invariant, numeric boundary, state transition, or malformed-input failure mode that integration or HIL tests cannot exhaustively cover cheaply.
- The test uses **plain data inputs and zero mocks** (at most a tiny in-memory fake value object).

**Banned anti-patterns (never add; flag in review):**

- Mocking HAL registers, bus drivers, sockets, filesystem wrappers, or 2+ internal collaborators.
- Asserting internal helper call counts, call order, or private state instead of observable outputs.
- Writing one unit test per function, getter, wrapper, enum mapping, or branch to chase coverage.
- Altering production code (hooks, widened visibility, mock-only interfaces, extra indirection) solely to enable a unit test.

## 4. When Zero New Automated Tests Is Expected

Write **no new automated tests** (use static/build checks, existing regression suites, and concise manual or on-device verification criteria instead) when:

- The change is confined to a **No unit tests** module and an existing HIL or integration test already covers the contract.
- The change is a pure internal refactor, logging/telemetry tweak, config/build adjustment, or helper script with low failure cost and direct observable verification.
- The only real proof is physical observation on the bench (oscilloscope trace, thermal behavior, mechanical motion) — document the exact bench check in `<stem>.criteria.md` instead.

## 5. Pre-Implementation vs. Implement-Time Timing

- **Pre-implementation red tests (`sdd-criteria`):** Allowed for stable outer boundaries — host CLI/simulator integration tests (`tests/integration/`) and runnable HIL scenario scripts (`tests/hil/`) when the external contract is fixed by the spec.
- **Pure-core unit tests:** Prefer deferring to implementation time via an `Implement-time test note` unless the exact pure function signature is already stable in existing code. Never write pre-implementation unit tests without a plan.

## 6. HIL and On-Device Verification Standard

Whenever a criterion requires HIL or on-device execution that the agent cannot run autonomously:

- Treat it as **first-class acceptance proof** in `<stem>.criteria.md` — never fabricate mocked unit tests to look "green."
- Record: exact build/flash command, board/rig preconditions, input stimulus or HIL script command, observable measurement or log pattern, and explicit pass/fail threshold.
- Keep the check unchecked until the human reports the observed result.

## 7. Test Protection and Pruning Policy

- **Strongly protected (behavioral contracts):** Existing `tests/hil/` and `tests/integration/` tests, plus pure-core safety/protocol tests, are protected contracts. Make them pass through real production behavior; ask the user with a clear explanation before changing any of them.
- **Pruning low-value unit tests (encouraged with approval):** Never silently edit or delete any test to hide a broken behavior. However, if a touched module contains legacy unit tests that sit in a **No unit tests** row, rely on heavy mocking, break solely from a clean internal refactor, or duplicate existing HIL/integration proof, **flag them explicitly and propose removing or consolidating them** for user approval (reverting if declined).
```

## Adapting `testing.rule.md` to Other Project Archetypes

Use the same seven-section skeleton, adjusting the verification hierarchy and module map to the project's reality:

| Project archetype | Typical primary proof | Where unit tests earn their keep | Typical "No unit tests" zones |
| --- | --- | --- | --- |
| **Embedded / hardware / robotics** | HIL bench, on-device smoke, simulator | Safety interlocks, protocol codecs/CRCs, control/DSP math, fault state machines | HAL/driver wrappers, pin/peripheral init, main-loop glue, host CLI wiring |
| **Web / backend API / data service** | Real HTTP/RPC + real DB (test container or local SQLite/Postgres) integration tests; schema/migration checks | Complex pricing/tax/billing math, permission/policy engines, parsers, scheduling/conflict resolvers | Thin controllers/routes, ORM/repository CRUD wrappers, DTO mappers, middleware/DI wiring |
| **Pure library / compiler / SDK** | Public-API behavioral tests, property-based/fuzz tests, golden/snapshot corpus tests | Public contract + tricky internal algorithms (kept mock-free) | Trivial type aliases, re-exports, thin facade wrappers |
| **Solo internal tool / prototype / UI-heavy app** | Strict typecheck/build/lint, real CLI/browser smoke run, structured manual checks | Only genuinely subtle parsing or financial/data-integrity rules (often zero unit tests overall) | UI components/layout, glue scripts, rapidly churning modules, external API adapters |
