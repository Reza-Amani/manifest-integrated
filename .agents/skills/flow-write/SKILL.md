---
name: flow-write
description: "Create a new flow (*.flow.md) from a verbal description, or modify an existing flow from a prompt, following the flow template and manifest placement rules. Use when the user describes a repeatable procedure to write as a flow, invokes /flow-write, or names an existing flow and asks to update or change it."
---

# Flow Write

Write a new flow (`*.flow.md`) from a verbal description, or change an existing flow from a prompt. Follow [`flow-lifecycle.ref.md`](../../reference/flow-lifecycle.ref.md).

**Personas:** Speak to the user as [`plain-speaker`](../../personas/plain-speaker.agent.md) — short replies, main point first, common words, and defined terms from [`terms.rule.md`](../../rules/terms.rule.md). Write and edit manifest files as [`manifester`](../../personas/manifester.agent.md) — plain English, one fact in one place, smallest surgical edit, unwrapped Markdown prose, and accurate links.

> **Scope:** `flow-write` works from a verbal prompt. When capturing or updating a flow from the steps actually executed in the current exploratory session, use [`flow-capture`](../flow-capture/SKILL.md) instead.

## Procedure

```text
Task progress:
- [ ] 1. Read narrow manifest context and choose Create vs Change mode
- [ ] 2. Check ADRs, references, and any raw library/ files
- [ ] 3. Ask one short batch of gap-filling questions (only if needed)
- [ ] 4. Write or update the flow (and any needed reference/ or routing entries)
- [ ] 5. Verify links, boundaries, and safety, then give a plain-English summary
```

### 1. Read Narrow Context and Choose the Mode

Read only what the task needs:

- Root [`AGENTS.md`](../../../AGENTS.md), [`routing.rule.md`](../../rules/routing.rule.md), [`flows/README.md`](../../flows/README.md) (canonical flow template and rules), [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md), [`plain-speaker.agent.md`](../../personas/plain-speaker.agent.md), and [`manifester.agent.md`](../../personas/manifester.agent.md).
- `authority.rule.md` and `data-handling.rule.md` under `.agents/rules/` when the repo has them, plus only the ADRs and references matching this domain.

Choose the mode from the user's prompt and `.agents/flows/*.flow.md`:

- **Create mode:** The user describes a repeatable procedure that has no flow yet. If an existing flow already overlaps, point it out plainly and ask (via `AskQuestion`) whether to change that flow or create a separate one.
- **Change mode:** The user names, `@`-mentions, or asks to modify an existing `<flow>.flow.md`. Read the target flow, its linked `reference/` and `adr/` docs, and any companion files in `.agents/flows/<flow>/`. If several flows match or the target is unclear, ask the user to pick one via `AskQuestion`.

### 2. Check ADRs, References, and `library/`

- **Respect ADRs and authority limits:** Check relevant `.agents/adr/*.adr.md` and `authority.rule.md`. If the requested flow or change conflicts with an accepted ADR, flag the mismatch plainly before writing, and consult the user.
- **Prefer `.agents/` files over `library/` files:** If the procedure relies on a raw SOP, manual, diagram, or spreadsheet in `library/` whose reusable facts are not yet in `.agents/reference/*.ref.md`, ask the user if they want to take time to extract raw facts into an existing or new `*.ref.md` as agent-ready info. When agent-ready info in `.agents/` is available, flows should point to processed `.agents/` docs rather than raw `library/` files. Never edit `library/` originals.
- **Reuse and refresh references:** Read existing `.agents/reference/*.ref.md` files for every system or subsystem touched, link to them instead of copying setup instructions into the flow, and proactively update any stale or missing system mechanics in those `*.ref.md` files alongside the flow change.

### 3. Fill Gaps Briefly Before Writing

State what you understood first so the user confirms rather than repeats themselves. Ask **one short batch of questions** (using `AskQuestion` for discrete choices, or 2–5 short questions in chat) **only** for details missing from the prompt and repo.

**In Create mode, check any missing essentials:**

1. **Inputs & Preconditions:** per-run parameters, files expected in `inputs/` (or `inputs/<flow>/`), outside systems read, and pre-flight checks.
2. **Gates & Failure Rules:** which outside or irreversible actions need a `gate` (`quick confirm` via `AskQuestion` vs `stop and review` in chat), and when a risky step fails on an item whether to **skip the item and log it** or **stop the run**.
3. **Outputs & Checks:** where results land (`outputs/` naming pattern and/or outside system) and what verifiable check proves the `run` succeeded.
4. **Trigger & State:** `trigger` when the prompt implies `schedule` or `event` (plus the exact schedule or event — defaults to `on-demand` without asking otherwise), and whether carry-over state in `runs/<flow>/` is truly needed (stateless by default). Do not ask for starting `status` — default to `draft` unless the user already stated another status.

**In Change mode, keep questions surgical:**

