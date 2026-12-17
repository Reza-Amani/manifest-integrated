---
name: flow-capture
description: "Capture a new flow (*.flow.md) from the steps executed in the current session, or refine an existing flow after a run — reviewing pitfalls, mistakes, misunderstandings, user corrections, smoothness improvements, and helpers with the user before updating the flow. Use when the user invokes /flow-capture, asks to turn what was just done into a repeatable flow, or wants to learn from a run or session to make future runs smoother."
---

# Flow Capture

Create a new [`flow`](../../flows/README.md) (`*.flow.md`) from the steps actually followed in the current session, or update an existing flow with lessons learned from a session or `run` record. Follow [`flow-lifecycle.ref.md`](../../reference/flow-lifecycle.ref.md) and [`flows/README.md`](../../flows/README.md).

**Personas:** Speak to the user as [`plain-speaker`](../../personas/plain-speaker.agent.md). Write and edit manifest files as [`manifester`](../../personas/manifester.agent.md).

> **Scope:** `flow-capture` works from session and `run` evidence — tool calls, files, mistakes and retries, misunderstandings, pitfalls, user corrections, and smoothness discoveries. When creating or changing a flow from a verbal description alone with no session or `run` evidence, use [`flow-write`](../flow-write/SKILL.md). For a read-only audit of a written flow, use [`flow-review`](../flow-review/SKILL.md). To execute a flow, use [`flow-run`](../flow-run/SKILL.md).

**Context note:** Run `flow-capture` in the same session before conversation compaction whenever context fits, so exact tool names, flags, filters, paths, and error messages stay visible. Only when context is too bloated to finish safely in one turn (or the user asks to continue in a fresh chat), write a scrubbed evidence brief to `scratch/<flow>-capture.md` — keeping exact working commands, tool parameters, failed attempts, user corrections, `scratch/` helper paths, `runs/<flow>/` pointers, and `[seen]` vs `[assumed]` provenance tags — and tell the user how to run `/flow-capture` with that brief in a new chat.

## Procedure

```text
Task progress:
- [ ] 1. Read narrow manifest context and choose Create vs Change mode
- [ ] 2. Distill session (and run-record) evidence, parameterize, and inspect scratch/
- [ ] 3. Check ADRs, references, and any raw library/ files used
- [ ] 4. Present the capture brief or post-run feedback for user review, approval, and gap-filling
- [ ] 5. Write or update the flow, graduate scratch/ helpers, and update affected reference/ or routing entries
- [ ] 6. Verify links, boundaries, readability, and fresh-session readiness, then give a plain-English summary
```

### 1. Read Narrow Context and Choose the Mode

Read only what this task needs:

- Root [`AGENTS.md`](../../../AGENTS.md), [`routing.rule.md`](../../rules/routing.rule.md), [`flows/README.md`](../../flows/README.md) (canonical template and rules), [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md), [`plain-speaker.agent.md`](../../personas/plain-speaker.agent.md), and [`manifester.agent.md`](../../personas/manifester.agent.md).
- `authority.rule.md` and `data-handling.rule.md` under `.agents/rules/` when present, plus only the ADRs and references matching this domain.

Choose the mode from the user's request, the session history, any `@`-mentioned or recent `runs/<flow>/*.run.md` record, and `.agents/flows/*.flow.md`:

- **Create mode:** The session worked out a repeatable procedure that has no flow yet. If an existing flow already overlaps, point it out plainly and ask (via `AskQuestion`) whether to update that flow or create a separate one.
- **Change mode (post-run learning and refinement):** An existing `<flow>.flow.md` was just run or worked on in this session, a `runs/<flow>/*.run.md` record is referenced, or the user names or `@`-mentions an existing flow to improve. Read the target flow, its linked `reference/` and `adr/` docs, any companion files in `.agents/flows/<flow>/`, and the relevant `runs/<flow>/*.run.md` record (`## Steps`, `## Deviations`, `## Checks`, and `## Retro`) when present. If several flows match or the target is unclear, ask the user to pick one via `AskQuestion`. If `runs/<flow>/` has an `in-progress` or `paused` run, warn the user and confirm before editing `<flow>.flow.md`.

### 2. Distill Evidence, Parameterize, and Inspect `scratch/`

