---
name: flow-run
description: "Execute a flow (*.flow.md) safely with status and mode checks, in-chat gate confirmations, live resumable run records in runs/<flow>/, verification checks, and optional carry-over state. Use when the user invokes /flow-run, @-mentions a *.flow.md file to run, or asks to run, resume, or test a repeatable procedure or flow."
---

# Flow Run

Execute an existing [`flow`](../../flows/README.md) (`*.flow.md`) safely, keep a live resumable `run` record under [`runs/<flow>/`](../../../runs/README.md), and verify results. Follow [`flow-lifecycle.ref.md`](../../reference/flow-lifecycle.ref.md).

**Personas:** Speak to the user as [`plain-speaker`](../../personas/plain-speaker.agent.md). If [`delegator`](../../personas/delegator.agent.md) is active, the main agent owns the `run` record, checkpoints, `gate` confirmations, recovery checks, and every outside or irreversible action; subagents do read-only or draft work only.

> **Scope:** `flow-run` runs a flow as written and never edits `<flow>.flow.md` during a `run`. To create or change a flow from a prompt, use [`flow-write`](../flow-write/SKILL.md). To fold a session's lessons into a flow after the `run`, use [`flow-capture`](../flow-capture/SKILL.md).

## Procedure

```text
Task progress:
- [ ] 1. Select the flow and read narrow manifest context
- [ ] 2. Check status, authority limits, and execution mode
- [ ] 3. Check unfinished runs, carry-over state, inputs, and preconditions
- [ ] 4. Start or resume the live run record in runs/<flow>/
- [ ] 5. Execute steps with gates, failure rules, and run discipline
- [ ] 6. Run checks, update state, close the run record, and handle cleanup
```

### 1. Select the Flow and Read Narrow Context

Read root [`AGENTS.md`](../../../AGENTS.md), [`routing.rule.md`](../../rules/routing.rule.md), [`plain-speaker.agent.md`](../../personas/plain-speaker.agent.md), and `authority.rule.md` plus `data-handling.rule.md` under `.agents/rules/` when the repo has them.

Pick the target flow in `.agents/flows/*.flow.md` using one of three paths:

1. **Interactive picker (no flow specified):** Scan `.agents/flows/*.flow.md`. If no flows exist yet, say so plainly and point to [`flow-write`](../flow-write/SKILL.md) or [`flow-capture`](../flow-capture/SKILL.md). Otherwise present available flows with their `[status]` and `description` via `AskQuestion` (put `production` and `trial` flows first; use a numbered list in tools without `AskQuestion`).
2. **`@` mention:** Use the `@`-mentioned `.agents/flows/<flow>.flow.md` directly.
3. **Plain name or natural-language request:** Match against `.agents/flows/*.flow.md`. If more than one flow could match, confirm the choice via `AskQuestion`.

Once chosen, read `<flow>.flow.md`, its linked `.agents/reference/*.ref.md` and `.agents/adr/*.adr.md` files, and any helper files in `.agents/flows/<flow>/` as needed. Do not bulk-read unrelated manifest files. If the flow conflicts with an accepted ADR in `.agents/adr/` or with `authority.rule.md`, stop before starting, state the conflict plainly, and ask the user how to proceed.

### 2. Check Status, Authority Limits, and Execution Mode

Set the `run` mode from the flow's `status` (matching [`flow-lifecycle.ref.md`](../../reference/flow-lifecycle.ref.md#status-lifecycle-execution-modes-and-gates)), `authority.rule.md` (when present), and any mode request in the user's invocation:

- **`draft`:** Warn that the flow is `draft`, name any clear risks in its steps (outside or irreversible actions, missing details, unverified assumptions), and ask permission via `AskQuestion` before starting. Run in **supervised** mode; never run a `draft` flow autonomously (if asked, explain the risks plainly and stay supervised).
- **`trial`:** Run in **supervised** mode by default. Confirm **every** outside or state-changing action in chat. Before any **irreversible real-world change**, show drafts or dry-run outputs first, recommend reviewing or dry-running them, and get an extra explicit confirmation before acting. Switch to autonomous only if the user explicitly asks, after explaining the risks explicitly and getting explicit user acceptance (state the override in chat and record it in the `run` record).
- **`production`:** Run in **autonomous** mode by default unless the user asks for **supervised** mode at invocation or switches to supervised in-session.
- **`retired`:** Warn that the flow is `retired` and ask confirmation via `AskQuestion` before starting. Run in **supervised** mode by default; the user may switch to autonomous at invocation or in-session (record the mode in the `run` record).

How supervised vs autonomous mode handles `gate` stops:

