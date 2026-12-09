---
name: flow-write
description: "Create a new flow (*.flow.md) from a verbal description, or modify an existing flow from a prompt, following the flow template and manifest placement rules. Use when the user describes a repeatable procedure to write as a flow, invokes /flow-write, or names an existing flow and asks to update or change it."
---

# Flow Write

Write a new [`flow`](../../flows/README.md) (`*.flow.md`) from a verbal description, or change an existing flow from a prompt. Follow [`flow-lifecycle.ref.md`](../../reference/flow-lifecycle.ref.md) and [`flows/README.md`](../../flows/README.md).

**Personas:** Speak to the user as [`plain-speaker`](../../personas/plain-speaker.agent.md). Write and edit manifest files as [`manifester`](../../personas/manifester.agent.md).

> **Scope:** `flow-write` works from a verbal prompt. When capturing or updating a flow from steps executed in the current exploratory session or a `run` record, use [`flow-capture`](../flow-capture/SKILL.md) instead.

## Procedure

```text
Task progress:
- [ ] 1. Read narrow manifest context and choose Create vs Change mode
- [ ] 2. Check ADRs, references, and any raw library/ files
- [ ] 3. Ask short gap-filling questions (only if genuinely needed)
- [ ] 4. Write or update the flow (and any affected reference/ or routing entries)
- [ ] 5. Verify links, boundaries, and readability, then give a plain-English summary
```

### 1. Read Narrow Context and Choose the Mode

Read only what this task needs:

- Root [`AGENTS.md`](../../../AGENTS.md), [`routing.rule.md`](../../rules/routing.rule.md), [`flows/README.md`](../../flows/README.md) (canonical template and rules), [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md), [`plain-speaker.agent.md`](../../personas/plain-speaker.agent.md), and [`manifester.agent.md`](../../personas/manifester.agent.md).
- `authority.rule.md` and `data-handling.rule.md` under `.agents/rules/` when present, plus only the ADRs and references matching this domain.

Choose the mode from the user's prompt and `.agents/flows/*.flow.md`:

- **Create mode:** The user describes a repeatable procedure that has no flow yet. If an existing flow already overlaps, point it out plainly and ask (via `AskQuestion`) whether to change that flow or create a separate one.
- **Change mode:** The user names, `@`-mentions, or asks to modify an existing `<flow>.flow.md`. Read the target flow, its linked `reference/` and `adr/` docs, and any companion files in `.agents/flows/<flow>/`. If several flows match or the target is unclear, ask the user to pick one via `AskQuestion`.

### 2. Check ADRs, References, and `library/`

- **Respect ADRs and authority limits:** Check relevant `.agents/adr/*.adr.md` and `authority.rule.md`. If the requested flow or change conflicts with an accepted ADR, flag the mismatch plainly before writing and consult the user.
- **Prefer `.agents/` docs over raw `library/` files:** If the procedure relies on a raw SOP, manual, diagram, or spreadsheet in `library/` whose reusable facts are not yet in `.agents/reference/*.ref.md`, ask whether to extract those facts into an existing or new `*.ref.md` first (linking back to `library/`). Never edit `library/` originals.
- **Reuse and refresh references:** Read existing `.agents/reference/*.ref.md` files for every system touched, link to them instead of copying setup details into the flow, and proactively update any stale or missing system mechanics in those `*.ref.md` files alongside the flow change.

### 3. Fill Gaps Briefly Before Writing

State what you understood first so the user confirms rather than repeats themselves. Ask **one short batch of questions** (using `AskQuestion` for discrete choices, or 2–5 short questions in chat) **only** for details genuinely missing from the prompt and repo.

