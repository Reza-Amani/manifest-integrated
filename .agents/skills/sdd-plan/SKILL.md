---
name: sdd-plan
description: "Turn a behavioral spec, verbal prompt, or single epic phase into a Cursor Plan Mode implementation plan at .agents/plans/<stem>/<stem>.planning.md (or <epic>/<01-phase-slug>.planning.md) without editing specs, adding criteria, or writing code. Use when the user asks to plan from a spec or prompt, create an implementation plan, or invokes /sdd-plan."
---

# SDD Plan

Research the repo and write a Cursor Plan Mode implementation plan (`<stem>.planning.md`). Owns `<stem>.planning.md` only — no spec edits, acceptance criteria, tests, code, or manifest edits.

## 1. Resolve Target Repo and Inputs

- **Target repo:** Single open repo → that repo. Two open folders (`manifest-integrated` + another repo) → the other repo. Ambiguous multi-root workspace → ask before writing. Never write another project's plan inside `manifest-integrated` or a hub/template repo, and never save under `~/.cursor/plans/` or `.cursor/plans/`.
- **Coding only:** If the work is a repeatable operational procedure rather than coding, say so and suggest `flow-write` instead of `.agents/plans/`.
- **Input:** `<stem>.spec.md`, a verbal prompt, or one named phase from `<epic>.master.md`. Reject a whole `<epic>.master.md` — ask the user to pick one numbered phase first.
- **Spec resolution:**
  - **`<stem>.spec.md` exists:** Treat it as the sole behavioral authority. Link to it relatively; never copy or edit it. If blocking gaps or contradictions exist, report them and pause (proceed only after user-approved assumptions; under `sdd-auto`, return unresolved behavior questions to the main agent).
  - **No `<stem>.spec.md` (verbal prompt or direct phase):** Ask brief clarifying questions only if the prompt is too vague to plan safely (reuse settled answers from chat or `<stem>.initial.md` when present). Write a concise plain-language `## Spec` near the top of `<stem>.planning.md` so downstream `sdd-criteria` and `sdd-implement` have one behavioral source.

## 2. Research Before Writing

1. Read target `AGENTS.md` and `.agents/rules/routing.rule.md`, then open relevant `.agents/adr/*.adr.md`, `.agents/rules/` (including `terms.rule.md`), and `.agents/reference/*.ref.md` docs before inspecting raw source code.
2. Verify affected files, symbols, call sites, and nearby tests directly in the repo; prefer facts over guesses. Nearby tests may inform feasibility and risks, but leave test-infrastructure discovery and test authoring to `sdd-criteria`.
3. Planning only — write no code or tests.

## 3. Choose Detail Level

- **Standard (default Cursor Plan Mode depth):** Real file paths, concrete per-file changes, named APIs/flags/shapes, 1:1 frontmatter `todos`, out-of-scope, manifest updates, and risks.
- **High-detail:** Use when the user asks, a smaller/cheaper model will implement, or the change is fragile (many files, subtle contracts, migrations). Adds exact signatures/fields/constants, short code sketches, symbol/line anchors, edge/failure paths, per-todo verification, and an explicit do-not-change list.

Standalone: ask once only if detail level is unclear and the implementer model was not stated (default to Standard). Under `sdd-auto`: infer detail level from the assigned implementer model and task complexity without asking.

## 4. Write `<stem>.planning.md`

- **Standalone task:** `.agents/plans/<task>/<task>.planning.md` (dash-case `<task>`; reuse `<stem>` and its folder if `<stem>.spec.md` or `<stem>.initial.md` exists; never place loose in `.agents/plans/`).
- **Epic phase:** `.agents/plans/<epic>/<01-phase-slug>.planning.md` using the exact numbered phase ID from `<epic>.master.md`.

Keep Markdown prose unwrapped (one line per paragraph). Never write secret values or sensitive data into `.agents/`. Omit empty sections. Frontmatter `todos` must map 1:1 to body work (including manifest updates to apply during implementation, never test-authoring todos). Do **not** add `## Acceptance criteria`, and never plan production hooks, API exports, indirection, or refactors solely for unit-test convenience or coverage.

```markdown
---
name: <short-plan-name>
overview: "<One or two sentences on what will be built and why.>"
todos:
  - id: <kebab-case-step>
    content: "<Imperative implementation step>"
    status: pending
isProject: false
---

# <Title> Plan

## Spec

Source of truth: [`<stem>.spec.md`](<stem>.spec.md)
_(When no `<stem>.spec.md` exists, replace the line above with concise plain-language intended behavior bullets and link `<stem>.initial.md` or `<epic>.master.md` if applicable.)_

## Goals

- Concrete goals the implementation must achieve.

## Approach

Short design narrative and key technical decisions left open by the spec. Add a compact Mermaid diagram only when structure or data flow needs it.

## File-level changes

### 1) [`path/to/file`](path/to/file) — change | NEW | delete

What changes, named types/functions/flags/contracts, and (in high-detail mode) signatures, anchors, and short sketches.

## Out of scope / what does not change

Explicit non-goals and nearby code/call sites left untouched.

## Potential manifest files to update

- `<path>` — short summary of what changes during implementation (refine any items from `<stem>.spec.md` and add affected or new `.agents/reference/*.ref.md`, `commands.ref.md`, `terms.rule.md`, `routing.rule.md`, affected `.agents/flows/`, or ADR candidates; put mechanics in `*.ref.md`, not ADRs; or `None.`).

## Risks / things to watch

Ordering constraints, compatibility traps, and known unit-test limitations (name the affected behavior, why unit proof is impractical without test-only production changes, a feasible alternative check, and residual risk for `sdd-criteria`).
```

## 5. Handoff and Guardrails

- **Standalone:** Report the plan path, open assumptions or spec issues (if any), and listed manifest updates. Suggest `sdd-criteria` next (or `sdd-implement` directly if skipping criteria); do not start coding unless asked.
- **Under `sdd-auto`:** Return the exact plan path and a compact summary (key design choices, assumptions, manifest updates, risks) without asking for document approval or permission to code; escalate unresolved behavior decisions to the main agent.
- **Strict boundary:** Edit nothing besides `<stem>.planning.md` — leave `<stem>.spec.md`, `<stem>.initial.md`, `<epic>.master.md`, `<stem>.criteria.md`, code, tests, flows, and manifest docs untouched.
