# Spec-Driven Development (SDD) Lifecycle

This reference defines how coding work moves from user intent to shipped, documented code in an integrated repository. Every pre-implementation artifact is optional, so you run only the stages a task actually warrants while keeping clear boundaries between stages.

A quick coding change that needs no exploration, spec, plan, or criteria file creates nothing under [`.agents/plans/`](../plans/). Invoking any `sdd-*` skill opens a dedicated dash-case folder under `.agents/plans/<task>/` (or `.agents/plans/<epic>/`), and all files for that work live inside that folder; see [`plans/README.md`](../plans/README.md). The lighter, self-contained [`code-auto`](../skills/code-auto/SKILL.md) also opens one, holding only `<task>.auto.md`.

## Artifacts and Roles

| File | Created by | Required? | Purpose |
| --- | --- | --- | --- |
| `<stem>.initial.md` | `sdd-explore` (or user / `sdd-epic`) | Optional (epics always keep `<epic>.initial.md`) | Pre-spec coding exploration notes: starting thoughts, current codebase reality and flaws (when applicable), highlighted and agreed points, ruled-out ideas, technical/scientific/prior-art findings, and open questions |
| `<epic>.master.md` | `sdd-epic` | Epics only | High-level epic outcome, architecture, boundaries, and numbered independent phases (`01-<phase-slug>`) |
| `<stem>.spec.md` | `sdd-spec` (or `sdd-auto`) | Optional | Plain-language intended behavior and scenarios |
| `<stem>.planning.md` | `sdd-plan` | Optional | Cursor Plan Mode implementation steps; links to `<stem>.spec.md` or embeds `## Spec` |
| `<stem>.criteria.md` | `sdd-criteria` | Optional | Behavioral and narrative acceptance criteria plus verification strategy (guided by `testing.rule.md`: integration/simulator/HIL/on-device procedures, targeted pure-core unit tests only where justified, or zero new automated tests); links to spec source or embeds `## Spec` |
| `<stem>.auto.md` | `sdd-auto` or `code-auto` | Their runs only | `sdd-auto`: orchestration checkpoint with chosen stages, delegation log, review findings, and pending human checks. `code-auto`: the small task's spec, optional plan and review, and run log (its header names `code-auto`) |

For a standalone task or newly explored feature, `<stem>` matches the folder name (`.agents/plans/<stem>/<stem>.*` — a future session turns `<stem>.initial.md` into `<stem>.spec.md` or `<stem>.master.md`). For an epic phase, `<stem>` is the exact numbered phase ID from `<epic>.master.md` inside the epic folder (`.agents/plans/<epic>/<01-phase-slug>.*`).

Each artifact has one job: the **initial** file captures **open-ended discovery before a clear vision exists**, the **spec** states **what should happen**, the **plan** states **how to build it**, and **criteria** state **how to prove it works**. Even when a stage is skipped, keep those roles distinct rather than mixing implementation steps into specs or test assertions into plans.

## Spec Resolution (Single Source of Truth)

Because `<stem>.spec.md` is optional, intended behavior is recorded in **one** canonical place per task or epic phase and linked from downstream files rather than duplicated:

1. **Standalone** `<stem>.spec.md` **exists:** `<stem>.spec.md` is the sole authority for intended behavior. `<stem>.planning.md` and `<stem>.criteria.md` each record a relative link to `<stem>.spec.md` and never copy or edit its prose.
2. **No** `<stem>.spec.md`**, with** `sdd-plan` **from a verbal prompt:** `sdd-plan` writes a concise plain-language `## Spec` section near the top of `<stem>.planning.md` derived from the prompt. If `sdd-criteria` runs next, it builds criteria from that `## Spec` section and links to `<stem>.planning.md` instead of writing a second spec (`sdd-criteria` never runs before `sdd-plan`).
3. **No** `<stem>.spec.md` **and no** `sdd-plan` **(**`sdd-criteria` **from a verbal prompt alone):** `sdd-criteria` writes a concise plain-language `## Spec` section near the top of `<stem>.criteria.md` derived from the prompt, then builds criteria from it.

`sdd-implement` discovers intended behavior in this order: a linked (or direct) `<stem>.spec.md` first, then an embedded `## Spec` section inside `<stem>.planning.md` or `<stem>.criteria.md`. If two artifacts ever contradict each other on intended behavior, stop and ask the user before changing code or planning files.

