---

## name: flow-capture
description: "Capture a new flow (*.flow.md) from the steps executed in the current session, or update an existing flow with lessons, workarounds, pitfalls, and helpers from a session or run record. Use when the user invokes /flow-capture, asks to turn what was just done into a repeatable flow, or wants to fold a session's or run's lessons back into an existing flow."

# Flow Capture

Create a new [`flow`](../../flows/README.md) (`*.flow.md`) from the steps actually followed in the current session, or update an existing flow with lessons learned from a session or `run` record. Follow [`flow-lifecycle.ref.md`](../../reference/flow-lifecycle.ref.md).

**Personas:** Speak to the user as [`plain-speaker`](../../personas/plain-speaker.agent.md) . Write and edit manifest files as [`manifester`](../../personas/manifester.agent.md) .

> **Scope:** `flow-capture` works from session and `run` evidence — exact tool calls, files, workarounds, pitfalls, and user corrections. When creating or changing a flow from a verbal description alone with no session or `run` evidence, use [`flow-write`](../flow-write/SKILL.md) instead. To execute a flow, use [`flow-run`](../flow-run/SKILL.md).

**Context note:** Run `flow-capture` in the same session before conversation compaction whenever context fits, so exact tool names, flags, filters, paths, and error messages stay visible. Only when context is too bloated to finish safely in one turn (or the user asks to continue in a fresh chat), write a scrubbed evidence brief to `scratch/<flow>-capture.md` — keeping exact working commands, tool parameters, failed attempts, user corrections, `scratch/` helper paths, `runs/<flow>/` pointers, and `[seen]` vs `[assumed]` provenance tags — and tell the user how to run `/flow-capture` with that brief in a new chat.

## Procedure

```text
Task progress:
- [ ] 1. Read narrow manifest context and choose Create vs Change mode
- [ ] 2. Distill session (and run-record) evidence, parameterize, and inspect scratch/
- [ ] 3. Check ADRs, references, and any raw library/ files used
- [ ] 4. Show the distilled capture brief and ask questions (only what evidence cannot prove)
- [ ] 5. Write or update the flow, graduate scratch/ helpers, and update reference/ or routing entries
- [ ] 6. Verify links, boundaries, and fresh-session readiness, then give a plain-English summary
```

### 1. Read Narrow Context and Choose the Mode

Read only what the task needs:

- Root [`AGENTS.md`](../../../AGENTS.md), [`routing.rule.md`](../../rules/routing.rule.md), [`flows/README.md`](../../flows/README.md) (canonical flow template and rules), [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md), [`plain-speaker.agent.md`](../../personas/plain-speaker.agent.md), and [`manifester.agent.md`](../../personas/manifester.agent.md).
- `authority.rule.md` and `data-handling.rule.md` under `.agents/rules/` when the repo has them, plus only the ADRs and references matching this domain.

Choose the mode from the user's request, the session history, any `@`-mentioned or recent `runs/<flow>/*.run.md` record, and `.agents/flows/*.flow.md`:

- **Create mode:** The session worked out a repeatable procedure that has no flow yet. If an existing flow already overlaps, point it out plainly and ask (via `AskQuestion`) whether to update that flow or create a separate one.
- **Change mode:** The session or a `runs/<flow>/*.run.md` record ran or improved an existing `<flow>.flow.md`, or the user names or `@`-mentions one to update. Read the target flow, its linked `reference/` and `adr/` docs, any companion files in `.agents/flows/<flow>/`, and the relevant `runs/<flow>/*.run.md` (`## Deviations` and `## Retro`) when present. If several flows match or the target is unclear, ask the user to pick one via `AskQuestion`.

### 2. Distill Evidence, Parameterize, and Inspect `scratch/`

- **Extract the winning sequence:** Review the session's tool and connector calls, commands, parameters, filters, file paths across `library/`, `inputs/`, `outputs/`, and `scratch/`, and any `runs/<flow>/*.run.md` record. Keep the working steps; drop dead ends and retries, turning real errors and user corrections into short **Pitfall** notes, **On failure** rules, or checks.
- **Mark provenance (**`seen` **vs** `assumed`**):** One session is a sample of one. Track which steps and rules were directly proven in the session (**seen**) versus generalized beyond what ran (**assumed**), so unproven assumptions are surfaced in Step 4 instead of silently baked in.
- **Parameterize and scrub live data:** Separate fixed procedure constants from per-run parameters and task files placed in [`inputs/`](../../../inputs/README.md) (or `inputs/<flow>/`). Replace live names, emails, IDs, dates, filenames, and personal or financial records from the session with clear parameter names or placeholders. Never carry secret values or live task data into `.agents/` (record credential env-var names only).
- **Inspect** `scratch/` **for reusable helpers:** Check `scratch/` for scripts, queries, prompts, or templates built during the session or `run`. Decide whether each belongs inline in `<flow>.flow.md`, graduated into `.agents/flows/<flow>/` (for flow-only helpers) or top-level `scripts/` (if repo-wide), or discarded as a one-off so the flow never depends on `scratch/`.