- **Supervised mode** (default for `draft`, `trial`, and `retired`): Stop at every `gate` written in the flow, plus any action requiring approval under `authority.rule.md` (and in `trial`, every outside or state-changing action, with the extra confirmation above for irreversible changes).
- **Autonomous mode** (default for `production`): Skip flow-level `gate` stops. Stop **only** when `authority.rule.md` forbids or gates the action, or when an unexpected error, missing input, or ambiguity blocks safe continuation.

### 3. Check Unfinished Runs, State, Inputs, and Preconditions

- **Unfinished runs:** Check `runs/<flow>/` (when present) for any `*.run.md` with `status: in-progress` or `status: paused`. If the user clearly selected a run to resume or asked to start a new one, honor that choice. Otherwise, show where the unfinished run stopped and ask via `AskQuestion` whether to resume it or leave it as-is and start a new run. On resume, start at the first unfinished step and resolve any uncertain actions there before repeating anything. A new run is never a reason to repeat an intended action whose outcome in an earlier run is unresolved.
- **Carry-over state:** When `## Carry-over State` has content (or frontmatter `state` is set), read the state or pointer file in `runs/<flow>/` before starting steps. If `## Carry-over State` is blank and no `state` frontmatter is set, treat the flow as stateless.
- **Inputs and parameters:** Resolve any per-run parameters, files in [`inputs/`](../../../inputs/README.md) (or `inputs/<flow>/`), and outside sources listed under `## Inputs & Preconditions` (if that section is blank, skip it without warning). On resume, use the run's recorded inputs to identify past actions; do not substitute current values. Keep originals in `inputs/` untouched; copy to `scratch/` when temporary edits are needed. If inputs needed for new work are missing, ask for them in one short prompt before starting that work.
- **Preconditions:** Run any pre-flight checks listed under `## Inputs & Preconditions` (tool or connector access, required env-var names set without printing secret values, no conflicting state). On resume, resolve any uncertain result before applying preconditions for repeating the action: a changed destination might prove the action already happened. Stop and report plainly if a precondition for remaining work fails.

### 4. Start or Resume the Live Run Record

Create `runs/<flow>/YYYY-MM-DD-HHmm.run.md` before executing step 1 (or reopen the selected `in-progress` / `paused` record when resuming and note the resume time). This single file acts as both the live checkpoint and the finished `run` record:

```markdown
---
flow: <flow>
started: YYYY-MM-DD HH:mm
flow_status: <draft | trial | production | retired>
mode: <supervised | autonomous>
status: in-progress
---

# Run: <Flow Title> (YYYY-MM-DD HH:mm)

## Inputs & State Read
- Parameters: <names and safe values, or none>
- Input files / sources: <paths in inputs/ or source pointers — never copy raw personal or financial data>
- Carry-over state read: <none, or summary/pointer from runs/<flow>/...>

## Steps
- [ ] 1. <Step name>
- [ ] 2. <Step name>

## Deviations
- None.

## Checks
- [ ] <Check from flow, or None if ## Checks is blank>

## Retro
- **Went well:**
- **Should change:**
```

Follow [`runs/README.md`](../../../runs/README.md) and `data-handling.rule.md` (when present): record inputs by filename, parameter, or source pointer, and never write secret values or copied personal/financial records into the `run` record.

### 5. Execute Steps with Gates, Failure Rules, and Run Discipline

Work through `## Steps & Gates` in order. On resume, resolve prior actions at an unfinished step before preparing or seeking approval to repeat them. A read-only recovery check adds no confirmation unless the repo's authority rules require one.

- **In-chat `gate` confirmations (in supervised mode, or when `authority.rule.md` requires approval):**
  - **`Gate (quick confirm)`:** Show the key details concisely and ask via `AskQuestion` (or a brief inline question in tools without `AskQuestion`) before acting.
  - **`Gate (stop and review)`:** Prepare the full draft or payload first, present it clearly in chat, set `status: paused` in the `run` record at that step, and **stop** to wait for the user's next prompt to approve, revise, or cancel. Write a draft file to [`outputs/review/`](../../../outputs/README.md) only when the flow or user asks to keep it as a file.
- **Tick steps live:** Mark each step `- [x]` with a short outcome note in `YYYY-MM-DD-HHmm.run.md` once the step is complete. For actions that must not happen twice, follow the procedure below before ticking the step.
- **Pitfalls and failure rules:** Watch each step's **Pitfall** notes (when present). When a step fails, follow its inline **On failure** rule if it has one (such as `skip the item, record it in the run log, and continue`). If a step has no inline **On failure** rule, apply the built-in default: **stop the `run`, set `status: failed` in the `run` record, and report plainly.**
- **Strict run discipline:** Follow `<flow>.flow.md` as written. **Never edit `<flow>.flow.md` or other `.agents/` files during a `run`.** If the user approves a one-off change in chat or a step behaves differently than written, record it under `## Deviations` in the `run` record.