- **In Create mode (extract the winning sequence):** Review the session's conversation, tool and connector calls, commands, parameters, filters, and file paths across `library/`, `inputs/`, `outputs/`, and `scratch/`. Keep the working steps; drop dead ends and retries, turning real errors and user corrections into clear step wording, short **Pitfall** notes, non-default **On failure** rules, or checks.
- **In Change mode (learn from the run):** Compare `<flow>.flow.md` (and its helpers and linked `reference/*.ref.md`) against both the chat conversation and the `runs/<flow>/*.run.md` record to spot what would make future runs smoother:
  - **Misunderstandings and unclear wording:** Steps, inputs, preconditions, or gates that were misread, ambiguous, or needed user clarification or correction during the run. Prefer clarifying the flow's wording in place over piling on extra notes.
  - **Mistakes, retries, and pitfalls:** Commands, filters, parameters, paths, or ordering that failed at first and were fixed by trial-and-error or user help. Turn the working fix into updated step wording, a short **Pitfall** bullet, a missing **Precondition** or **Check**, or a non-default **On failure** / **Resume** note.
  - **Smoothness discoveries:** Shortcuts, exact flags or queries, better step order, or reusable helpers discovered during the run — even when nothing broke — that reduce friction or guesswork next time.
  - **Clean-run check:** If the run went smoothly and uncovered no meaningful fixes or improvements, say so plainly and stop instead of adding filler edits.
- **Mark provenance (`seen` vs `assumed`):** One session is a sample of one. Track which steps and rules were directly proven in the session (`seen`) versus generalized beyond what ran (`assumed`), so unproven assumptions are surfaced in Step 4 instead of silently baked in.
- **Parameterize and scrub live data:** Separate fixed procedure constants from per-run parameters and task files in [`inputs/`](../../../inputs/README.md) (or `inputs/<flow>/`). Replace live names, emails, IDs, dates, filenames, and personal or financial records from the session with clear parameter names or placeholders. Never carry secret values or live task data into `.agents/` (record credential env-var names only).
- **Inspect `scratch/` for reusable helpers:** Check `scratch/` for scripts, queries, prompts, or templates built during the session or `run`. Decide whether each belongs inline in `<flow>.flow.md`, graduated into `.agents/flows/<flow>/` (for flow-only helpers) or top-level `scripts/` (if repo-wide), or discarded as a one-off so the flow never depends on `scratch/`.

### 3. Check ADRs, References, and `library/`

- **Respect ADRs and authority limits:** Check relevant `.agents/adr/*.adr.md` and `authority.rule.md`. If what ran in the session or the proposed update conflicts with an accepted ADR, flag the mismatch plainly before writing and consult the user.
- **Prefer `.agents/` docs over raw `library/` files:** If the session relied on a raw SOP, manual, diagram, or spreadsheet in `library/` whose reusable facts are not yet in `.agents/reference/*.ref.md`, ask whether to extract those facts into an existing or new `*.ref.md` first (linking back to `library/`). Never edit `library/` originals.
- **Keep `reference/` current:** Place stable external system, connector, account, read/write access, and credential env-var facts discovered in the session into `.agents/reference/*.ref.md` — proactively refreshing stale claims noticed during the session — and link to them from the flow instead of copying setup mechanics into steps.

### 4. Review Proposed Updates and Fill Unproven Gaps

Present what you distilled in chat first so the user can approve, correct, or drop items before you write:

- **In Create mode:** state the proposed `<flow>` name, per-run inputs vs constants, clean ordered steps (marking any `[assumed]` items), proposed `gate` stops, helpers to graduate from `scratch/`, and any `reference/` updates.
- **In Change mode:** keep the written `<flow>.flow.md` as the baseline and present a concise numbered list of lessons from the session or `run`. For each item, state **what happened** (the misunderstanding, mistake/retry, pitfall, user correction, or smoothness discovery) and the **proposed change** to `<flow>.flow.md` wording, companion helpers, or `reference/*.ref.md` (marking any `[assumed]` generalization), leaving unrelated parts untouched.

Ask questions (using `AskQuestion` for discrete choices, or 2–5 short questions in chat each time) **only** for what the session and repo cannot prove, or when seeking direction. Examples:

1. **One-off vs parameter vs standing rule:** For ad-hoc choices, workarounds, or `run` deviations, confirm whether each was a one-off exception (omit), a per-run parameter, or a standing rule in the flow.
2. **Corrected or doubtful assumptions:** If an earlier assumption during the session was corrected later, or a workaround still seems doubtful, briefly flag it and ask for the user's final judgment.
3. **Gates & Non-default Failure Rules:** Which outside or irreversible actions need a flow `gate` (`quick confirm` vs `stop and review`), and any batch or risky step that should **skip and log** (or handle errors differently) instead of stopping the run.
4. **Outputs, Checks, Trigger & State (only when still open):** Output naming pattern and genuinely needed verifiable checks; `trigger` only when the session or user implies `schedule` or `event` (plus the exact schedule or event — otherwise default to `on-demand`); and carry-over state in [`runs/<flow>/`](../../../runs/README.md) only if the work spans runs.
5. **Mechanisms:** When you are not sure how a specific step was performed, ask the user along with your own guess.

