---
name: sdd-spec
description: "Interview the user to stress-test a task or epic phase, sharpen domain terms against repo rules and ADRs, and write a plain-language behavioral spec to .agents/plans/<stem>/<stem>.spec.md (or <epic>/<01-phase-slug>.spec.md). Use when turning a verbal prompt, <stem>.initial.md, or an epic phase into a spec, or when the user asks to grill a design or invokes /sdd-spec."
---

Adapted from [mattpocock/skills](https://github.com/mattpocock/skills) — see [`THIRD_PARTY_NOTICES.md`](../../../THIRD_PARTY_NOTICES.md).

# SDD Spec

Grill the user until shared understanding is reached, then write a plain-language behavioral spec (`<stem>.spec.md`). Owns `<stem>.spec.md` only — no code, tests, plans, criteria, or manifest edits. Coding work only; for repeatable operational procedures, offer `flow-write` instead.

## 1. Resolve Target Repo and Inputs

- **Target repo:** Single open repo → that repo. Two open folders (`manifest-integrated` + another repo) → the other repo. Ambiguous multi-root workspace → ask before writing. Never write another project's spec inside `manifest-integrated` or a hub/template repo.
- **Input:** A verbal prompt, an existing `.agents/plans/<stem>/<stem>.initial.md`, or one numbered phase from `.agents/plans/<epic>/<epic>.master.md` (if given a whole `<epic>.master.md`, ask the user to pick one phase first). If `<stem>.spec.md` already exists, read and update it.
- **Context:** Read target `AGENTS.md` and `.agents/rules/routing.rule.md`, then open relevant `.agents/adr/*.adr.md`, `.agents/rules/` (including `terms.rule.md`), and `.agents/reference/*.ref.md` docs before diving into code alone. Look up repo facts directly instead of asking the user.

## 2. Choose Grilling Depth

Ask the user to pick a depth before questioning (use `AskQuestion` when available; skip only if already stated or a ready spec was supplied):

- **`Deep`** — walk every branch of the design tree one question at a time; stress-test edge cases, failure/recovery, and terms against `terms.rule.md` and `adr/`.
- **`Standard` (recommended)** — ask one question at a time only for genuine trade-offs, unclear boundaries, and high-impact scenarios; infer straightforward details and list assumptions before writing.
- **`Light`** — ask only blocking essentials where guessing risks building the wrong thing (zero to a few questions); infer the rest and list assumptions before writing.

## 3. Grill and Reconcile

Ask **one question at a time** with a recommended answer, and wait for the reply.

- **Seed from prior context:** Reuse answers already settled in the chat or in `<stem>.initial.md` without re-asking. Respect items already ruled out in `<stem>.initial.md` unless new constraints invalidate the reason.
- **Re-engage repo constraints:** Unlike `sdd-explore`, enforce `.agents/adr/`, `.agents/rules/`, and existing boundaries. Explicitly surface and resolve any off-leash ideas from `<stem>.initial.md` that conflict with ADRs, references, or code.
- **Sharpen the domain model:** Call out terms that clash with `.agents/rules/terms.rule.md`, replace vague or overloaded words with canonical terms, probe boundaries with concrete edge-case scenarios, and flag contradictions with current code.
- **Track stale manifest candidates:** Do not edit manifest files now. Keep a running list of files affected by the session's choices for the bottom of the spec.

If the session ends before shared understanding is reached, write no spec and list the unresolved branches.

## 4. Write `<stem>.spec.md`

Under `Standard` or `Light`, list inferred assumptions concisely before writing. Once behavioral branches are resolved, write the spec directly without an extra confirmation gate:

- **Standalone task:** `.agents/plans/<task>/<task>.spec.md` (dash-case `<task>`; reuse `<stem>` and its folder if `<stem>.initial.md` exists; never place loose in `.agents/plans/`).
- **Epic phase:** `.agents/plans/<epic>/<01-phase-slug>.spec.md` using the exact numbered phase ID from `<epic>.master.md`.

Describe **observable behavior only** in plain language close to the user's words: normal use, alternatives, boundaries, errors, and recovery. Keep Markdown prose unwrapped (one line per paragraph). Do **not** include architecture, file edits, `Decisions`, `Acceptance criteria`, test cases, implementation steps, or unresolved behavioral open questions. Link to `<stem>.initial.md`, `<epic>.master.md`, and relevant ADRs/references/rules instead of copying them.

```markdown
# <Title> Spec

> Produced by `sdd-spec` on YYYY-MM-DD. Status: ready.

Sources: [<stem>.initial.md](<stem>.initial.md) (omit or replace with `<epic>.master.md` as applicable).

One or two plain sentences stating the intended outcome and who it is for.

## Intended behavior

- When <situation>, <observable outcome>.
- If <alternative or error>, <what happens instead>.
- While <boundary condition>, <invariant that holds>.

## Potential manifest files to update

- `<path>` — short summary of what would change (or `None.`).
```

Group bullets under short scenario subheadings only if a single list becomes hard to scan.

### Manifest Candidates to Check

List only files that actually need changes (left unedited until implementation or wrap-up):

- `.agents/rules/terms.rule.md` — terms coined or sharpened.
- `.agents/adr/` — only choices that are hard to reverse, non-obvious without context, and a real trade-off.
- `.agents/reference/*.ref.md` — existing refs contradicted or extended, or a new `<topic>.ref.md` if a lasting subsystem or command surface is introduced.
- `.agents/rules/` or `.agents/flows/` — other rules or flows whose interface or behavior would be affected.

## 5. Handoff and Guardrails

- **Standalone:** Report the written spec path and any listed manifest candidates. Suggest optional next steps (`sdd-plan`, `sdd-criteria`, `sdd-implement`, or `sdd-auto` in a fresh chat) without starting them.
- **Under `sdd-auto`:** Always run in the main agent, then hand off to `sdd-auto`'s optional-stage selection step.
- **Strict boundary:** Edit nothing besides `<stem>.spec.md` — leave `<stem>.initial.md`, `<epic>.master.md`, code, tests, flows, and manifest docs untouched.
