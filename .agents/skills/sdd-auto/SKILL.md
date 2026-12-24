---
name: sdd-auto
description: "Orchestrate one coding task or one named epic phase end to end from whatever SDD stage it has reached — a verbal prompt, <stem>.initial.md, a spec, a plan or criteria file (including an embedded ## Spec), the task folder, or partly built work — grilling inline only when no spec exists, letting the user pick the remaining optional stages (plan, criteria, post-implementation tests, pre-wrapup reviewer), delegating stage work to fresh subagents when the user invokes delegator, tracking state in .agents/plans/<stem>/<stem>.auto.md, and wrapping up cleanly. Use when the user asks to run, continue, resume, or reopen orchestrated SDD delivery for a task or single epic phase, points at a task folder or any of its SDD files, or invokes /sdd-auto. Never runs a whole epic."
---

# SDD Auto

Orchestrate **one standalone coding task** or **one named epic phase** from whatever stage it has reached through wrap-up with minimal user interruptions. Follow [`sdd-lifecycle.ref.md`](../../reference/sdd-lifecycle.ref.md), execute target repo stage skills (`.agents/skills/<skill>/SKILL.md`, falling back to `sdd-lifecycle.ref.md` if absent) instead of duplicating their rules, and track state in `<stem>.auto.md`. Coding work only; for repeatable operational procedures, offer `flow-write` instead.

## 1. Scope, Target Repo, and Authority