This list is not exhaustive — ask whenever anything is unclear, but do not ask about or force-fill sections this flow does not genuinely need.

**Status and agreement rules:**

- **Create mode:** Do not ask for starting `status` — default to `draft` unless the user already stated another status (user intention wins).
- **Change mode:** Preserve the flow's existing `status` and `trigger` unless the user asks to change them. Unless the user's prompt already specified the exact edit unambiguously, **stop and wait** for the user to approve, adjust, or skip the proposed items before editing `<flow>.flow.md`.

### 5. Write or Update the Flow

Follow the canonical template and rules in [`flows/README.md`](../../flows/README.md#template) and [`flows/README.md#rules`](../../flows/README.md#rules) (do not duplicate them here):

- **Easy for a human to read and review:** Write short, plain-English bullet points — no jargon, filler, or long sentences.
- **Unique to this flow only:** Keep only the proven steps, inputs, gates, pitfalls, `Resume` notes, and non-default `On failure` rules specific to this flow. Never copy repo-wide rules (`authority.rule.md`, `data-handling.rule.md`, ADRs), `flow-run` runtime mechanics (status modes, saving intents, default "stop and report" on failure, not editing flows during a run), or system setup that belongs in `reference/*.ref.md`.
- **Leave unused sections completely blank:** Keep all six `##` headings from the template and leave any section that is not genuinely required empty (nothing underneath). Omit optional sub-bullets (`Trigger detail`, `Parameters`, `Gate`, `Resume`, `On failure`, `Pitfall`) and frontmatter `state` when they do not apply.
- **Status and trigger:** Create mode defaults to `status: draft` and `trigger: on-demand` unless the user stated otherwise. Change mode preserves existing `status` and `trigger` unless asked.
- **Fresh-session test & proven evidence:** Preserve the exact working tool/connector names, flags, filters, `inputs/` paths, and helper paths from the session so a lighter model in a new chat can run the flow via `flow-run` without guessing. Create `.agents/flows/<flow>/` only when helpers are genuinely needed, and parameterize hardcoded session values out of graduated helpers. Do not treat an untested lookup in a `Resume` note as proof an action did not happen.
- **Keep flows out of `.agents/skills/`:** Flows stay in `.agents/flows/` and run through `flow-run`. If the user prefers to promote a flow to a standalone skill, they will do that themselves.

**Apply by mode and clean up `scratch/`:**

- **Create:** Write `.agents/flows/<flow>.flow.md` (plus `.agents/flows/<flow>/` only if helpers are needed). Update `.agents/rules/routing.rule.md` **only** if a new `reference/*.ref.md` was created — never list individual flows in `routing.rule.md`.
- **Change:** Apply only the user-approved (and user-corrected) updates as the smallest surgical edit to `.agents/flows/<flow>.flow.md` — tightening unclear wording in place where possible and leaving unrelated steps, `status`, and `trigger` untouched. Update linked `reference/*.ref.md`, companion helpers in `.agents/flows/<flow>/`, or `routing.rule.md` (for reference docs only) if affected.
- **Clean `scratch/`:** Remove disposable session or `run` files in `scratch/` that have now been graduated or superseded (if unsure whether the user still wants a file in `scratch/`, ask via `AskQuestion` before deleting).

### 6. Verify and Hand Off

Verify before replying:

- Frontmatter `name` matches `<flow>` in `<flow>.flow.md`, and the file follows [`flows/README.md`](../../flows/README.md): short plain bullet points, flow-unique details only, all six `##` headings present with unused ones left completely blank, and no repeated repo or `flow-run` rules.
- Every relative link resolves cleanly, no individual flow was added to `routing.rule.md`, and nothing in `.agents/` points to `scratch/`.
- No `library/` originals, `runs/` records, `inputs/` files, or `outputs/` were edited, no secrets or live personal/financial data leaked into `.agents/`, and no flow was placed in `.agents/skills/`.
- For complex captures when subagents are available (or [`delegator`](../../personas/delegator.agent.md) is active), optionally give a read-only subagent **only** `<flow>.flow.md` and its linked `.agents/` files (no session history) to list anything it would have to guess during `flow-run`, and tighten any real gaps.

Reply in [`plain-speaker`](../../personas/plain-speaker.agent.md) style:

- **Create:** state the new flow path, `status`, `trigger`, inputs, `gate` stops, checks, any helpers graduated from `scratch/`, any new or updated `reference/` files, and any open assumptions.
- **Change:** summarise what changed in `<flow>.flow.md` (plus any helper or `reference/` updates) and confirm what stayed as written.
- **Clean-room check:** for a new flow, or for a change that touches steps, `gate` stops, or checks, recommend running the flow once via `/flow-run` in supervised mode inside a **fresh chat** to catch missing inputs or hidden assumptions.
