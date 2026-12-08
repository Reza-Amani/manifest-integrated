---
name: sdd-auto
description: "Orchestrate one coding task or one named epic phase end to end — grilling inline, letting the user pick optional stages (plan, criteria, post-implementation tests, pre-wrapup reviewer), delegating stage work to fresh subagents via delegator, tracking state in .agents/plans/<stem>/<stem>.auto.md, and wrapping up cleanly. Use when the user asks to run, resume, or reopen orchestrated SDD delivery for a task or single epic phase, or invokes /sdd-auto. Never runs a whole epic."
---

# SDD Auto

Orchestrate **one standalone coding task** or **one named epic phase** from grilling through wrap-up with minimal user interruptions. Follow [`sdd-lifecycle.ref.md`](../../reference/sdd-lifecycle.ref.md), execute target repo stage skills (`.agents/skills/<skill>/SKILL.md`, falling back to `sdd-lifecycle.ref.md` if absent) instead of duplicating their rules, and track state in `<stem>.auto.md`. Coding work only; for repeatable operational procedures, offer `flow-write` instead.

## 1. Scope, Target Repo, and Authority

- **Target repo:** Single open repo → that repo. Two open folders (`manifest-integrated` + another repo) → the other repo. Ambiguous multi-root workspace → ask before writing. Never write another project's files inside `manifest-integrated` or a hub/template repo.
- **Single unit of work:** Resolve one task (from a verbal prompt, `<stem>.initial.md`, or ready `<stem>.spec.md`) or one numbered phase (`01-<phase-slug>`) from `<epic>.master.md`. Reject running a whole `<epic>.master.md`; ask the user to pick one phase. Never start the next phase.
- **Manifest first:** Read target `AGENTS.md` and [`routing.rule.md`](../../rules/routing.rule.md), then load relevant `.agents/adr/*.adr.md`, `.agents/rules/`, and `.agents/reference/*.ref.md` docs before digging into code alone.
- **Authorization and pauses:** Confirming optional stages in Step 2 authorizes stage transitions, delegation, `scratch/<stem>/` cleanup, and closeout without intermediate document-approval stops or extra code-start prompts. Pause **only** for: (1) behavioral ambiguity or scope contradiction, (2) permission to edit a pre-existing or criteria-authored test (with explanation), (3) unresolved post-implementation test failures, or (4) serious pre-wrapup reviewer findings.

## 2. Delegation and Fresh-Worker Contract

Automatically adopt [`delegator.agent.md`](../../personas/delegator.agent.md) in the main agent (even without `@delegator`): announce assumed harness, requested model, and task size, and disclose overrides or fallbacks. Subagents do **not** inherit `delegator`.

- **Isolation:** Spawn stage workers without the full parent transcript when supported (e.g., `fork_turns: "none"`). Dependent stages stay sequential; parallel read-only helpers are fine, never parallel edits to the same files. If delegation is unavailable, disclose the fallback and run in the main agent without claiming a fresh independent review.
- **Model routing (`sdd-auto` overrides `delegator` defaults where noted):** Main agent runs Steps 1–2 on the original model. `sdd-plan` runs on the **same model as main agent** (inherit). `sdd-criteria` and pre-wrapup reviewer run on a **midsize model**. `sdd-implement` runs on a **midsize model** (or **same model** when no plan exists and design is complex). Post-implementation test run uses a **small or midsize model**. `sdd-wrapup` uses a **small model**.
- **Explicit handoff brief:** Every worker brief states absolute target repo and skill paths, exact task/phase ID, explicit input/output paths (requiring direct file reads, not summary guessing), relevant ADRs/rules/`reference/*.ref.md`, settled user decisions and approved assumptions, allowed edit scope and protected files, and a compact return contract (`status: done | blocked`, actual artifact paths, changed files, checks/evidence, unresolved questions).
- **Verify and retry:** Verify each returned artifact exists and fits scope before launching the next stage; pass actual paths forward and spot-check consequential claims. If a worker misses scope due to an unclear brief, tighten the brief and retry once rather than silently redoing volume work in the main agent.

