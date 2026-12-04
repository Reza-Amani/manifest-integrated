---
name: flow-run
description: "Execute a flow (*.flow.md) safely with status and mode checks, in-chat gate confirmations, live resumable run records in runs/<flow>/, verification checks, and optional carry-over state. Use when the user invokes /flow-run, @-mentions a *.flow.md file to run, or asks to run, resume, or test a repeatable procedure or flow."
---

# Flow Run

Execute an existing [`flow`](../../flows/README.md) (`*.flow.md`) safely, keep a live resumable `run` record under [`runs/<flow>/`](../../../runs/README.md), and verify results.

**Personas:** Speak to the user as [`plain-speaker`](../../personas/plain-speaker.agent.md) — short replies, main point first, common words, and defined terms from [`terms.rule.md`](../../rules/terms.rule.md). If [`delegator`](../../personas/delegator.agent.md) is active, the main agent keeps the `run` record, checkpoints, `gate` confirmations, and outside or irreversible actions; subagents do read-only or draft work only.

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

1. **Interactive picker (no flow specified):** Scan `.agents/flows/*.flow.md` (and `routing.rule.md`). If no flows exist yet, say so plainly and point to [`flow-write`](../flow-write/SKILL.md) or [`flow-capture`](../flow-capture/SKILL.md). Otherwise present available flows with their `[status]` and `description` via `AskQuestion` (put `production` and `trial` flows first; use a numbered list in tools without `AskQuestion`).
2. **`@` mention:** Use the `@`-mentioned `.agents/flows/<flow>.flow.md` directly.
3. **Plain name or natural-language request:** Match against `routing.rule.md` and `.agents/flows/*.flow.md`. If more than one flow could match, confirm the choice via `AskQuestion`.

Once chosen, read `<flow>.flow.md`, its linked `.agents/reference/*.ref.md` and `.agents/adr/*.adr.md` files, and any helper files in `.agents/flows/<flow>/` as needed. Do not bulk-read unrelated manifest files. If the flow conflicts with an accepted ADR in `.agents/adr/` or with `authority.rule.md`, stop before starting, state the conflict plainly, and ask the user how to proceed.

### 2. Check Status, Authority Limits, and Execution Mode

Set the `run` rules from the flow's `status` (canonical runtime definition below), `authority.rule.md` (when present), and any mode request in the user's invocation:

- **`draft`:** Warn the user that the flow is in `draft` status, name any clear risks you see in its steps (such as outside or irreversible actions, missing details, or unverified assumptions), and ask for permission via `AskQuestion` before starting. If confirmed, run in **supervised** mode. Never run a `draft` flow autonomously.
- **`trial`:** Run in **supervised** mode by default. Every outside or state-changing action needs human confirmation in chat. Before any **irreversible real-world change**, prepare drafts or showcase dry-run outputs first, recommend reviewing or dry-running them, and get an extra explicit confirmation from the user before offering and executing the real action.
- **`production`:** Run in **supervised** mode unless the user states otherwise. Run in **autonomous** mode **only** when the user explicitly permits autonomous execution at invocation time, or promotes the `run` to autonomous execution during the session.
- **`retired`:** Warn the user that the flow is `retired` and ask for confirmation via `AskQuestion`. If confirmed, run in **supervised** mode by default.

How supervised vs autonomous mode handles `gate` stops:

- **Supervised mode:** Stop at every `gate` written in the flow, plus any action requiring approval under `authority.rule.md` (and in `trial`, every outside or state-changing action, with the extra confirmation above for irreversible changes).
- **Autonomous mode:** Skip flow-level `gate` stops. Stop **only** when `authority.rule.md` forbids or gates the action, or when an unexpected error, missing input, or ambiguity blocks safe continuation. Never run `draft` flows autonomously (if asked, explain the risks plainly and stay supervised). Do not run `trial` or `retired` flows autonomously by default; if the user asks for autonomous mode on a `trial` or `retired` flow, explain the risks explicitly first, and promote to autonomous mode only if the user explicitly accepts those risks (state the override in chat and record it in the `run` record).

### 3. Check Unfinished Runs, State, Inputs, and Preconditions