Do **not** ask about or invent details for sections this flow does not genuinely need (for example, do not force preconditions, carry-over state, extra gates, or `On failure` rules where `flow-run`'s built-in "stop and report" default already fits).

**In Create mode, check only missing essentials:**

1. **Inputs & Preconditions:** per-run parameters, files expected in `inputs/` (or `inputs/<flow>/`), outside systems read, and any flow-specific pre-flight checks.
2. **Gates & Non-default Failure Rules:** which outside or irreversible actions need a flow `gate` (`quick confirm` vs `stop and review`), and any batch or risky step that should **skip and log** (or handle errors differently) instead of stopping the run.
3. **Outputs & Checks:** where deliverables land (`outputs/` naming pattern and/or outside system) and what verifiable checks are genuinely needed.
4. **Trigger & State:** `trigger` only when the prompt implies `schedule` or `event` (plus the exact schedule or event — otherwise default to `on-demand` without asking), and carry-over state in `runs/<flow>/` only if the work spans runs. Do not ask for starting `status` — default to `draft` unless the user already stated another status.

**In Change mode, keep questions surgical:**

- Ask only about real ambiguities in the requested change. Changing what a flow does needs the user's agreement; if the prompt already specifies the exact change unambiguously, apply it directly.
- Preserve existing `status` and `trigger` unless the user asks to change them.

### 4. Write or Update the Flow

Follow the canonical template and rules in [`flows/README.md`](../../flows/README.md#template) and [`flows/README.md#rules`](../../flows/README.md#rules) (do not duplicate them here):

- **Easy for a human to read and review:** Write short, plain-English bullet points — no jargon, filler, or long sentences.
- **Unique to this flow only:** Include only the steps, inputs, gates, pitfalls, `Resume` notes, and non-default `On failure` rules specific to this flow. Never copy repo-wide rules (`authority.rule.md`, `data-handling.rule.md`, ADRs), `flow-run` runtime mechanics (status modes, saving intents, default "stop and report" on failure, not editing flows during a run), or system setup that lives in `reference/*.ref.md`.
- **Leave unused sections completely blank:** Keep all six `##` headings from the template and leave any section that is not genuinely required empty (nothing underneath). Omit optional sub-bullets (`Trigger detail`, `Parameters`, `Gate`, `Resume`, `On failure`, `Pitfall`) and frontmatter `state` when they do not apply.
- **Status and trigger:** Create mode defaults to `status: draft` and `trigger: on-demand` unless the user stated otherwise. Change mode preserves existing `status` and `trigger` unless asked.
- **Fresh-session test:** Keep each step brief yet concrete enough (exact tool or connector, filters, commands, `inputs/` paths, helper paths) that a lighter model in a new chat can run the flow via `flow-run` without guessing. Create `.agents/flows/<flow>/` only if helpers are genuinely needed.

**Apply by mode:**

- **Create:** Write `.agents/flows/<flow>.flow.md` (plus `.agents/flows/<flow>/` only if helpers are needed). Update `.agents/rules/routing.rule.md` **only** if a new `reference/*.ref.md` was created — never list individual flows in `routing.rule.md`.
- **Change:** Make the smallest surgical edit to `.agents/flows/<flow>.flow.md`, leaving unrelated steps, `status`, and `trigger` untouched. Update linked `reference/*.ref.md`, companion helpers in `.agents/flows/<flow>/`, or `routing.rule.md` (for reference docs only) if affected.

### 5. Verify and Hand Off

Verify before replying:

- Frontmatter `name` matches `<flow>` in `<flow>.flow.md`, and the file follows [`flows/README.md`](../../flows/README.md): short plain bullet points, flow-unique details only, all six `##` headings present with unused ones left completely blank, and no repeated repo or `flow-run` rules.
- Every relative link resolves cleanly, and no individual flow was added to `routing.rule.md`.
- No `library/`, `runs/`, `inputs/`, or `outputs/` files were edited, no secrets or live personal/financial data were written into `.agents/`, and no flow was placed in `.agents/skills/`.

Reply in [`plain-speaker`](../../personas/plain-speaker.agent.md) style:

- **Create:** state the new flow path, `status`, `trigger`, inputs, `gate` stops, checks, any new or updated `reference/` files, and any open assumptions.
- **Change:** summarise what changed in `<flow>.flow.md` (plus any `reference/` or helper updates) and confirm what stayed as written.
- **Clean-room check:** for a new flow, or for a change that touches steps, `gate` stops, or checks, recommend running the flow once via `/flow-run` in supervised mode inside a **fresh chat** to catch missing inputs or hidden assumptions.