## Common Composable Paths

Any combination below is valid for a standalone task or a single epic phase (when both `sdd-plan` and `sdd-criteria` are used, `sdd-plan` always runs before `sdd-criteria`):

- **Discovery first (hazy feature idea, refactor/flaw brainstorm, or technical/scientific exploration):** `sdd-explore` (`<stem>.initial.md`) → _(future session:_ `sdd-spec`_,_ `sdd-epic`_, or_ `sdd-auto`_)_
- **Full rigour (complex and risk-sensitive):** `sdd-spec` → `sdd-plan` → `sdd-criteria` → `sdd-implement` → `sdd-wrapup`
- **Plan-led (large or structural change):** prompt → `sdd-plan` → `sdd-implement` → `sdd-wrapup` _(optionally running_ `sdd-criteria` _after_ `sdd-plan` _before_ `sdd-implement`_)_
- **Criteria-led (focused on heavy testing and acceptance criteria, small change that needs no prior planning):** prompt (or `sdd-spec`) → `sdd-criteria` → `sdd-implement` → `sdd-wrapup`
- **Spec-led (tricky unexplored behavior, direct easy build):** `sdd-spec` → `sdd-implement` → `sdd-wrapup`
- **Small task, light ceremony:** `code-auto` (judges the task simple or relatively complex, grills at `Light` or `Standard` depth accordingly, writes the spec into `<task>.auto.md`, plans and reviews only when relatively complex, implements against the spec with no tests or criteria, updates affected docs and routing, and does not archive; it also ships to flows-only repos, where its folder is `scripts/<task>/`). When a task outgrows it, `code-auto` stops and recommends `sdd-auto`.
- **End-to-end managed:** `sdd-auto` (picks up a task or phase at any stage — a prompt, `.initial.md`, spec, plan, or criteria file, or the task folder — grills inline only when no spec exists, confirms the remaining optional stages — planning, criteria, post-implementation test run, and pre-wrapup reviewer — delegates chosen stages when the user invokes `delegator`, and wraps up)

## Grilling Depth

`sdd-epic`, `sdd-spec`, and the grilling step of `sdd-auto` begin by asking the user to choose a grilling depth (skipping the question only when the user already stated their preferred depth in the prompt or supplied a ready spec — for `sdd-auto`, any existing spec source, including an embedded `## Spec`; `sdd-explore` uses open-ended brainstorming rather than a grilling tree):

- `Deep` — walk every branch of the design tree one question at a time, stress-testing edge cases, failure and recovery behavior, and domain terms against [`terms.rule.md`](../rules/terms.rule.md) and [`adr/`](../adr/).
- `Standard` **(default recommendation)** — ask one question at a time only about genuine trade-offs, unclear boundaries, and high-impact scenarios; infer straightforward details and list those assumptions before writing the file.
- `Light` — ask only blocking essentials where guessing risks building the wrong thing (zero to a few questions); infer the rest and list assumptions before writing.

`code-auto` does not ask: it uses `Light` for a simple task and `Standard` for a relatively complex one.

Across all depths: look up facts in relevant `reference/*.ref.md` docs, ADRs, and the codebase rather than asking the user, reuse answers already settled earlier in the chat (or in `<stem>.initial.md`) without re-asking, and give a recommended answer with every question.

## Skills and Stage Rules

### 1. `sdd-explore` (Open-Minded Coding Discovery and Brainstorming)

- **Inputs:** Verbal prompt containing initial feature thoughts, refactoring ideas, suspected architectural/design flaws, or research-heavy coding questions (or an existing `.agents/plans/<stem>/<stem>.initial.md` to continue exploring).
- **Behavior:** Runs an open-minded, anti-sycophantic coding brainstorming session. Treats existing ADRs, rules, and code structure strictly as diagnostic context rather than ideation constraints (safe because it makes no code or manifest edits beyond `<stem>.initial.md`). Actively explores the existing codebase (`reference/*.ref.md`, source files, call graphs, invariants, tests) when brainstorming refactors, flaw repairs, or technical-debt overhauls, while keeping codebase inspection lighter for greenfield features. Searches the web for similar implementations, architecture patterns, libraries, benchmarks, and reputable primary/scientific sources. Candidly challenges design assumptions, proactively suggests simpler (`0.1x` deletion/simplification), bolder (`10x` architectural rethink), and migration-path alternatives, and captures verified codebase observations, user-highlighted points, agreements, ruled-out ideas (with reasons), discovered facts (with citations), and open questions.
- **Output:** `.agents/plans/<stem>/<stem>.initial.md` in a dedicated directory for the task or refactor — structured pre-spec exploration notes, not a finalized spec, plan, or patch. A future session turns `<stem>.initial.md` into `<stem>.spec.md` (via `sdd-spec` or `sdd-auto`) or `<stem>.master.md` (via `sdd-epic`), or hands off to `debug-code` if exploration narrows down to an isolated runtime bug.