## 3. Stage Sequence

1. **Grill and specify ([`sdd-spec`](../sdd-spec/SKILL.md)) — Main agent (main model).** Never delegate grilling. Ask grilling depth (`Deep` / `Standard` / `Light`) unless stated; seed from `<stem>.initial.md` if present; delegate only bounded read-only fact-finding; write `<stem>.spec.md`. If a ready `<stem>.spec.md` already exists, do a brief gap check and enter at Step 2 without repeating resolved grilling.
2. **Optional-stage selection — Main agent (main model).** Once `<stem>.spec.md` is ready, present tailored recommendations and ask the user **once** (use `AskQuestion` when available) which optional stages to include:
   - **Planning (`sdd-plan`)** — recommend for complex architecture, cross-module boundaries, multi-step sequencing, migrations, or high file volume.
   - **Criteria (`sdd-criteria`)** — recommend for risk-sensitive work (auth, permissions, money, data integrity, external side effects, tricky edge cases), regression-prone areas, or strong automated-test fit.
   - **Post-implementation test run** — recommend when the repo has an automated test suite or `sdd-criteria` is selected (`sdd-wrapup` never runs tests).
   - **Pre-wrapup reviewer** — recommend for complex, high-volume, or risk-sensitive changes.
   Accept any subset (including skipping all four → `sdd-spec` → `sdd-implement` → `sdd-wrapup`). Record the pre-run git baseline (`git status` / diff summary) in `<stem>.auto.md` before any worker edits code or tests so later review and wrap-up isolate this run's delta (including untracked files) from pre-existing work.
3. **Plan ([`sdd-plan`](../sdd-plan/SKILL.md), if chosen) — Fresh subagent (same model as main agent).** Pass `<stem>.spec.md`, expected `<stem>.planning.md` path, and assigned implementer tier/complexity so `sdd-plan` infers Standard vs High-detail without asking. Escalate unresolved behavioral gaps to the main agent.
4. **Criteria ([`sdd-criteria`](../sdd-criteria/SKILL.md), if chosen) — Fresh subagent (midsize model).** Pass `<stem>.spec.md` and `<stem>.planning.md` (if run) plus expected `<stem>.criteria.md` path. Preserves production-integrity rules and skips unit tests when no plan exists.
5. **Implement ([`sdd-implement`](../sdd-implement/SKILL.md)) — Fresh subagent (midsize model; main model if no plan and complex).** Pass `<stem>.spec.md`, optional plan/criteria (or recorded absence), `<stem>.auto.md`, and optional master phase. Under `sdd-auto`: turn criteria red tests green (if `sdd-criteria` ran), skip broader post-build test runs if declined in Step 2, defer reference/flow updates, final checkbox closeout, and `scratch/<stem>/` cleanup to Step 8, return a concise design summary (changed interfaces, commands, and behavior) for reviewer and `sdd-wrapup`, and escalate blockers or protected-test edit requests to the main agent.
6. **Post-implementation test run (if chosen) — Fresh subagent or Step 5 closeout (small or midsize model).** Run the repo's relevant tests and required checks before wrap-up. If failures cannot be resolved in scope without editing protected tests, stop, report exact failures, and ask the user.
7. **Pre-wrapup reviewer (if chosen) — Fresh subagent (midsize model, read-only).** Apply [`reviewer.agent.md`](../../personas/reviewer.agent.md) when present. Supply `<stem>.spec.md`, optional criteria/plan (or recorded absence), relevant ADRs/rules/`reference/*.ref.md`, pre-run baseline, full run diff (including untracked files), and evidence locations — never pass the implementer's conclusions as the verdict. Verify observable behavior against spec/criteria (not just plan compliance), safety, ADR compliance, and list stale `reference/*.ref.md` or affected `.agents/flows/` for Step 8 (not as a Serious pause, since `sdd-wrapup` owns them). **Never auto-fix:**
   - **Serious** (broken core workflow, data loss, security failure, material spec/ADR violation, or unresolved failing check): **stop, explain the findings clearly to the user, and wait for directions — never spawn an automatic fix loop.**
   - **Minor** (bounded low-impact defect): record in `<stem>.auto.md` and report at closeout without blocking wrap-up.
   - **Human check pending** (needs unavailable human access, hardware, environment, or judgment): record reason, exact steps, inputs, and expected outcome; never mark passed or relabel a failing automated check as human-only or minor.