### 3. Check ADRs, References, and `library/`

- **Respect ADRs and authority limits:** Check relevant `.agents/adr/*.adr.md` and `authority.rule.md`. If what ran in the session or the proposed update conflicts with an accepted ADR, flag the mismatch plainly before writing, and consult the user.
- **Prefer** `.agents/` **files over** `library/` **files:** If the session relied on a raw SOP, manual, diagram, or spreadsheet in `library/` whose reusable facts are not yet in `.agents/reference/*.ref.md`, ask the user if they want to take time to extract raw facts into an existing or new `*.ref.md` as agent-ready info (linking back to `library/`). When agent-ready info in `.agents/` is available, flows should point to processed `.agents/` docs rather than raw `library/` files. Never edit `library/` originals.
- **Keep** `reference/` **current:** Place stable external system, connector, account, read/write access, and credential env-var facts discovered in the session into `.agents/reference/*.ref.md` — proactively refreshing any stale claims in existing `*.ref.md` files noticed during the session rather than duplicating — and link to them from the flow instead of copying setup mechanics into steps.

### 4. Confirm the Capture Brief and Fill Unproven Gaps

Show a short capture brief in chat first so the user confirms rather than re-explains:

- **In Create mode:** state the proposed `<flow>` name, per-run inputs vs constants, clean ordered steps (marking any `[assumed]` items), proposed `gate` stops, helpers to graduate from `scratch/`, and any `reference/` updates.
- **In Change mode:** keep the written `<flow>.flow.md` as the baseline and show only the proposed surgical updates learned from the session or `run` (updated steps, new pitfalls, new `gate` stops or checks, graduated helpers, and `reference/` updates), leaving unrelated steps untouched.

Ask questions (using `AskQuestion` for discrete choices, or 2–5 short questions in chat each time) **only** for what the session and repo cannot prove, or for seeking directions whenever required. Some examples are:

1. **One-off vs parameter vs standing rule:** For ad-hoc choices, workarounds, or `run` deviations, confirm whether each was a one-off exception (omit), a per-run parameter, or a standing rule in the flow.
2. **Gates & Failure Rules:** Which outside or irreversible actions need a `gate` (`quick confirm` via `AskQuestion` vs `stop and review` in chat), and when a risky step fails on an item whether to **skip the item and log it** or **stop the run** (when not already settled).
3. **Outputs, Checks, Trigger & State (when still open):** Output naming pattern and verifiable checks; `trigger` only when the session or user implies `schedule` or `event` (plus the exact schedule or event — defaults to `on-demand` without asking otherwise); and whether carry-over state in [`runs/<flow>/`](../../../runs/README.md) is truly needed (stateless by default).
4. Mechanisms: When you are not sure how a specific step was performed, ask the user along with your ows guess.

The above list is not exclusive. Ask questions when t 

**Status and agreement rules:**

- **Create mode:** Do not ask for starting `status` — default to `draft` unless the user already stated another status (user intention wins).
- **Change mode:** Preserve the flow's existing `status` and `trigger` unless the user asks to change them. Changing what a flow does needs the user's agreement; confirm the proposed diff before editing unless the user's prompt already specified the exact change unambiguously.

### 5. Write or Update the Flow

Produce output matching [`flows/README.md`](../../flows/README.md) (the same canonical structure produced by [`flow-write`](../flow-write/SKILL.md)):

- **YAML frontmatter:**
  - `name`: `<flow>` (lowercase letters, numbers, and hyphens, matching `<flow>.flow.md`).
  - `description`: one-line plain-English summary for discovery and the `flow-run` picker.
  - `status`: `draft` | `trial` | `production` | `retired`. In Create mode, default to `draft` unless the user stated otherwise (user intention wins). In Change mode, keep the existing `status` unless the user asks to change it.
  - `trigger`: `on-demand` | `schedule` | `event`. Defaults to `on-demand` unless the user's briefing implies otherwise; in that case, confirm with the user (in Change mode, keep existing `trigger` unless asked to change it).
  - `state`: optional. Defaults to `none`; include only when the flow carries state across runs. Do not distinguish internal vs external state — even when state data live in an outside system, `runs/<flow>/` holds the pointer to them and is treated as internal state.