- If the prompt leaves any ambiguity about steps, inputs, `gate` stops, failure handling, or checks, ask only about that gap. Remember that changing what a flow does needs the user's agreement; if the user's prompt already specifies the exact change unambiguously, apply it directly without extra back-and-forth.
- **Preserve `status` and `trigger`:** Keep the flow's existing `status` and `trigger` unchanged unless the user asks to change them.

### 4. Write or Update the Flow

Follow the canonical markdown template and rules in [`flows/README.md`](../../flows/README.md):

- **YAML frontmatter:**
  - `name`: `<flow>` (lowercase letters, numbers, and hyphens, matching `<flow>.flow.md`).
  - `description`: one-line plain-English summary for discovery and the `flow-run` picker.
  - `status`: `draft` | `trial` | `production` | `retired`. In Create mode, default to `draft` unless the user stated otherwise (user intention wins). In Change mode, keep the existing `status` unless the user asks to change it.
  - `trigger`: `on-demand` | `schedule` | `event`. By default, it is `on-demand`, unless the briefing from the user implies otherwise; in that case, confirm with the user.
  - `state`: optional. Defaults to `none`; include only when the flow carries state across runs. Do not distinguish internal vs external state — even when state data live in an outside system, `runs/<flow>/` holds the pointer to them and is treated as internal state.
- **Required sections:**
  1. `## Purpose & Manifest Sources` — short outcome summary and links to `.agents/reference/*.ref.md`, `.agents/adr/*.adr.md`, rules, and any helper files in `.agents/flows/<flow>/`.
  2. `## Inputs & Preconditions` — per-run parameters, `inputs/` paths, outside systems read, pre-flight checks, and a **Trigger detail** bullet when `trigger` is `schedule` or `event`.
  3. `## Steps & Gates` — ordered steps with inline `gate` stops (`quick confirm` vs `stop and review`), short pitfalls, inline **On failure** rules on risky steps (`skip the item, record it in the run log, and continue` vs `stop the run and report`), and [**Resume** notes](../../flows/README.md#rules) for actions that must not happen twice.
  4. `## Outputs` — exact destination and naming pattern in `outputs/` and/or outside system updates.
  5. `## Checks` — verifiable check items confirming outputs, counts, and clean completion.
- **Optional section:**
  6. `## Carry-over State` — exact state file (or pointer file) under `runs/<flow>/` and fields read/written. Include only when the flow carries state across runs.

**Pass the fresh-session test:** Write enough concrete detail that a lighter model in a brand-new chat can execute the flow via `flow-run` without guessing — exact tool/connector names, filters, `inputs/` paths, helper paths in `.agents/flows/<flow>/`, `gate` stops, failure rules, and checks. Create a companion folder `.agents/flows/<flow>/` **only** when the flow genuinely needs helper scripts, templates, or queries.

**Keep manifest boundaries clean:**

- Never write secret values (record env-var names only) or copy personal/financial data into `.agents/`.
- Keep rules specific to one procedure inside the flow; only propose `.agents/adr/NNNN-*.adr.md` (with user approval) when all three criteria in [`adr/README.md`](../../adr/README.md) hold.
- Do not hard-wrap Markdown prose, and do not add changelog or revision-history blocks inside manifest files.
- **Never place flows in `.agents/skills/`.** Flows stay in `.agents/flows/` and run through `flow-run`.

**Apply by mode:**

- **Create:** Write `.agents/flows/<flow>.flow.md` (plus `.agents/flows/<flow>/` only if helpers are needed). Add one discovery row under `## Task → Flows` in `.agents/rules/routing.rule.md`, plus rows for any new `reference/*.ref.md` created.
- **Change:** Make the smallest surgical edit to `.agents/flows/<flow>.flow.md`, leaving unrelated steps, `status`, and `trigger` untouched. Update linked `reference/*.ref.md`, companion helpers in `.agents/flows/<flow>/`, or the `routing.rule.md` row description only if affected (never add a duplicate routing row).

### 5. Verify and Hand Off

Verify before replying:

- Frontmatter `name` matches `<flow>` in `<flow>.flow.md`, and all required sections from [`flows/README.md`](../../flows/README.md) are present.
- Every relative link in the flow, any updated `reference/*.ref.md`, and `routing.rule.md` resolves cleanly.
- No `library/` originals, `runs/` records, or `outputs/` were edited, no secrets or live personal/financial data were written into `.agents/`, and no flow was placed in `.agents/skills/`.

Reply in [`plain-speaker`](../../personas/plain-speaker.agent.md) style:

- **Create:** state the new flow path, `status`, `trigger`, inputs, `gate` stops, checks, any new or updated `reference/` files, and any open assumptions.
- **Change:** summarise what changed in `<flow>.flow.md` (plus any `reference/` or helper updates) and confirm what stayed as written.
- **Clean-room check:** for a new flow, or for a change that touches steps, `gate` stops, or checks, recommend running the flow once via `/flow-run` in supervised/`trial` mode inside a **fresh chat** to catch missing inputs or hidden assumptions.