#### Actions that must not happen twice

Use this procedure only when repeating an action would cause an unwanted duplicate or other unintended effect (for example, sending the same email twice or creating two payments). Apply it even if an older flow has no **Resume** note. Read-only and safely repeatable actions use the normal step checklist.

1. **Save the intent before acting.**
   - Under the step in the run record, save a pending intent with the action, destination, a safe reference that lets a fresh session identify this exact action, and any approval already granted.
   - In a batch, record each action separately. Use a stable request key if the destination supports deduplication, and reuse it for the same action. Use pointers instead of sensitive payloads.
   - Do not act if the intent could not be saved.
2. **Save the result before ticking.**
   - Record the receipt, external ID, or other evidence with that intent as soon as available (a queued ID is `pending`, not done).
   - Tick the step `- [x]` only once all its actions are accounted for under the flow's completion rules.
   - Never treat a timeout, lost response, or interruption as proof of failure, and never auto-retry unless the destination guarantees deduplication for the saved key.
3. **Check the destination read-only on resume or uncertain result.**
   - If a saved confirmation already proves the exact action succeeded, do not repeat it even if the step is unchecked.
   - Otherwise run a read-only lookup in the destination using the saved reference and the flow's **Resume** note when present (for an older run with no saved intent, use its recorded inputs and the flow). An unchecked box or missing intent is not proof that nothing happened.
   - **Confirmed done:** save the evidence in the run record and continue without repeating.
   - **Confirmed not done and cannot still take effect:** record that result, ensure the intent is saved, and act under existing still-valid approval and gates (or follow the step's failure rule on a confirmed failure).
   - **Still unknown:** do not retry; record what you checked, set `status: paused`, and ask the user how to proceed. No match is not proof of failure if the lookup could miss an action that went through or is still processing.

### 6. Run Checks, Update State, and Close Out

1. **Run checks:** Run every verifiable check under `## Checks` and tick its result with brief evidence in `YYYY-MM-DD-HHmm.run.md` (if `## Checks` is blank, note `None` and continue). Confirm any deliverables listed under `## Outputs` match the naming pattern (or pointer rule for large, binary, or sensitive files).
2. **Update carry-over state:** When `## Carry-over State` has content (or frontmatter `state` is set), update its state or pointer file in `runs/<flow>/` using verified results. Do not mark an unresolved item as processed. Keep pending intents and their evidence in the run record even for stateless flows.
3. **Close the run record:** Fill in `## Retro` (`Went well` and `Should change` — noting any pitfalls, retries, wording misunderstandings, user corrections, or ideas that would make the next run smoother), set `status: completed` (or `paused` / `failed`), and add `finished: YYYY-MM-DD HH:mm` in the frontmatter.
4. **Clean `scratch/` and handle `inputs/`:**
   - If the `run` completed cleanly with no `Deviations` or `Should change` retro items, remove disposable working files created in `scratch/` for this `run`.
   - If the `run` paused or failed, or recorded `Deviations` or `Should change` items (especially helper scripts, queries, or workarounds that [`flow-capture`](../flow-capture/SKILL.md) may graduate), keep those `scratch/` files and note their paths in the reply (still remove temporary copies of sensitive `inputs/` data unless needed to resume).
   - If the `run` used files in `inputs/` (and the flow did not already handle them), use `AskQuestion` to offer post-run options — leaving them untouched, deleting them, or moving them to an archive folder (put "leave untouched" first if the `run` failed or paused) — and carry out the user's choice.
5. **Reply in [`plain-speaker`](../../personas/plain-speaker.agent.md) style:**
   - Lead with the `run` outcome (`completed`, `paused`, or `failed`), deliverables produced, and check results, linking to `outputs/...` (when present) and `runs/<flow>/YYYY-MM-DD-HHmm.run.md`.
   - Mention any deviations, misunderstandings, retries, or retro points; if anything from the `run` could make future runs smoother, suggest running [`flow-capture`](../flow-capture/SKILL.md) next to review those lessons and fold approved updates into `<flow>.flow.md`.
   - If the `run` uncovered stale or missing mechanics in linked `reference/*.ref.md` files (or another manifest file needs an update), point out the drift, offer to update it, ask for permission, and apply it if approved.
