---
name: sdd-epic
description: "Interview the user at epic level to turn a large coding task or existing <epic>.initial.md exploration into a high-level phased roadmap (.agents/plans/<epic>/<epic>.master.md) while preserving initial intent in <epic>.initial.md. Re-engages repo ADRs, rules, and reference docs, reconciles off-leash exploration ideas, validates independent phases, and stops before phase specs, implementation plans, criteria, or code. Use when the user asks to grill an epic, create a master plan, break a large coding task into phases, turn an exploration into an epic roadmap, or invokes /sdd-epic."
---

Adapted from [mattpocock/skills](https://github.com/mattpocock/skills) — see [`THIRD_PARTY_NOTICES.md`](../../../THIRD_PARTY_NOTICES.md).

# SDD Epic

Turn a large, multi-day coding idea — from a verbal explanation or an existing `.agents/plans/<epic>/<epic>.initial.md` — into a high-level master roadmap in `.agents/plans/<epic>/<epic>.master.md` with clear architecture, boundaries, and independently plannable numbered phases. Follow the canonical [SDD flow](../../reference/sdd-lifecycle.ref.md) and [plans layout](../../plans/README.md).

Do not write phase specs, file-level implementation plans, acceptance criteria, tests, or production code. `sdd-epic` is for **coding work only** — if the user is describing a repeatable operational procedure rather than a coding epic, say so early and offer `flow-write` instead of opening `.agents/plans/`.

## Target Repo and Inputs

1. **Resolve the target repository first:**
   - Single open repo → that repo is the target.
   - Two open folders (`manifest-integrated` + another repo) → the other repo is the target.
   - Multiple open folders (such as alongside `manifests-hub` or sibling templates) where the destination is ambiguous → ask which repo is the target before writing any file. If only template or hub repos are open and the user is not explicitly developing the template itself, ask them to open or confirm the target repo first. Never write epic files for another project inside `manifest-integrated`.
2. **Identify inputs:**
   - **Initial explanation:** either the user's verbal description of the epic or an existing `.agents/plans/<epic>/<epic>.initial.md` (written by the user or produced by `sdd-explore`).
   - **Epic slug (`<epic>`):** a short dash-case name for `.agents/plans/<epic>/`. When continuing from an existing `<stem>.initial.md`, reuse its folder and `<stem>` as `<epic>` unless the user asks to rename it.
   - **Existing roadmap (revision mode):** if `.agents/plans/<epic>/<epic>.master.md` already exists and the user asks to revise it, read both `<epic>.initial.md` and `<epic>.master.md` first and update `<epic>.master.md` without rewriting `<epic>.initial.md`.

## Phase 1: Re-Engage the Manifest and Choose Grilling Depth

Unlike off-leash `sdd-explore`, `sdd-epic` re-engages the target repository's manifest before grilling:

1. Read the target repo's root [`AGENTS.md`](../../../AGENTS.md) and [`routing.rule.md`](../../rules/routing.rule.md).
2. Read relevant `.agents/adr/*.adr.md`, `.agents/rules/` (including [`terms.rule.md`](../../rules/terms.rule.md) and any domain rules such as `authority.rule.md` or `data-handling.rule.md`), and matching `.agents/reference/*.ref.md` docs (subsystem mechanics, interfaces, external systems) before inspecting raw code. Look up repository facts yourself rather than asking the user.
3. If `.agents/plans/<epic>/<epic>.initial.md` exists, read it thoroughly. Carry forward user-highlighted points, settled agreements, verified findings, and ruled-out ideas (with their reasons) so you never re-ask settled items or resurrect dead ends. Note any off-leash `sdd-explore` ideas that conflict with accepted ADRs, domain rules, or current boundaries so you can surface them explicitly during grilling.
4. **Ask the user to choose a grilling depth** (skip only if the user already stated their preferred depth in the prompt; use `AskQuestion` when available):
   - **`Standard` (Recommended)** — ask one question at a time only about genuine epic-level trade-offs, unclear boundaries, ADR tensions, architectural choices, and phase splits; infer straightforward details and list those assumptions before writing `<epic>.master.md`.
   - **`Deep`** — walk every branch of the epic design tree one question at a time, stress-testing cross-phase risks, migration/recovery boundaries, ADR and rule alignment, and domain terminology against `terms.rule.md`.
   - **`Light`** — ask only blocking essentials where guessing risks the wrong architecture or phase split (zero to a few questions); infer the rest and list assumptions before writing.

## Phase 2: Preserve `<epic>.initial.md`

Use `.agents/plans/<epic>/<epic>.initial.md` as the durable record of the epic's starting intent:

- **If `<epic>.initial.md` already exists** (from `sdd-explore` or the user), keep it untouched — never overwrite or rewrite it.
- **If starting from a verbal prompt** (no `<epic>.initial.md` exists yet), write a short, faithful capture of the user's starting words into `.agents/plans/<epic>/<epic>.initial.md` before writing `<epic>.master.md`. Do not add inferred requirements, architecture, or agent decisions to `<epic>.initial.md`.
- Show the captured intent to the user during the session and correct `<epic>.initial.md` if they say it does not match what they meant.

## Phase 3: Grill at Epic Level

Interview the user according to the chosen grilling depth. Ask **one question at a time**, wait for the answer, and provide a **recommended answer** with every question.

Explore only what is needed at the epic level:

- **Overall outcome** and who benefits;
- **Boundaries and non-goals** (what is explicitly out of scope for the epic);
- **Cross-phase requirements** and constraints that apply across multiple phases;
- **ADR, rule, and vocabulary reconciliation** — surface any tension between the epic (or off-leash `sdd-explore` notes) and accepted ADRs, domain rules, or [`terms.rule.md`](../../rules/terms.rule.md) so the user decides whether to conform or flag a future ADR supersession (never edit an accepted ADR here);
- **High-level architecture** — major components, system boundaries, and data or control flow (no file-level design);
- **Phase split, ordering, and dependencies** between phases.

Prune questions already settled in `<epic>.initial.md` or earlier chat messages, and look up factual repo questions directly in references, ADRs, and code. Stop questions from drifting into detailed behavioral scenarios, file paths, function signatures, test cases, or acceptance criteria — those belong to downstream `sdd-spec`, `sdd-plan`, and `sdd-criteria`.

Before writing `<epic>.master.md`, concisely list any carried-over settled points and inferred assumptions (especially in `Standard` and `Light` depths) so the user can correct them first.

## Phase 4: Validate the Phase Split

Pressure-test the proposed phases before writing `<epic>.master.md`. Each phase must:

- Deliver a **meaningful standalone outcome** on its own rather than leaving the system broken or half-wired;
- Fit comfortably into **one downstream SDD cycle** (`sdd-spec` → optional `sdd-plan`/`sdd-criteria` → `sdd-implement` → `sdd-wrapup`, or one `sdd-auto` run);
- State a clear boundary from earlier and later phases;
- List only true dependencies;
- Avoid implementing future phases early.

If a phase is too broad, split it. If two phases cannot be separated without duplicate work or an unusable intermediate state, combine or reorder them.

## Phase 5: Write `<epic>.master.md`

Write `.agents/plans/<epic>/<epic>.master.md` (keeping Markdown prose unwrapped — one line per paragraph).

Use YAML frontmatter with `name`, `overview`, `todos`, and `isProject: true`. Give every phase a numbered dash-case todo `id` (`01-<phase-slug>`, `02-<phase-slug>`, ...) and `status: pending`. Downstream phase artifacts (`<01-phase-slug>.spec.md`, `<01-phase-slug>.planning.md`, `<01-phase-slug>.criteria.md`, `<01-phase-slug>.auto.md`, and optional `<01-phase-slug>.initial.md`) use that exact numbered `id` as their filename stem inside `.agents/plans/<epic>/`. Mirror the same numbered phases as Markdown checkboxes in the body so future sessions can address phases unambiguously and `sdd-implement` / `sdd-wrapup` can check them off.

Use this structure:

```markdown
---
name: <Epic Title>
overview: "<One-to-two sentence summary of the epic's outcome and scope.>"
todos:
  - id: 01-<phase-slug>
    content: "Phase 1 — <short phase name>"
    status: pending
  - id: 02-<phase-slug>
    content: "Phase 2 — <short phase name>"
    status: pending
isProject: true
---

# <Epic> Master Plan

## Source

- Initial intent: [`<epic>.initial.md`](<epic>.initial.md)

## Intended outcome

Short, user-facing result of the epic.

## High-level requirements

Only requirements and constraints that apply across phases.

## High-level architecture

System boundaries and major flow. No file-level design.

## Phases

- [ ] **01-<phase-slug>: Phase 1 — <name>** — standalone phase outcome, boundary from other phases, and dependencies (or `None`).
- [ ] **02-<phase-slug>: Phase 2 — <name>** — standalone phase outcome, boundary from other phases, and dependencies (e.g., `Depends on 01-<phase-slug>`).

## Out of scope

Epic-wide non-goals (and key ruled-out directions carried over from `<epic>.initial.md` if applicable).
```

If epic-wide choices or reconciled `sdd-explore` ideas will require new or superseded ADRs, new terms, or cross-cutting reference updates later, add a brief optional `## Potential ADR or manifest impacts` section listing them without editing any ADR or manifest file now.

Do not add acceptance criteria, detailed behavioral scenarios, file paths, function signatures, test cases, or implementation steps. Link to per-phase files only after those files exist.

## Hand-Off

Tell the user which phase is ready first (usually `01-<phase-slug>`). Recommend running the next SDD stage for that **single phase** in a fresh session — typically `sdd-spec` (or `sdd-auto` for end-to-end delivery of that phase, or `sdd-plan` directly if the phase has low behavioral ambiguity). Note that downstream SDD skills run on one named phase at a time, never the whole master plan at once. Do not start phase specification, planning, or implementation unless the user explicitly asks.

## Guardrails and Completion Checks

- **Strict write boundary:** `sdd-epic` owns `.agents/plans/<epic>/<epic>.initial.md` (created only when none exists yet) and `.agents/plans/<epic>/<epic>.master.md` only. Never edit `source/`, tests, `.agents/adr/`, `.agents/rules/`, `.agents/reference/`, `.agents/flows/`, `backlog.plan.md`, or any phase artifact, and never write secret values or copy personal/financial data into `.agents/`.
- Existing `<epic>.initial.md` was preserved untouched, or verbal starting intent was captured faithfully without inferred requirements.
- `.agents/plans/<epic>/<epic>.master.md` sits inside the epic's dedicated folder in the target repo (never written to `manifest-integrated` when a separate target repo is open) and links to `<epic>.initial.md`.
- Every phase is independently plannable with a standalone outcome, numbered in both YAML frontmatter `todos` (`01-<phase-slug>`) and matching body checkboxes.
- No phase specs, file-level steps, test cases, or acceptance criteria were added.