- **Single unit of work:** One task or one numbered phase (`01-<phase-slug>`) from `<epic>.master.md`, entered at whatever stage it has reached (see [Entry Resolution](#3-entry-resolution)). Reject running a whole `<epic>.master.md`; ask the user to pick one phase. Never start the next phase.
- **Manifest first:** Read target `AGENTS.md` and [`routing.rule.md`](../../rules/routing.rule.md), then load **`.agents/rules/testing.rule.md` (when present)** alongside relevant `.agents/adr/*.adr.md`, `.agents/rules/`, and `.agents/reference/*.ref.md` docs before digging into code alone.
- **Authorization and pauses:** Confirming optional stages in Step 2 (or naming them in the invocation) authorizes stage transitions, delegation, `scratch/<stem>/` cleanup, and closeout without intermediate document-approval stops or extra code-start prompts. Pause **only** for: (1) behavioral ambiguity or scope contradiction (including a blocking gap in an existing spec source or artifacts that contradict each other), (2) permission to edit or remove a pre-existing or criteria-authored test (with explanation), (3) unresolved post-implementation test failures, or (4) serious pre-wrapup reviewer findings.

## 2. Delegation (When the User Invokes `delegator`)

[`delegator`](../../personas/delegator.agent.md) is optional. When the user invokes it, follow it with the customizations below, which override its defaults where they differ. Without `delegator`, the main agent runs every stage itself in order with the same stage boundaries, inputs, and return contracts; the "Fresh subagent" labels in the [Stage Sequence](#4-stage-sequence) apply only when delegating, and a reviewer run in the main agent is reported as not independent.

- **Isolation:** Spawn stage workers without the full parent transcript when supported (e.g., `fork_turns: "none"`). Dependent stages stay sequential; parallel read-only helpers are fine, never parallel edits to the same files. If delegation is unavailable, disclose the fallback and run in the main agent without claiming a fresh independent review.
- **Model routing:** Main agent runs Entry Resolution and Steps 1–2 on the original model. `sdd-plan` runs on the **same model as main agent** (inherit). `sdd-criteria` runs on a **midsize model** when `.agents/rules/testing.rule.md` clearly governs the touched modules, or a **large model** when `testing.rule.md` is absent or test-strategy judgment is complex/high-risk. The pre-wrapup reviewer runs on a **large model**. `sdd-implement` runs on a **midsize model** (or **large model** when no plan exists and design is complex). Post-implementation test run uses a **small or midsize model**. `sdd-wrapup` uses a **small model**.
- **Explicit handoff brief:** Every worker brief states absolute target repo and skill paths, exact task/phase ID, explicit input/output paths including the resolved spec source (requiring direct file reads, not summary guessing), relevant ADRs/rules (including `.agents/rules/testing.rule.md` when present)/`reference/*.ref.md`, settled user decisions and approved assumptions (including gap-check decisions recorded in `<stem>.auto.md`), allowed edit scope and protected files, and a compact return contract (`status: done | blocked`, actual artifact paths, changed files, checks/evidence, unresolved questions).
- **Verify and retry:** Verify each returned artifact exists and fits scope before launching the next stage; pass actual paths forward and spot-check consequential claims. If a worker misses scope due to an unclear brief, tighten the brief and retry once rather than silently redoing volume work in the main agent.

## 3. Entry Resolution

Run this in the main agent before any stage, whatever the user pointed at. Continue from the first unfinished stage; never repeat finished work or ask for anything the files already answer.

1. **Resolve the pointer to one stem and folder:**
   - **Verbal prompt with no existing files:** a new task; Step 1 writes into `.agents/plans/<task>/`.
   - **Task folder** (`.agents/plans/<task>/`): its `<task>.*` files. If the folder holds files for more than one stem, ask which.
   - **Any SDD file** (`<stem>.initial.md`, `.spec.md`, `.planning.md`, or `.criteria.md`): that file's folder and stem.
   - **Epic phase:** a named phase, or a file whose stem is a numbered phase ID in a folder holding `<epic>.master.md`. An epic folder or `<epic>.master.md` with no phase named → ask the user to pick one, recommending the first unchecked phase.
   - **`<stem>.auto.md` exists for the resolved stem** → Resume (Section 5) instead of the rest of this section. A folder under `.agents/plans/archive/` → Reopen (Section 5). Exception: a `<stem>.auto.md` written by `code-auto` (its header says so) is not a checkpoint to resume. Treat its `## Spec` as the starting context for Step 1 grilling, as with `<stem>.initial.md`, and continue below; when creating this run's checkpoint in step 7, replace that file and note the earlier `code-auto` run under `Decisions and pause notes`.

   Then list every `<stem>.*` file in the folder. Do not rely on links alone: plan and criteria files link back to the spec, but the spec does not link forward. For an epic phase, also read `<epic>.master.md` for phase boundaries.
2. **Resolve the spec source** per [Spec Resolution](../../reference/sdd-lifecycle.ref.md#spec-resolution-single-source-of-truth): `<stem>.spec.md`, else the `## Spec` section of `<stem>.planning.md`, else that of `<stem>.criteria.md`. Never write a second spec beside an embedded one. Check the present artifacts against each other (for example, a spec edited after the plan was written); if they contradict on intended behavior, pause under condition (1).
3. **Detect progress** from file contents and the repo, not file existence alone: plan `todos` statuses and checkboxes, the criteria's red-test records, and `git status` / diff for changes to files the plan or criteria name. When it is unclear whether implementation started, run the narrow red-test command recorded in `<stem>.criteria.md`.
4. **Pick the entry stage** — the first unfinished one:

   | Found | Enter at |
   | --- | --- |
   | Verbal prompt only, or only `<stem>.initial.md` | Step 1 (grill and specify) |
   | A spec source (standalone or embedded), with or without plan and criteria, and no implementation yet | Gap check, then Step 2 with existing stages marked done |
   | Implementation started but not finished (some plan todos done, task changes in the diff, or red tests partly green) | Gap check, then Step 2 (tests and reviewer only), then Step 5 to finish the remaining work |
   | Implementation finished (all plan todos done, or a standalone `sdd-implement` closeout) | Step 2 (tests and reviewer only), then Step 6 |

5. **Gap check, not re-grilling:** When a spec source exists, skip the grilling-depth question and read the spec source for blocking behavioral gaps only. Ask about a real gap one question at a time with a recommended answer. Record each answer in a standalone `<stem>.spec.md` under `sdd-spec` rules; when the spec is embedded, record it under `Decisions and pause notes` in `<stem>.auto.md` instead, and never edit a plan or criteria file from the main agent. If an answer changes behavior that an existing plan or criteria file already covers, rerun that stage (Step 3 or 4) on the existing file with the decision before implementing.
6. **Record the baseline** before any worker edits code or tests, so review and wrap-up isolate this task's delta (including untracked files) from unrelated work. Entering before implementation: the current `git status` / diff summary marks pre-existing work. Entering after implementation started: the delta must include this task's earlier changes, so use the merge-base with the main branch on a feature branch, or the uncommitted changes on the main branch; if neither isolates the task's changes, add that question to the Step 2 question.
7. **Create `<stem>.auto.md`** (Section 5) now, recording the entry stage, the pointer, the spec source, the artifacts found, and the baseline.

## 4. Stage Sequence

Start at the entry stage from Section 3 and skip stages already done or not chosen.

1. **Grill and specify ([`sdd-spec`](../sdd-spec/SKILL.md)) — Main agent (main model).** Only when no spec source exists. Never delegate grilling. Ask grilling depth (`Deep` / `Standard` / `Light`) unless stated; seed from `<stem>.initial.md` if present; delegate only bounded read-only fact-finding; write `<stem>.spec.md` and record it as the spec source in `<stem>.auto.md`.
2. **Optional-stage selection — Main agent (main model).** Once a spec source exists (written in Step 1 or found at entry), state in one short line what was found (artifacts, spec source, implementation progress), present tailored recommendations for the stages that remain, and ask the user **once** (use `AskQuestion` when available) which to include. Do not offer a stage whose artifact already exists unless the user asks to refresh it; once `<stem>.criteria.md` exists, do not offer Planning (`sdd-plan` always runs before `sdd-criteria`); once implementation has started, offer only the post-implementation test run and the reviewer. If the user already named the stages in the invocation (for example, `/sdd-auto .agents/plans/<task>/ criteria and tests, no reviewer`), skip the question.
   - **Planning (`sdd-plan`)** — recommend for complex architecture, cross-module boundaries, multi-step sequencing, migrations, or high file volume.
   - **Criteria (`sdd-criteria`)** — recommend for risk-sensitive work (auth, permissions, safety/hardware, money, data integrity, external side effects, tricky edge cases), regression-prone areas, or work that benefits from an explicit verification contract (integration/simulator/HIL/on-device procedures or targeted tests per `.agents/rules/testing.rule.md` — `sdd-criteria` may deliberately skip unit tests when `testing.rule.md` favors higher-level, hardware, or static/smoke proof).
   - **Post-implementation test run** — recommend when the repo has relevant automated checks per `.agents/rules/testing.rule.md` (build/static, integration, simulator, automated HIL, or targeted unit tests) or when criteria exist or are selected (`sdd-wrapup` never runs tests).
   - **Pre-wrapup reviewer** — recommend for complex, high-volume, or risk-sensitive changes.

   Accept any subset, including none (→ Step 5, or Step 8 when implementation is already finished).
3. **Plan ([`sdd-plan`](../sdd-plan/SKILL.md), if chosen) — Fresh subagent (same model as main agent).** Pass the resolved spec source, `.agents/rules/testing.rule.md` (if present), expected `<stem>.planning.md` path, and assigned implementer tier/complexity so `sdd-plan` infers Standard vs High-detail without asking. Escalate unresolved behavioral gaps to the main agent.
4. **Criteria ([`sdd-criteria`](../sdd-criteria/SKILL.md), if chosen) — Fresh subagent (midsize model; large model if `testing.rule.md` is absent or test-strategy judgment is complex).** Pass the resolved spec source, `.agents/rules/testing.rule.md` (if present), and `<stem>.planning.md` (if present) plus expected `<stem>.criteria.md` path. Follows `testing.rule.md` (or value-first defaults) to choose proof tiers (including HIL/on-device procedures or zero unit tests where warranted), preserves production integrity, skips unit tests when no plan exists, and surfaces any test-pruning candidates.
5. **Implement ([`sdd-implement`](../sdd-implement/SKILL.md)) — Fresh subagent (midsize model; large model if no plan and complex).** Pass the resolved spec source, `.agents/rules/testing.rule.md` (if present), optional plan/criteria (or recorded absence), `<stem>.auto.md`, and optional master phase. If implementation had already started at entry, say so, so `sdd-implement` continues the remaining work instead of reproducing the red state. Under `sdd-auto`: follow the criteria's `Verification strategy` (turning runnable criteria red tests green when present, skipping broader post-build test runs if declined in Step 2, and never padding with unrequested unit tests), defer reference/flow updates, final checkbox closeout, and `scratch/<stem>/` cleanup to Step 8, return a concise design summary (changed interfaces, commands, and behavior) for reviewer and `sdd-wrapup`, and escalate blockers or protected-test edit/removal requests (including test-pruning candidates) to the main agent.
6. **Post-implementation test run (if chosen) — Fresh subagent or Step 5 closeout (small or midsize model).** Run the repo's relevant automated checks in `.agents/rules/testing.rule.md` priority order before wrap-up (leaving any HIL/on-device/human checks clearly recorded as pending). If failures cannot be resolved in scope without editing or removing protected tests, stop, report exact failures, and ask the user.
7. **Pre-wrapup reviewer (if chosen) — Fresh subagent (large model, read-only).** Apply [`reviewer.agent.md`](../../personas/reviewer.agent.md) when present. Supply the resolved spec source (plus gap-check decisions from `<stem>.auto.md`), optional criteria/plan (or recorded absence), relevant ADRs/rules (including `.agents/rules/testing.rule.md` when present)/`reference/*.ref.md`, the baseline, full run diff (including untracked files), and evidence locations — never pass the implementer's conclusions as the verdict. Verify observable behavior against spec/criteria (not just plan compliance), safety, ADR compliance, and verification alignment with `testing.rule.md` (flagging both real proof gaps and low-value mock-heavy unit-test bloat, without demanding unit tests that `testing.rule.md` excludes), and list stale `reference/*.ref.md` or affected `.agents/flows/` for Step 8 (not as a Serious pause, since `sdd-wrapup` owns them). **Never auto-fix:**
   - **Serious** (broken core workflow, data loss, security failure, material spec/ADR violation, or unresolved failing check): **stop, explain the findings clearly to the user, and wait for directions — never spawn an automatic fix loop.**
   - **Minor** (bounded low-impact defect): record in `<stem>.auto.md` and report at closeout without blocking wrap-up.
   - **Human check pending** (needs unavailable human access, hardware, environment, or judgment): record reason, exact steps, inputs, and expected outcome; never mark passed or relabel a failing automated check as human-only or minor.
8. **Wrap-up ([`sdd-wrapup`](../sdd-wrapup/SKILL.md)) — Fresh subagent (small model).** Force **Task** or **Epic phase** mode (never whole-epic). Pass exact artifact paths, `<stem>.auto.md`, and the concise design summary plus any reviewer doc/flow notes so it proactively updates/creates affected `.agents/reference/*.ref.md` files and updates affected `.agents/flows/`, ticks completed checkboxes (leaving pending human checks and minor findings explicitly annotated, never falsely checked), preserves durable evidence before cleaning `scratch/<stem>/` (verifying deletion stays strictly inside target `scratch/`), repairs links, and archives: standalone `.agents/plans/<task>/` moves as a whole to `.agents/plans/archive/<task>/`; for an epic phase, tick only the matching phase in `<epic>.master.md`, keep `<epic>.master.md`, `<epic>.initial.md`, and phase files in `.agents/plans/<epic>/` while other phases remain (archiving early only if explicitly asked), and stop without starting the next phase. `sdd-wrapup` never runs flows or tests.

## 5. Checkpoint (`<stem>.auto.md`), Resume, and Reopen

Create `.agents/plans/<task>/<task>.auto.md` (or `.agents/plans/<epic>/<01-phase-slug>.auto.md`) during Entry Resolution and update it after every stage and before any pause. Link spec/plan/criteria instead of copying their prose. Never write secret values or sensitive data into `.agents/`.

```markdown
# <Title> Auto Run

- **Target:** `<repo-path>` | **Unit:** `<task>` or `<epic> / <01-phase-slug>`
- **Entered at:** `<stage>` from `<folder, file, or verbal prompt>` | **Spec source:** `<stem>.spec.md` or `<stem>.planning.md` / `<stem>.criteria.md` `## Spec`
- **Current stage:** `<stage>` | **Status:** `in-progress` | `paused` | `completed`
- **Chosen optional stages:** Plan (`yes/no/existing`), Criteria (`yes/no/existing`), Post-impl tests (`yes/no`), Reviewer (`yes/no`)
- **Baseline:** `<clean, list of pre-existing modified/untracked files, or merge-base commit>`
- **Artifacts:** links to `.initial.md`, `.master.md`, `.spec.md`, `.planning.md`, `.criteria.md` (as present)

## Delegation log
- `<stage>` — `<model (tier) or main agent>` — `<status>` — `<changed files / key output>`

## Verification evidence
- `<check/command>` — `<result>` — `<commit/diff state checked>` _(later edits invalidate affected proof)_

## Review findings and pending human checks
- **Serious:** `<none or findings with file:line, trigger, impact>`
- **Minor:** `<none or findings>`
- **Human checks pending:** `<none or exact steps + expected outcome>`

## Decisions and pause notes
- `<settled decisions, gap-check answers for an embedded spec, approved test edits, or reason paused>`
```

- **Resume:** Read `<stem>.auto.md` and inspect actual files and `git status` — file existence alone does not prove stage completion. Fold in artifacts or changes made outside the run since the last update (for example, a plan written with standalone `sdd-plan`) and record them. Revalidate verification or review evidence invalidated by subsequent edits; do not replay completed stages or recreate red tests after implementation has started.
- **Reopen (failed human check):** Locate `<stem>.auto.md` (restoring the archived task folder to `.agents/plans/<task>/` without overwriting existing files, or using active phase files in `.agents/plans/<epic>/`). Keep prior evidence as history, record the failed human check, reset affected checkboxes (and only the matching master phase if applicable), and resume implementation → chosen verification/review → wrap-up under the existing spec source and criteria (asking only if behavior must change).

## 6. Final Report

Keep the closing reply short: entry stage, completed/archived paths (linking `<stem>.auto.md`), updated or created `reference/*.ref.md` and `.agents/flows/` files, verification scope (plus any delegation or independent-review limitation), pending human checks, and minor findings. If an epic's final phase just finished, note that the user may run whole-epic `sdd-wrapup` when ready.
