# Spec-Driven Development (SDD) Flow

This reference defines how coding work moves from user intent to shipped, documented code in an integrated repository. Every pre-implementation artifact is optional, so you run only the stages a task actually warrants while keeping clear boundaries between stages.

A quick coding change that needs no spec, plan, or criteria file creates nothing under [`.agents/plans/`](../plans/). Invoking any `sdd-*` skill opens a dedicated dash-case folder under `.agents/plans/<task>/` (or `.agents/plans/<epic>/`), and all files for that work live inside that folder; see [`plans/README.md`](../plans/README.md).

## Artifacts and Roles

| File | Created by | Required? | Purpose |
| --- | --- | --- | --- |
| `<epic>-initial.md` | User, preserved by `sdd-epic` | Epics only | Faithful capture of the user's starting epic idea |
| `<epic>.master.md` | `sdd-epic` | Epics only | High-level epic outcome, architecture, boundaries, and numbered independent phases (`01-<phase-slug>`) |
| `<stem>.spec.md` | `sdd-spec` (or `sdd-auto`) | Optional | Plain-language intended behavior and scenarios |
| `<stem>.planning.md` | `sdd-plan` | Optional | Cursor Plan Mode implementation steps; links to `<stem>.spec.md` or embeds `## Spec` |
| `<stem>.criteria.md` | `sdd-criteria` | Optional | Behavioral and narrative acceptance criteria plus pre-implementation red test contract; links to spec source or embeds `## Spec` |
| `<stem>.auto.md` | `sdd-auto` | `sdd-auto` runs only | Orchestration checkpoint: chosen stages, delegation log, review findings, and pending human checks |

For a standalone task, `<stem>` matches the folder name (`.agents/plans/<task>/<task>.*`). For an epic phase, `<stem>` is the exact numbered phase ID from `<epic>.master.md` inside the epic folder (`.agents/plans/<epic>/<01-phase-slug>.*`).

Each artifact has one job: the **spec** states **what should happen**, the **plan** states **how to build it**, and **criteria** state **how to prove it works**. Even when a stage is skipped, keep those roles distinct rather than mixing implementation steps into specs or test assertions into plans.

## Spec Resolution (Single Source of Truth)

Because `<stem>.spec.md` is optional, intended behavior is recorded in **one** canonical place per task or epic phase and linked from sibling files rather than duplicated:

1. **Standalone `<stem>.spec.md` exists:** `<stem>.spec.md` is the sole authority for intended behavior. Both `<stem>.planning.md` and `<stem>.criteria.md` record a relative link to `<stem>.spec.md` and never copy or edit its prose.
2. **No `<stem>.spec.md` (started from a verbal prompt):** Whichever of `sdd-plan` or `sdd-criteria` runs first writes a concise plain-language `## Spec` section near the top of its file derived from the prompt. If the other stage is run afterwards on the same task, it reads and links to that existing `## Spec` section instead of writing a second spec.

`sdd-implement` discovers intended behavior in this order: a linked `<stem>.spec.md` first, then an embedded `## Spec` section inside `<stem>.planning.md` or `<stem>.criteria.md`, or `<stem>.spec.md` directly when both plan and criteria were skipped. If two artifacts ever contradict each other on intended behavior, stop and ask the user before changing code or planning files.

## Common Composable Paths

Any combination below is valid for a standalone task or a single epic phase:

- **Full rigour (complex and risk-sensitive):** `sdd-spec` → `sdd-plan` → `sdd-criteria` → `sdd-implement` → `sdd-wrapup`
- **Plan-led (large or structural change, low ambiguity):** prompt → `sdd-plan` → `sdd-implement` → `sdd-wrapup` _(optionally inserting `sdd-criteria` before `sdd-implement`)_
- **Test/criteria-led (TDD/BDD from prompt or spec, small surface area):** prompt (or `sdd-spec`) → `sdd-criteria` → `sdd-implement` → `sdd-wrapup`
- **Spec-led (tricky product rules, small code diff):** `sdd-spec` → `sdd-implement` → `sdd-wrapup`
- **End-to-end managed:** `sdd-auto` (grills inline, recommends whether to run planning and/or criteria, delegates chosen stages, reviews, and wraps up)

## Grilling Depth

`sdd-epic`, `sdd-spec`, and the grilling step of `sdd-auto` begin by asking the user to choose a grilling depth (skipping the prompt only when the user already stated their preferred depth or supplied a ready spec):