### 2. `sdd-epic` (Epic Roadmap)

- **Inputs:** Verbal epic explanation or an existing `.agents/plans/<epic>/<epic>.initial.md` (written by the user or produced by `sdd-explore`).
- **Behavior:** Asks grilling depth first. Preserves and uses `<epic>.initial.md` if it already exists (or faithfully captures the user's starting words in `<epic>.initial.md` without adding inferred requirements when starting from a verbal prompt). Re-engages repo ADRs and rules (reconciling any off-leash ideas carried over from `sdd-explore`) and grills at epic level only: overall outcome, boundaries, cross-phase requirements, high-level architecture, and phase split.
- **Output:** `.agents/plans/<epic>/<epic>.master.md` with YAML frontmatter (`name`, `overview`, `todos` with numbered IDs like `01-<phase-slug>`, `isProject: true`) and matching Markdown phase checkboxes. Each phase must deliver a meaningful standalone outcome small enough for one spec/plan cycle. Does not write phase specs, file-level steps, criteria, or code.

### 3. `sdd-spec` (Behavioral Spec)

- **Inputs:** Verbal task prompt, an existing `<stem>.initial.md` (from `sdd-explore` or the user), or one numbered phase from `<epic>.master.md`.
- **Behavior:** Asks grilling depth first. Interviews the user one question at a time (seeding from settled/highlighted points and ruled-out items in `<stem>.initial.md` when present) while sharpening terminology against [`terms.rule.md`](../rules/terms.rule.md) and checking [`adr/`](../adr/), relevant `reference/*.ref.md` docs, and code facts — reconciling any off-leash exploration ideas against repo constraints. Captures observable behavior across normal, boundary, error, and recovery scenarios in plain language without prescribing internal architecture, file edits, or test cases.
- **Output:** `.agents/plans/<task>/<task>.spec.md` (or `.agents/plans/<epic>/<01-phase-slug>.spec.md`), linking to `<stem>.initial.md` when present and ending with `## Potential manifest files to update` listing any existing or new `reference/*.ref.md` docs, rules, or ADRs affected by the session's choices (left unedited until implementation or wrap-up).

### 4. `sdd-plan` (Implementation Plan)

- **Inputs:** Either `<stem>.spec.md` or a verbal prompt directly. Rejects `<epic>.master.md` as a direct input; a single phase must be selected.
- **Spec handling:** When `<stem>.spec.md` exists, records a relative link to `<stem>.spec.md` and leaves it untouched (reporting any blocking spec contradictions to the user first). When invoked from a verbal prompt only (no `<stem>.spec.md`), asks brief clarifying questions only if the prompt is too vague to plan safely, writes a concise plain-language `## Spec` section at the top of `<stem>.planning.md`, and plans from it.
- **Detail and output:** Researches the repo via [`routing.rule.md`](../rules/routing.rule.md) — reading `.agents/rules/testing.rule.md` (when present) alongside relevant ADRs and `reference/*.ref.md` docs first before diving into code — then writes `<stem>.planning.md` in Cursor Plan Mode format (YAML frontmatter `todos` with `status: pending`, plus goals, approach, file-level changes, out-of-scope, manifest files to update including affected or new `reference/*.ref.md` docs, and risks/verification considerations). Uses high-detail mode (exact signatures, sketches, anchors, explicit do-not-change notes) when a smaller model will implement or the change is easy to get wrong. Does not add acceptance criteria or write tests.

### 5. `sdd-criteria` (Acceptance Criteria and Verification Strategy)

- **Inputs:** `<stem>.planning.md`, `<stem>.spec.md`, or a verbal prompt directly. Rejects `<epic>.master.md`.
- **Spec handling:**
  - If `<stem>.spec.md` is provided (or linked from `<stem>.planning.md`), treats it as the behavioral authority and records a relative link to `<stem>.spec.md` in `<stem>.criteria.md` (alongside a link to `<stem>.planning.md` when present).
  - If `<stem>.planning.md` is provided without a `.spec.md`, builds criteria from the plan's embedded `## Spec` section and links to `<stem>.planning.md`.
  - If invoked from a verbal prompt alone (no `.spec.md` and no `.planning.md`), writes a concise plain-language `## Spec` section at the top of `<stem>.criteria.md` first, then builds criteria from it.
- **Verification strategy (guided by `testing.rule.md`):** Reads `.agents/rules/testing.rule.md` (when present) and relevant `reference/*.ref.md` docs (`commands.ref.md`, subsystem refs), and inspects all verification surfaces (static checks, integration/E2E/API/CLI suites, simulators, HIL/on-device harnesses, and existing unit tests). When `testing.rule.md` is absent, applies value-first defaults (highest-fidelity boundary proof first; unit tests only for tricky pure logic with minimal mocking; zero unit tests allowed) and recommends authoring `testing.rule.md` per [`testing-rule-guide.ref.md`](testing-rule-guide.ref.md). Never installs a new test framework without user approval, and never changes or plans changes to production code solely to simplify unit testing or raise coverage.
  - **Higher-level and HIL/on-device proof first:** Prefers integration, E2E, API, CLI, simulator, or automated HIL tests over unit tests whenever available. Treats concrete HIL, on-device, or live-environment verification procedures (setup, commands/stimuli, observable measurements/logs, pass/fail thresholds) as **first-class proof** rather than fabricating mock-heavy unit tests.
  - **Selective pure-core unit tests:** Writes unit or property tests **only** when `<stem>.planning.md` exists, `testing.rule.md` (or clear algorithmic/invariant complexity) justifies them, and the test uses plain data with zero or trivial mocking — preferring to defer via an `Implement-time test note` whenever internal signatures could still simplify. Never writes unit tests without a plan so `sdd-implement` stays free to design internal module boundaries.
  - **Zero new automated tests and test pruning:** Explicitly allows zero unit tests (or zero new automated tests) when static checks, existing suites, or direct smoke/device checks suffice. Also scans touched modules for existing low-value or mock-heavy unit tests that violate `testing.rule.md` and lists them as **Test pruning candidates (requires user approval)** without deleting them itself.
  - **Redesign skip:** On a test-invalidating redesign, skips pre-implementation test authoring and records invalidated suites alongside behavioral, narrative, build/lint, integration/HIL, and manual checks.
- **Verification:** Runs newly authored runnable red tests to confirm they fail for the expected missing behavior (compile failure on a not-yet-built planned API also counts as red) and records the exact command and failure in `<stem>.criteria.md`. Leaves `<stem>.spec.md`, `<stem>.planning.md`, production code, and existing tests byte-for-byte unchanged.

### 6. `sdd-implement` (Build and Verify)

- **Inputs:** `<stem>.planning.md` and/or `<stem>.criteria.md`, or `<stem>.spec.md` directly (when both plan and criteria were skipped). Rejects `<epic>.master.md`.
- **Preparation:** Resolves the spec via [Spec Resolution](#spec-resolution-single-source-of-truth), reads `.agents/rules/testing.rule.md` (when present) alongside relevant ADRs and `reference/*.ref.md` docs via [`routing.rule.md`](../rules/routing.rule.md) before diving into code alone, and keeps any temporary baselines or working files strictly under top-level [`scratch/`](../../scratch/) (`scratch/<stem>/`).
- **Execution:**
  - When `<stem>.planning.md` exists, implements todos in order in small coherent steps; otherwise researches affected modules and implements directly against the spec and criteria following repo conventions.
  - When `<stem>.criteria.md` exists, follows its `Verification strategy`: reproduces runnable red tests before editing production code (unless implementation already started), turns them green through real production behavior, adds tests deferred by an `Implement-time test note` once boundaries settle, honors HIL/on-device procedures or intentional no-new-test decisions without padding unit tests, and runs checks in `testing.rule.md` priority order. Without a criteria file, validates per `testing.rule.md` with build/static/lint commands, relevant existing tests, and observable behavioral checks.
  - **Test protection and intentional pruning:** High-level behavioral, integration, contract, and HIL tests are strongly protected — make them pass through production behavior and ask before editing. Never silently edit or delete any unit test to mask a bug; however, when a unit test is flawed, breaks solely from a clean internal refactor, forces awkward production design, or violates `testing.rule.md` (including `Test pruning candidates` flagged in criteria), **explain why and propose editing or removing it (reverting if the user denies)**.
- **Closeout (standalone):** Proactively updates affected `reference/*.ref.md` files (creating a new `<topic>.ref.md` if a lasting new subsystem or command surface was added), applies other in-scope manifest updates (`terms.rule.md`, `commands.ref.md`, `routing.rule.md`), removes disposable `scratch/<stem>/` contents (unless asked to retain them), updates plan todo statuses and the matching phase checkbox in `<epic>.master.md` when applicable, and reports verification results.

### 7. `sdd-wrapup` (Docs, Flows, Checkboxes, and Archive)

- **Inputs:** An active task folder (`.agents/plans/<task>/`), a named completed phase in `.agents/plans/<epic>/`, or a finished epic folder (`.agents/plans/<epic>/`).
- **User sign-off:** Invoking `sdd-wrapup` means the user considers the task ready to wrap up. **It does not run test suites and does not prompt the user to run tests or checks.**
- **Actions:**
  1. **Proactive reference and manifest updates:** Inspect the actual changes made in the task against existing [`reference/`](.) (`*.ref.md`) files — even if the spec or plan did not flag them. Proactively update every affected reference doc (subsystem mechanics, interfaces, wiring, caveats, `commands.ref.md`, `setup.ref.md`) so references always match current code, and create a new `reference/<topic>.ref.md` (with a row in `routing.rule.md`) whenever the task introduced a lasting new subsystem, integration, or command surface with no existing owner (skipping only trivial internal edits that leave documented mechanics unchanged). Apply any remaining manifest updates (`terms.rule.md`, `routing.rule.md`) noted in the task's spec or plan, and ask the user before creating or changing an ADR in [`adr/`](../adr/). List every updated or created `*.ref.md` file in the wrap-up message.
  2. **Check for affected flows:** Use the changes actually made in the task to search [`.agents/flows/`](../flows/) for procedures that depend on changed interfaces or behavior, even if the spec or plan did not flag them. For example, if a CLI subcommand or flag changed, update the affected flow steps and checks to match. Fix any affected flows without running or testing them, and list the updated flow files and what changed in the wrap-up message.
  3. **Tick checkboxes:** Marks completed YAML todos and Markdown checkboxes in `<stem>.planning.md`, satisfied items in `<stem>.criteria.md`, the matching phase in `<epic>.master.md`, and any matching entry in [`backlog.plan.md`](../plans/backlog.plan.md). Leave intentionally skipped or pending-human items annotated rather than falsely checked.
  4. **Clean scratch and archive:** Removes any remaining disposable `scratch/<stem>/` directory (unless retention was requested) and moves the finished `.agents/plans/<task>/` folder as a whole into `.agents/plans/archive/<task>/` (creating `archive/` on demand). For an epic, completed phase files stay inside `.agents/plans/<epic>/` while other phases remain (moving early only if the user explicitly asks to archive that phase), and the whole `.agents/plans/<epic>/` folder moves into `.agents/plans/archive/<epic>/` once all phases are done. Repairs any broken links caused by the move.

## Orchestrated Delivery (`sdd-auto`)

`sdd-auto` takes **one task** or **one named epic phase** from whatever stage it has reached through archive with minimal user involvement, tracking state in `<stem>.auto.md`. It never runs a whole multi-phase epic at once.

Delegation is optional. When the user invokes the [`delegator`](../personas/delegator.agent.md) persona, the main agent follows its model table, harness announcement, and subagent briefing rules, with `sdd-auto`'s stage table below overriding generic task tiers where noted; subagent workers do not inherit the `delegator` role. Without `delegator`, the main agent runs every stage itself and the "Fresh subagent" entries in the table do not apply.

### Entry Points

The user may give a verbal prompt or point at the task folder, any of its SDD files (`.initial.md`, `.spec.md`, `.planning.md`, `.criteria.md`, or `.auto.md`), or an archived task folder. The main agent lists every `<stem>.*` file in the folder (the spec does not link forward to the plan or criteria), resolves the spec source per [Spec Resolution](#spec-resolution-single-source-of-truth), checks the artifacts against each other, detects implementation progress from plan todos, red-test records, and the git diff, and creates `<stem>.auto.md` straight away. It then enters at the first unfinished stage:

- **No spec source** (prompt or `.initial.md` only) → Step 1 grilling.
- **A spec source, no implementation yet** → a gap check instead of grilling, then Step 2 offering only the stages whose artifacts are missing (Planning is not offered once criteria exist).
- **Implementation started** → gap check, then Step 2 offering tests and reviewer only, then Step 5 continues the remaining work.
- **Implementation finished** → Step 2 offering tests and reviewer only, then Step 6.
- **`<stem>.auto.md` exists** → resume from it; an archived folder → reopen. A `<stem>.auto.md` written by `code-auto` is not resumed: its `## Spec` seeds Step 1 grilling, and the file becomes the `sdd-auto` checkpoint.

Gap-check answers go into a standalone `<stem>.spec.md`, or into `<stem>.auto.md` when the spec is embedded in a plan or criteria file, so no second spec is ever written. When entering after implementation started, the baseline is the merge-base with the main branch (or the uncommitted changes on the main branch) so review and wrap-up see the task's whole delta. Naming the stages in the invocation skips the Step 2 question, so a run started from an existing spec, plan, or criteria file stops only for the pause conditions below.

### Sequence and Model Routing

| Step | Stage                                       | Runs in                                | Model tier                                                                      | Notes                                                                                                                                                                                                                                                                                                                                                                                       |
| ---- | ------------------------------------------- | -------------------------------------- | ------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1    | Grill & specify (`sdd-spec`)                | **Main agent**                         | Original / main model                                                           | Runs only when no spec source exists. Asks grilling depth (`Deep` / `Standard` / `Light`) first unless already stated (using `<stem>.initial.md` as starting context when present); keeps user Q&A and judgment in the main thread                                                                                                                                                          |
| 2    | Optional-stage selection                    | **Main agent**                         | Original / main model                                                           | Once a spec source exists, recommends and asks the user which of the remaining optional stages to include: **Planning**, **Criteria**, **Post-implementation tests**, and **Pre-wrapup reviewer**; skipped when the user named the stages in the invocation                                                                                                                                 |
| 3    | Plan (`sdd-plan`, if chosen)                | Fresh subagent                         | **Same model as main agent or a model from table in the "large tasks" row**     | Clean context window with full reasoning strength for architecture and file design                                                                                                                                                                                                                                                                                                          |
| 4    | Criteria (`sdd-criteria`, if chosen)        | Fresh subagent                         | **Midsize model** (or **large model** when `testing.rule.md` is absent or test strategy is complex) | Translates spec/plan into `<stem>.criteria.md` and selects verification checks per `testing.rule.md` (integration/HIL/on-device procedures, targeted pure-core red tests only where justified, or zero new automated tests) plus test-pruning candidates |
| 5    | Implement (`sdd-implement`)                 | Fresh subagent                         | **Midsize model** (or **large model** when no plan exists and design is complex) | Implements behavior from plan, criteria, and/or spec following `testing.rule.md` (turning runnable criteria red tests green when present, never adding unrequested unit tests, while skipping broader post-build test runs if declined in Step 2); escalates blockers or test edit/removal requests to the main agent |
| 6    | Post-implementation test run _(if chosen)_  | Fresh subagent (or closeout of Step 5) | **Small or midsize model**                                                      | Runs the repo's relevant automated checks in `testing.rule.md` priority order before wrap-up (leaving HIL/on-device/human checks clearly recorded as pending); if failures cannot be resolved without editing or removing protected tests, stops and asks the user |
| 7    | Reviewer _(if chosen, just before wrap-up)_ | Fresh subagent                         | **Large model**                                                                 | Read-only review of the task diff and evidence against spec, criteria, ADRs, and `testing.rule.md` (using the [`reviewer`](../personas/reviewer.agent.md) persona when present). **Never auto-fixes:** if serious issues are found, **stops, explains them to the user, and asks for directions**; minor notes are recorded in `<stem>.auto.md` without blocking wrap-up |
| 8    | Wrap-up (`sdd-wrapup`)                      | Fresh subagent                         | **Small model**                                                                 | Uses a concise design summary, including changed interfaces, commands, and behavior, to proactively update affected `reference/*.ref.md` files (creating a new ref when a lasting subsystem was added), update affected flows, tick boxes, clean `scratch/<stem>/`, and archive without running flows or tests. The main agent includes any reference and flow updates in the final message |

### Stage Recommendation Heuristics (Step 2)

Once a spec source exists (written by grilling, or found at entry), the main agent checks `.agents/rules/testing.rule.md` (when present), presents its recommendations for the stages that remain, and asks the user once which to run:

- **Planning (**`sdd-plan`**)** — recommend when the work involves complex architecture changes, cross-module boundaries, extensive multi-step sequencing, migrations, or a high volume of file changes.
- **Criteria (**`sdd-criteria`**)** — recommend when the feature is sensitive or carries risk (auth, permissions, safety/hardware, money, data integrity, external side effects, tricky edge cases, etc.), is regression-prone, or benefits from an explicit verification contract (integration/simulator/HIL/on-device procedures or targeted tests per `testing.rule.md` — noting that `sdd-criteria` may deliberately omit unit tests).
- **Post-implementation test run (before wrap-up)** — recommend when the repo has relevant automated checks per `testing.rule.md` (build/static, integration, simulator, automated HIL, or targeted unit tests) or when `sdd-criteria` is selected, so runnable checks are verified green before `sdd-wrapup` closes the task (since `sdd-wrapup` itself never runs tests).
- **Pre-wrapup reviewer** — recommend for complex, high-volume, or risk-sensitive changes where a fresh independent eyes check before archive is valuable.

The user may accept the recommended set or choose any combination (including skipping all four to go straight to `sdd-implement` → `sdd-wrapup`). Once confirmed, `sdd-auto` executes the selected stages without intermediate document-approval stops, pausing only for:

1. Genuine behavioral ambiguities or scope contradictions discovered mid-run (including a blocking gap in an existing spec source or artifacts that contradict each other).
2. Permission to edit or remove a pre-existing or criteria-authored test (with explanation).
3. Unresolved test failures from the post-implementation test run.
4. **Serious issues reported by the pre-wrapup reviewer** — `sdd-auto` does **not** spawn an automatic fix loop; it stops, explains the serious findings clearly to the user, and waits for directions.

`<stem>.auto.md` is created at entry and updated after each step with chosen options, artifact paths, and findings so `sdd-auto` can resume cleanly from the paused step once the user gives directions without repeating earlier stages. For an epic phase, `sdd-auto` wraps up only that phase and stops without starting the next phase.

## Change Boundaries

- `sdd-explore` owns `<stem>.initial.md` only; it reads existing code and references freely for diagnosis while staying off-leash from ADRs and rules during ideation, and never edits code, tests, flows, or other manifest files.
- `sdd-epic` owns `<epic>.initial.md` (creating it only when none exists yet) and `<epic>.master.md` only.
- `sdd-spec` owns `<stem>.spec.md` only; it leaves `<stem>.initial.md` untouched and records stale manifest candidates at the bottom of the spec without editing them yet.
- `sdd-plan` owns `<stem>.planning.md` only; it never edits `<stem>.spec.md`, `<stem>.criteria.md`, tests, or production code.
- `sdd-criteria` owns `<stem>.criteria.md` and newly authored pre-implementation test or HIL harness files only; it never edits `<stem>.spec.md`, `<stem>.planning.md`, production code, or pre-existing tests.
- `sdd-implement` owns production code, deferred tests, in-scope manifest updates, `scratch/<stem>/`, and completion status markers; it never silently edits spec/plan/criteria requirements and must explain and get user approval before editing or removing pre-existing or criteria-authored tests.
- `code-auto` owns `<task>.auto.md`, the task's code, `scratch/<task>/`, and the reference, flow, and routing updates the task makes necessary; it writes no tests or criteria, asks before editing an existing test or wiring a new script into a flow, and never archives.
- `sdd-wrapup` owns proactive `reference/*.ref.md` updates and creation, remaining manifest updates (including fixes to flows affected by the task), checkbox closeout, scratch cleanup, and moving finished folders to `.agents/plans/archive/`; it never runs flows or tests or prompts the user to run tests.