- **Unfinished runs:** Check `runs/<flow>/` (when present) for any `*.run.md` with `status: in-progress` or `status: paused`. If one exists, show where it stopped and ask via `AskQuestion` whether to **resume** from its next unchecked step (never repeating already-completed outside actions) or leave it as-is and **start a new run**.
- **Carry-over state:** When the flow includes `## Carry-over State` (or frontmatter `state`), read the state or pointer file in `runs/<flow>/` before starting steps.
- **Inputs and parameters:** Resolve all per-run parameters, files in [`inputs/`](../../../inputs/README.md) (or `inputs/<flow>/`), and outside sources under `## Inputs & Preconditions`. Keep originals in `inputs/` untouched; copy to `scratch/` when temporary edits are needed. If required parameters or files are missing, ask for them in one short prompt before starting.
- **Preconditions:** Run the flow's pre-flight checks (tool or connector access, required env-var names set without printing secret values, no conflicting state). Stop and report plainly if a precondition fails.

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
- Parameters: <names and safe values>
- Input files / sources: <paths in inputs/ or source pointers — never copy raw personal or financial data>
- Carry-over state read: <none, or summary/pointer from runs/<flow>/...>

## Steps
- [ ] 1. <Step name>
- [ ] 2. <Step name>

## Deviations
- None.

## Checks
- [ ] <Check from flow>

## Retro
- **Went well:**
- **Should change:**
```

Follow [`runs/README.md`](../../../runs/README.md) and `data-handling.rule.md` (when present): record inputs by filename, parameter, or source pointer, and never write secret values or copied personal/financial records into the `run` record.

### 5. Execute Steps with Gates, Failure Rules, and Run Discipline

Work through `## Steps & Gates` in order:

- **In-chat `gate` confirmations (in supervised mode, or when `authority.rule.md` requires approval):**
  - **`Gate (quick confirm)`:** Show the key details concisely and ask via `AskQuestion` (or a brief inline question in tools without `AskQuestion`) before acting.
  - **`Gate (stop and review)`:** Prepare the full draft or payload first, present it clearly in chat, set `status: paused` in the `run` record at that step, and **stop** to wait for the user's next prompt to approve, revise, or cancel. Write a draft file to [`outputs/review/`](../../../outputs/README.md) only when the flow or user asks to keep it as a file.
- **Tick steps live:** Mark each step `- [x]` with a short outcome note (such as output path or external ID) in `YYYY-MM-DD-HHmm.run.md` as soon as it finishes — **immediately** after any outside action so a resumed `run` never repeats it.
- **Follow inline pitfalls and failure rules:** Watch each step's **Pitfall** notes. When a step fails, follow its **On failure** rule (`skip the item, record it in the run log, and continue` vs `stop the run and report`). For any unexpected failure with no rule, stop the `run`, set `status: failed` in the `run` record, and report plainly.
- **Strict run discipline:** Follow `<flow>.flow.md` as written. **Never edit `<flow>.flow.md` or other `.agents/` files during a `run`.** If the user approves a one-off change in chat or a step behaves differently than written, record it under `## Deviations` in the `run` record.

### 6. Run Checks, Update State, and Close Out

1. **Run checks:** Run every verifiable check under `## Checks` and tick its result with brief evidence in `YYYY-MM-DD-HHmm.run.md`. Confirm deliverables in [`outputs/`](../../../outputs/README.md) match the flow's naming pattern (or pointer rule for large, binary, or sensitive files).
2. **Update carry-over state:** When the flow uses `## Carry-over State` (or pauses mid-run), update the state or pointer file in `runs/<flow>/` so the next `run` continues without duplicate actions.
3. **Close the run record:** Fill in `## Retro` (`Went well` and `Should change`), set `status: completed` (or `paused` / `failed`), and add `finished: YYYY-MM-DD HH:mm` in the frontmatter.
4. **Clean `scratch/` and handle `inputs/`:** If the `run` completed cleanly with no `Deviations` or `Should change` retro items, remove disposable working files created in `scratch/` for this `run`. If the `run` paused or failed, or recorded `Deviations` or `Should change` items (especially helper scripts, queries, or workarounds in `scratch/` that [`flow-capture`](../flow-capture/SKILL.md) may graduate), keep those `scratch/` files and note their paths in the reply (still remove temporary copies of sensitive `inputs/` data unless needed to resume). If the `run` used files in `inputs/` (and the flow did not already handle them), use `AskQuestion` to offer plausible post-run options for those files — such as leaving them untouched, deleting them, or moving them to an archive folder (put "leave untouched" first if the `run` failed or paused) — and carry out the user's choice.
5. **Reply in [`plain-speaker`](../../personas/plain-speaker.agent.md) style:**
   - Lead with the `run` outcome (`completed`, `paused`, or `failed`), deliverables produced, and check results, linking to `outputs/...` and `runs/<flow>/YYYY-MM-DD-HHmm.run.md`.
   - Mention any deviations or retro points, and if the `run` revealed a standing improvement for the procedure, suggest updating `<flow>.flow.md` next via [`flow-capture`](../flow-capture/SKILL.md) (or [`flow-write`](../flow-write/SKILL.md)).
   - If any manifest files need an update after the `run`, offer that to the user, ask for permission, and apply it if approved.