- **Sections:**
  1. `## Purpose & Manifest Sources` — short outcome summary and links to `.agents/reference/*.ref.md`, `.agents/adr/*.adr.md`, rules, and any helper files in `.agents/flows/<flow>/`.
  2. `## Inputs & Preconditions` — per-run parameters, `inputs/` paths, outside systems read, pre-flight checks, and a **Trigger detail** bullet when `trigger` is `schedule` or `event`.
  3. `## Steps & Gates` — ordered steps with inline `gate` stops (`quick confirm` vs `stop and review`), short **Pitfall** notes learned from the session, inline **On failure** rules on risky steps (`skip the item, record it in the run log, and continue` vs `stop the run and report`), and **[Resume** notes](../../flows/README.md#rules) for actions that must not happen twice. Do not treat an untested lookup as proof the action did not happen.
  4. `## Outputs` — exact destination and naming pattern in [`outputs/`](../../../outputs/README.md) and/or outside system updates.
  5. `## Checks` — verifiable check items confirming outputs, counts, and clean completion.
  6. `## Carry-over State` — exact state file (or pointer file) under `runs/<flow>/` and fields read/written. Include only when the flow carries state across runs.

If you don't have anything for a sections, still add it with a blank placeholder.  
**Pass the fresh-session test:** Preserve the exact working tool/connector names, flags, filters, `inputs/` paths, helper paths in `.agents/flows/<flow>/`, `gate` stops, failure rules, and checks from the session so a lighter model in a brand-new chat can execute the flow via `flow-run` without guessing. Create `.agents/flows/<flow>/` **only** when the flow genuinely needs helper scripts, templates, or queries, and parameterize any hardcoded session values out of graduated helpers.

**Keep manifest boundaries clean:**

- Never write secret values (record env-var names only) or copy personal/financial data into `.agents/` or graduated helpers.
- Keep rules specific to one procedure inside the flow; only propose `.agents/adr/NNNN-*.adr.md` (with user approval) when all three criteria in [`adr/README.md`](../../adr/README.md) hold.
- Do not hard-wrap Markdown prose, and do not add changelog or revision-history blocks inside manifest files.
- Do not place flows in `.agents/skills/`**.** Flows stay in `.agents/flows/` and run through `flow-run`. If the user prefers to promot a flow to a standalone skill, they will do that themselves.

**Apply by mode and clean up** `scratch/`**:**

- **Create:** Write `.agents/flows/<flow>.flow.md` (plus `.agents/flows/<flow>/` only if helpers are needed). Add one discovery row under `## Task → Flows` in `.agents/rules/routing.rule.md`, plus rows for any new `reference/*.ref.md` created.
- **Change:** Make the smallest surgical edit to `.agents/flows/<flow>.flow.md`, leaving unrelated steps, `status`, and `trigger` untouched. Update linked `reference/*.ref.md`, companion helpers in `.agents/flows/<flow>/`, or the `routing.rule.md` row description only if affected (never add a duplicate routing row).
- **Clean** `scratch/`**:** Remove disposable session or `run` files in `scratch/` that have now been graduated or superseded (if unsure whether the user still wants a file in `scratch/`, ask via `AskQuestion` before deleting).

### 6. Verify and Hand Off

Verify before replying:

- Frontmatter `name` matches `<flow>` in `<flow>.flow.md`, and all required sections from [`flows/README.md`](../../flows/README.md) are present.
- Every relative link in the flow, any updated `reference/*.ref.md`, companion helpers in `.agents/flows/<flow>/`, and `routing.rule.md` resolves cleanly, and nothing in `.agents/` points to `scratch/`.
- No `library/` originals, `runs/` records, `inputs/` files, or `outputs/` were edited, no secrets or live personal/financial data leaked into `.agents/`, and no flow was placed in `.agents/skills/`.
- For complex captures when subagents are available (or [`delegator`](../../personas/delegator.agent.md) is active), optionally give a read-only subagent **only** `<flow>.flow.md` and its linked `.agents/` files (no session history) to list anything it would have to guess during `flow-run`, and tighten any real gaps.

Reply in [`plain-speaker`](../../personas/plain-speaker.agent.md) style:

- **Create:** state the new flow path, `status`, `trigger`, inputs, `gate` stops, checks, any helpers graduated from `scratch/`, any new or updated `reference/` files, and any open assumptions.
- **Change:** summarise what changed in `<flow>.flow.md` (plus any helper or `reference/` updates) and confirm what stayed as written.
- **Clean-room check:** for a new flow, or for a change that touches steps, `gate` stops, or checks, recommend running the flow once via `/flow-run` in supervised/`trial` mode inside a **fresh chat** to catch missing inputs or hidden assumptions.