- **`Thorough`** — walk every branch of the design tree one question at a time, stress-testing edge cases, failure and recovery behavior, and domain terms against [`terms.rule.md`](../rules/terms.rule.md) and [`adr/`](../adr/).
- **`Focused` (default recommendation)** — ask one question at a time only about genuine trade-offs, unclear boundaries, and high-impact scenarios; infer straightforward details and list those assumptions before writing the file.
- **`Minimal`** — ask only blocking essentials where guessing risks building the wrong thing (zero to a few questions); infer the rest and list assumptions before writing.

Across all depths: look up facts in the codebase and `.agents/` rather than asking the user, reuse answers already settled earlier in the chat without re-asking, and give a recommended answer with every question.

## Skills and Stage Rules

### 1. `sdd-epic` (Epic Roadmap)

- **Inputs:** Verbal epic explanation or an existing `.agents/plans/<epic>/<epic>-initial.md`.
- **Behavior:** Asks grilling depth first. Preserves the user's starting words faithfully in `<epic>-initial.md` without adding inferred requirements. Grills at epic level only: overall outcome, boundaries, cross-phase requirements, high-level architecture, and phase split.
- **Output:** `.agents/plans/<epic>/<epic>.master.md` with YAML frontmatter (`name`, `overview`, `todos` with numbered IDs like `01-<phase-slug>`, `isProject: true`) and matching Markdown phase checkboxes. Each phase must deliver a meaningful standalone outcome small enough for one spec/plan cycle. Does not write phase specs, file-level steps, criteria, or code.

### 2. `sdd-spec` (Behavioral Spec)

- **Inputs:** Verbal task prompt, or one numbered phase from `<epic>.master.md`.
- **Behavior:** Asks grilling depth first. Interviews the user one question at a time while sharpening terminology against [`terms.rule.md`](../rules/terms.rule.md) and checking [`adr/`](../adr/) and code facts. Captures observable behavior across normal, boundary, error, and recovery scenarios in plain language without prescribing internal architecture, file edits, or test cases.
- **Output:** `.agents/plans/<task>/<task>.spec.md` (or `.agents/plans/<epic>/<01-phase-slug>.spec.md`), ending with `## Potential manifest files to update` listing any rules, ADRs, or references made stale by the session's choices (left unedited until implementation or wrap-up).

### 3. `sdd-plan` (Implementation Plan)

- **Inputs:** Either `<stem>.spec.md` or a verbal prompt directly (also checks for an existing sibling `<stem>.criteria.md` holding `## Spec`). Rejects `<epic>.master.md` as a direct input; a single phase must be selected.
- **Spec handling:** When `<stem>.spec.md` exists, links to it and leaves it untouched (reporting any blocking spec contradictions to the user first). When invoked from a verbal prompt with no existing spec source, asks brief clarifying questions only if the prompt is too vague to plan safely, writes a concise plain-language `## Spec` section at the top of `<stem>.planning.md`, and plans from it.
- **Detail and output:** Researches the repo via [`routing.rule.md`](../rules/routing.rule.md), ADRs, references, and code, then writes `<stem>.planning.md` in Cursor Plan Mode format (YAML frontmatter `todos` with `status: pending`, plus goals, approach, file-level changes, out-of-scope, manifest files to update, and risks). Uses high-detail mode (exact signatures, sketches, anchors, explicit do-not-change notes) when a smaller model will implement or the change is easy to get wrong. Does not add acceptance criteria or write tests.

### 4. `sdd-criteria` (Acceptance Criteria and Red Tests)

- **Inputs:** `<stem>.planning.md`, `<stem>.spec.md`, or a verbal prompt directly. Rejects `<epic>.master.md`.
- **Spec handling:**
  - If `<stem>.spec.md` is provided (or linked from `<stem>.planning.md`), treats it as the behavioral authority and records a relative link to `<stem>.spec.md` in `<stem>.criteria.md`.
  - If `<stem>.planning.md` is provided without a `.spec.md`, builds criteria from the plan's embedded `## Spec` section and links to `<stem>.planning.md`.
  - If invoked from a verbal prompt alone (no `.spec.md` and no `.planning.md`), writes a concise plain-language `## Spec` section at the top of `<stem>.criteria.md` first, then builds criteria from it.