8. **Wrap-up ([`sdd-wrapup`](../sdd-wrapup/SKILL.md)) — Fresh subagent (small model).** Force **Task** or **Epic phase** mode (never whole-epic). Pass exact artifact paths, `<stem>.auto.md`, and the concise design summary plus any reviewer doc/flow notes so it proactively updates/creates affected `.agents/reference/*.ref.md` files and updates affected `.agents/flows/`, ticks completed checkboxes (leaving pending human checks and minor findings explicitly annotated, never falsely checked), preserves durable evidence before cleaning `scratch/<stem>/` (verifying deletion stays strictly inside target `scratch/`), repairs links, and archives: standalone `.agents/plans/<task>/` moves as a whole to `.agents/plans/archive/<task>/`; for an epic phase, tick only the matching phase in `<epic>.master.md`, keep `<epic>.master.md`, `<epic>.initial.md`, and phase files in `.agents/plans/<epic>/` while other phases remain (archiving early only if explicitly asked), and stop without starting the next phase. `sdd-wrapup` never runs flows or tests.

## 4. Checkpoint (`<stem>.auto.md`), Resume, and Reopen

Create `.agents/plans/<task>/<task>.auto.md` (or `.agents/plans/<epic>/<01-phase-slug>.auto.md`) once `<stem>.spec.md` exists and update it after every stage and before any pause. Link spec/plan/criteria instead of copying their prose. Never write secret values or sensitive data into `.agents/`.

```markdown
# <Title> Auto Run

- **Target:** `<repo-path>` | **Unit:** `<task>` or `<epic> / <01-phase-slug>`
- **Current stage:** `<stage>` | **Status:** `in-progress` | `paused` | `completed`
- **Chosen optional stages:** Plan (`yes/no`), Criteria (`yes/no`), Post-impl tests (`yes/no`), Reviewer (`yes/no`)
- **Pre-run baseline:** `<clean or list of pre-existing modified/untracked files>`
- **Artifacts:** links to `.initial.md`, `.master.md`, `.spec.md`, `.planning.md`, `.criteria.md` (as present)

## Delegation log
- `<stage>` — `<model (tier)>` — `<status>` — `<changed files / key output>`

## Verification evidence
- `<check/command>` — `<result>` — `<commit/diff state checked>` _(later edits invalidate affected proof)_

## Review findings and pending human checks
- **Serious:** `<none or findings with file:line, trigger, impact>`
- **Minor:** `<none or findings>`
- **Human checks pending:** `<none or exact steps + expected outcome>`

## Decisions and pause notes
- `<settled decisions, approved test edits, or reason paused>`
```

- **Resume:** Read `<stem>.auto.md` and inspect actual files and `git status` — file existence alone does not prove stage completion. Revalidate verification or review evidence invalidated by subsequent edits; do not replay completed stages or recreate red tests after implementation has started.
- **Reopen (failed human check):** Locate `<stem>.auto.md` (restoring the archived task folder to `.agents/plans/<task>/` without overwriting existing files, or using active phase files in `.agents/plans/<epic>/`). Keep prior evidence as history, record the failed human check, reset affected checkboxes (and only the matching master phase if applicable), and resume implementation → chosen verification/review → wrap-up under the existing spec/criteria (asking only if behavior must change).

## 5. Final Report

Keep the closing reply short: completed/archived paths (linking `<stem>.auto.md`), updated or created `reference/*.ref.md` and `.agents/flows/` files, verification scope (plus any delegation or independent-review limitation), pending human checks, and minor findings. If an epic's final phase just finished, note that the user may run whole-epic `sdd-wrapup` when ready.