- **Test strategy (with plan vs. without plan):** Studies the repo's existing test framework, commands, fixtures, and baseline state first. Never installs a new test framework without user approval, and never changes or plans changes to production code solely to simplify unit testing or raise coverage.
  - **When `<stem>.planning.md` exists:** Writes behavioral and narrative/design criteria in `<stem>.criteria.md`, plus pre-implementation **red** automated tests using available test infrastructure — preferring integration or high-level tests first and adding focused unit tests where planned boundaries and signatures are clear (recording an `Implement-time unit-test note` when an internal signature is not yet settled).
  - **When no `<stem>.planning.md` exists:** Writes complete verbal behavioral and narrative/design criteria in `<stem>.criteria.md`, plus **high-level black-box red tests** (integration, E2E, API, CLI, or existing public-boundary tests) if suitable infrastructure exists in the repo. Skips internal unit tests so `sdd-implement` remains free to design internal module boundaries.
  - **Skips:** On a test-invalidating redesign or when no suitable test infrastructure exists, skips pre-implementation test authoring and records the reason alongside command-based or manual checks.
- **Verification:** Runs newly authored tests to confirm they fail for the expected missing behavior (compile failure on a not-yet-built planned API also counts as red) and records the exact command and failure in `<stem>.criteria.md`. Leaves `<stem>.spec.md` and `<stem>.planning.md` byte-for-byte unchanged.

### 5. `sdd-implement` (Build and Verify)

- **Inputs:** `<stem>.planning.md` and/or `<stem>.criteria.md` (and `<stem>.spec.md` alone when both plan and criteria were skipped). Rejects `<epic>.master.md`.
- **Preparation:** Resolves the spec via [Spec Resolution](#spec-resolution-single-source-of-truth), reads relevant ADRs and references via [`routing.rule.md`](../rules/routing.rule.md), and keeps any temporary baselines or working files strictly under top-level [`scratch/`](../../scratch/) (`scratch/<stem>/`).
- **Execution:**
  - When `<stem>.planning.md` exists, implements todos in order in small coherent steps; otherwise researches affected modules and implements directly against the spec and criteria following repo conventions.
  - When `<stem>.criteria.md` and red tests exist, reproduces the intentional red state before editing production code (unless implementation already started), then turns tests green through real production behavior and adds any unit tests deferred by an `Implement-time unit-test note` once interfaces settle. Without a criteria file, validates work with relevant existing tests, build/lint commands, and behavioral checks.
  - **Test protection:** Treats pre-existing and criteria-authored tests as a protected contract and tries to make them pass strictly through production implementation. If a test must be edited (for example, a flaw in the test itself, a boundary adjustment on a no-plan test, or a scope change), **stops, explains why the test needs to change, and obtains user permission** before modifying the test.
- **Closeout (standalone):** Applies manifest doc updates in scope (`reference/*.ref.md`, `terms.rule.md`, `commands.ref.md`, `routing.rule.md`), removes disposable `scratch/<stem>/` contents (unless asked to retain them), updates plan todo statuses and the matching phase checkbox in `<epic>.master.md` when applicable, and reports verification results.

### 6. `sdd-wrapup` (Docs, Checkboxes, and Archive)

- **Inputs:** An active task folder (`.agents/plans/<task>/`), a named completed phase in `.agents/plans/<epic>/`, or a finished epic folder (`.agents/plans/<epic>/`).
- **User sign-off:** Invoking `sdd-wrapup` means the user considers the task ready to wrap up. **It does not run test suites and does not prompt the user to run tests or checks.**
- **Actions:**
  1. **Documentation and manifest updates:** Captures or updates lasting technical mechanics in [`reference/`](.) (`*.ref.md`) when the shipped design is non-trivial and useful to future tasks (skipping trivial or already-covered logic), applies any remaining manifest updates (`terms.rule.md`, `commands.ref.md`, `routing.rule.md`) noted in the task's spec or plan, and asks the user before creating or changing an ADR in [`adr/`](../adr/).
  2. **Tick checkboxes:** Marks completed YAML todos and Markdown checkboxes in `<stem>.planning.md`, satisfied items in `<stem>.criteria.md`, the matching phase in `<epic>.master.md`, and any matching entry in [`backlog.plan.md`](../plans/backlog.plan.md). Leave intentionally skipped or pending-human items annotated rather than falsely checked.
  3. **Clean scratch and archive:** Removes any remaining disposable `scratch/<stem>/` directory (unless retention was requested) and moves the finished `.agents/plans/<task>/` folder as a whole into `.agents/plans/archive/<task>/` (creating `archive/` on demand). For an epic, completed phase files stay inside `.agents/plans/<epic>/` while other phases remain (moving early only if the user explicitly asks to archive that phase), and the whole `.agents/plans/<epic>/` folder moves into `.agents/plans/archive/<epic>/` once all phases are done. Repairs any broken links caused by the move.

## Orchestrated Delivery (`sdd-auto`)

`sdd-auto` is the adaptive counterpart of `manager`: it takes **one task** or **one named epic phase** from grilling through archive with minimal user involvement, tracking state in `<stem>.auto.md`. It never runs a whole multi-phase epic at once. Follow [`delegator.agent.md`](../personas/delegator.agent.md) for subagent briefing rules and runtime model mapping.

### Sequence and Model Routing

| Step | Stage | Runs in | Model tier | Notes |
| --- | --- | --- | --- | --- |
| 1 | Grill & specify (`sdd-spec`) | **Main agent** (never a subagent) | Original / main model | Asks grilling depth first (unless already stated or a ready `<stem>.spec.md` exists); keeps user Q&A and judgment in the main thread |
| 2 | Stage selection gate | **Main agent** | Original / main model | Recommends whether `sdd-plan` and/or `sdd-criteria` should run and asks the user once to confirm |
| 3 | Plan (`sdd-plan`, if chosen) | Fresh subagent | **Same model as main agent** (inherit) | Clean context window with full reasoning strength for architecture and file design |
| 4 | Criteria (`sdd-criteria`, if chosen) | Fresh subagent | **Midsize model** | Translates spec/plan into `<stem>.criteria.md` and red pre-implementation tests |
| 5 | Implement (`sdd-implement`) | Fresh subagent | **Midsize model** (or **same model** when no plan exists and design is complex) | Implements behavior, turns red tests green, returns evidence (escalates blockers or test-edit permission requests to main agent) |
| 6 | Independent review | Fresh subagent | **Midsize model** | Read-only check of diff and evidence against spec, criteria, and ADRs; severe bugs trigger a fix/re-review loop, while minor findings and pending human checks are recorded in `<stem>.auto.md` |
| 7 | Wrap-up (`sdd-wrapup`) | Fresh subagent | **Small model** | Uses a concise design summary passed in its brief to update docs/manifest, tick boxes, clean `scratch/<stem>/`, and archive without re-running tests |

### Stage Recommendation Heuristics (Step 2)

After writing (or reading) `<stem>.spec.md`, the main agent assesses the task and codebase and recommends each optional stage independently:

- **Recommend `sdd-plan`** when the work involves non-trivial architecture, cross-module or cross-layer boundaries, multi-step ordering, schema/data migrations, or a high volume of file changes.
- **Recommend `sdd-criteria`** when the feature is sensitive or high-risk (auth, permissions, money, data integrity, external side effects, tricky edge cases), regression-prone, or well-suited to automated test proof.

The user may accept the recommendation or pick any subset (both, either one, or neither — going straight from `<stem>.spec.md` to `sdd-implement`). Once confirmed, `sdd-auto` runs through `sdd-wrapup` without intermediate document-approval stops, interrupting only for genuine behavioral ambiguities, unresolved severe blockers, or permission to edit a protected test. For an epic phase, `sdd-auto` wraps up only that phase and stops without starting the next phase.

## Change Boundaries

- **`sdd-epic`** owns `<epic>-initial.md` and `<epic>.master.md` only.
- **`sdd-spec`** owns `<stem>.spec.md` only; it records stale manifest candidates at the bottom of the spec without editing them yet.
- **`sdd-plan`** owns `<stem>.planning.md` only; it never edits `<stem>.spec.md`, `<stem>.criteria.md`, tests, or production code.
- **`sdd-criteria`** owns `<stem>.criteria.md` and new pre-implementation tests; it never edits `<stem>.spec.md`, `<stem>.planning.md`, or production code.
- **`sdd-implement`** owns production code, deferred tests, in-scope manifest updates, `scratch/<stem>/`, and completion status markers; it never silently edits spec/plan/criteria requirements and must explain and get user approval before editing pre-existing or criteria-authored tests.
- **`sdd-wrapup`** owns `reference/*.ref.md` capture, remaining manifest updates, checkbox closeout, scratch cleanup, and moving finished folders to `.agents/plans/archive/`; it never runs tests or prompts the user to run them.
