# Flow Lifecycle

This reference defines how repeatable operational work moves from rough discovery or verbal description to safe execution, recovery, and continuous improvement in an integrated repository. 

Repeatable domain procedures live as `<flow>.flow.md` files under [`.agents/flows/`](../flows/),. Keeping flows in `.agents/flows/` and running them through [`flow-run`](../skills/flow-run/SKILL.md) keeps the `/` skill menu focused on reusable agent tools and prevents a `draft` or `retired` flow from running without safety checks. 

## Artifacts and Roles

| Location                                    | Created / maintained by                                              | Required?              | Purpose                                                                                                                                                                                                                                                                          |
| ------------------------------------------- | -------------------------------------------------------------------- | ---------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `.agents/findings/YYYY-MM-DD-<topic>.md`    | `explore`                                                            | Optional               | Off-leash operational discovery notes: current-reality friction, tool or vendor comparisons, highlights, ruled-out ideas, primary-source findings, and open questions (falls back to `scratch/<topic>-explore.md` when `findings` is exempted or disposable notes are requested) |
| `library/<source>`                          | User                                                                 | Optional               | Untouched original external files carrying lasting knowledge (SOPs, manuals, contracts, policies, diagrams, reference spreadsheets); source material for extraction                                                                                                              |
| `.agents/reference/<topic>.ref.md`          | `manifest-capture`, `flow-capture`, `flow-write`, or post-run update | As needed              | Agent-ready working copy of external system mechanics, connectors, accounts, read/write access, and credential env-var names (never secret values), linking back to `library/` when extracted                                                                                    |
| `.agents/flows/<flow>.flow.md`              | `flow-write` or `flow-capture`                                       | Required per flow      | Canonical step-by-step domain procedure: metadata (`status`, `trigger`, optional `state`), manifest sources, inputs/preconditions, ordered steps with `gate` stops, failure rules, pitfalls, **Resume** notes, outputs, checks, and optional carry-over state                    |
| `.agents/flows/<flow>/`                     | `flow-write` or `flow-capture`                                       | on demand              | Companion folder added only when a flow genuinely needs helper scripts, templates, or queries (parameterized and graduated from `scratch/`)                                                                                                                                      |
| `inputs/` (or `inputs/<flow>/`)             | User                                                                 | Optional (gitignored)  | Short-lived task data handed over for a run; kept untouched while running and cleared, archived, or kept at closeout per user choice                                                                                                                                             |
| `runs/<flow>/YYYY-MM-DD-HHmm.run.md`        | `flow-run`                                                           | Required per run       | Live checkpoint and finished `run` record: inputs and state read, ticked steps, pending intents and receipts for non-repeatable actions, deviations, check results, and retro                                                                                                    |
| `runs/<flow>/<state-file>`                  | `flow-run`                                                           | Optional               | Carry-over state across runs (cursors, processed IDs, pending items), or a short pointer when the real state lives in an external system                                                                                                                                         |
| `outputs/` (and optional `outputs/review/`) | `flow-run`                                                           | Per flow               | Finished deliverables taken away (or short pointers for large, binary, or sensitive files); `outputs/review/` holds drafts or handoffs only when a person or flow asks to keep them as files                                                                                     |
| `scratch/`                                  | Any session or run                                                   | Ephemeral (gitignored) | Disposable working copies of `inputs/`, trial scripts, or overflow capture briefs (`scratch/<flow>-capture.md`); reusable helpers graduate to `.agents/flows/<flow>/` or `scripts/`, and disposables are removed at closeout                                                     |

Each area has one job: `library/` holds **untouched lasting sources**, `reference/` holds **how systems work**, `flows/` holds **how repeatable procedures run**, `inputs/` holds **this run's data**, `runs/` holds **what happened and what carries over**, and `outputs/` holds **what people take away**. See [`flows/README.md`](../flows/README.md) for the canonical flow template and [`runs/README.md`](../../runs/README.md) for the run-record layout.

## Source of Truth and Manifest Separation

Keep every operational fact in one canonical home and link to it instead of copying:

1. **Processed manifest docs over raw** `library/` **files:** Extract stable system, connector, account, and credential env-var facts from `library/` into `.agents/reference/*.ref.md` (linking back to `library/`). Flows link to processed `.agents/reference/*.ref.md` and `.agents/adr/*.adr.md` files rather than copying setup mechanics or pointing directly to raw `library/` documents when processed docs exist.
2. **Authority and ADR precedence:** Accepted ADRs in [`.agents/adr/`](../adr/) and repo-wide rules (`authority.rule.md`, `data-handling.rule.md`) override any flow. If a flow conflicts with an accepted ADR or `authority.rule.md`, `flow-run`, `flow-write`, and `flow-capture` stop before acting, state the conflict plainly, and ask the user how to proceed.
3. **Flow-local rules vs. repo-wide ADRs:** Rules, pitfalls, failure handling, and checks specific to one procedure stay inside `<flow>.flow.md`. Only propose an ADR under `.agents/adr/NNNN-short-title.adr.md` (with user approval) for durable, hard-to-reverse repo-level trade-offs that pass all three tests in [`adr/README.md`](../adr/README.md).
4. **Data hygiene and secret boundaries:** Never copy secret values or live personal/financial records from `inputs/`, `runs/`, `outputs/`, or `library/` into `.agents/` or graduated helpers. Record credentials by env-var name only, keep per-run inputs in `inputs/` (working on copies in `scratch/` when edits are needed), and follow `data-handling.rule.md` when present (including whether `runs/` is tracked or gitignored).
5. **Run discipline:** Never edit `<flow>.flow.md` or other `.agents/` files during an active `flow-run`. Record one-off exceptions and behavioral drift under `## Deviations` and `## Retro` in `runs/<flow>/YYYY-MM-DD-HHmm.run.md`, then fold proven improvements into the flow afterwards with `flow-capture` (or `flow-write`).

## Common Composable Paths

Any path below is valid depending on how well understood the procedure already is:

- **Discovery first (hazy operational problem, painful existing flow, or tool comparison):** `explore` (`.agents/findings/YYYY-MM-DD-<topic>.md`) → _(future session:_ `flow-write`_, hands-on trial +_ `flow-capture`_, or_ `manifest-capture`_)_
- **Hands-on capture (figure it out live, then codify):** exploratory session (using `inputs/` and `scratch/`) → `flow-capture` (writes `<flow>.flow.md` in `draft`, graduates `scratch/` helpers, updates `reference/`) → optional `flow-review` → clean-room `flow-run` in a fresh chat
- **Prompt- or SOP-led authoring (known procedure or** `library/` **SOP):** optional `manifest-capture` (extract system facts from `library/` into `reference/*.ref.md`) → `flow-write` (`<flow>.flow.md` in `draft`) → optional `flow-review` → clean-room `flow-run` in a fresh chat
- **Pre-commit or pre-promotion audit (**`draft` **→** `trial` **→** `production`**):** `flow-review` (read-only audit in diff mode or full-flow mode for safety, gates, duplicate-action recovery, leaked data, and fresh-session executability) → apply approved fixes via `flow-write` or `flow-capture`
- **Routine execution and continuous refinement:** `flow-run` (executes `<flow>.flow.md` as written and logs `## Deviations` and `## Retro` in `runs/<flow>/`) → `flow-capture` (folds proven run lessons into `<flow>.flow.md`) or `flow-write` (applies a targeted prompt change) → optional `flow-review`
- **Reference-only routine (no automation wanted):** `manifest-capture` offers `flow-write` or `flow-capture` when material is flow-like; only if the user insists does it record a clearly labeled **non-automated / reference routine** inside `.agents/reference/<topic>.ref.md`

## Status Lifecycle, Execution Modes, and Gates

Each flow declares a single `status` in YAML frontmatter (`draft` → `trial` → `production` → `retired`) that governs how `flow-run` executes it:

| Status | Default mode | Pre-run check | Gate and action handling | Autonomous mode allowed? |
| --- | --- | --- | --- | --- |
| `draft` | Supervised | Warns that the flow is `draft`, names clear risks in its steps, and asks permission before starting | Stops at every `gate` in the flow and any action gated by `authority.rule.md` | **Never** (explain risks plainly and stay supervised) |
| `trial` | Supervised | Starts supervised by default | Confirms **every** outside or state-changing action in chat; before any **irreversible real-world change**, shows drafts or dry-run outputs first, recommends reviewing or dry-running them, and gets an extra explicit confirmation before acting | Not by default; only after explaining risks explicitly and getting explicit user acceptance (recorded in the run record) |
| `production` | Supervised | Starts supervised unless the user states otherwise | Supervised stops at flow `gate` stops and `authority.rule.md` gates; autonomous skips flow-level `gate` stops | **Yes**, only when explicitly permitted at invocation or promoted in-session |
| `retired` | Supervised | Warns that the flow is `retired` and asks confirmation before starting | Supervised by default | Not by default; same explicit risk-acceptance override and run-record note as `trial` |

### Supervised vs. Autonomous Mode

- **Supervised mode (default):** Stops at every `gate` written in the flow, plus every action requiring approval under `authority.rule.md` (and in `trial`, every outside or state-changing action with the extra dry-run/draft confirmation before irreversible changes).
- **Autonomous mode:** Skips flow-level `gate` stops, but **still stops** whenever `authority.rule.md` forbids or gates an action, or whenever an unexpected error, missing input, or ambiguity blocks safe continuation.

### In-Chat Gates

Human confirmations happen in chat through two `gate` kinds:

- `Gate (quick confirm)` — show key details concisely and ask via `AskQuestion` (or a brief inline question) before acting.
- `Gate (stop and review)` — prepare the full draft or payload first, present it clearly in chat, set `status: paused` in the run record at that step, and **stop** to wait for the user's next message to approve, revise, or cancel. Write a file to `outputs/review/` only when the flow or user asks to keep it as a file.

### Triggers and Carry-Over State

- `trigger` — `on-demand` (default), `schedule`, or `event`. Include a **Trigger detail** bullet in `## Inputs & Preconditions` whenever `trigger` is `schedule` or `event`.
- **Carry-over state (**`state` **/** `## Carry-over State`**)** — omitted by default (stateless). Include only when work spans multiple days, chunks large volume, or pauses across runs. Store the state file (or a short pointer when real state lives in an external system) in `runs/<flow>/`; both are treated the same way. Update state only from verified results and never mark an unresolved item as processed.

## Failure Rules, Idempotency, and Resume Recovery

- **Inline failure rules:** Risky steps declare an **On failure** rule (`skip the item, record it in the run log, and continue` vs. `stop the run and report`). Any unexpected failure with no rule stops the run, sets `status: failed` in the run record, and reports plainly.
- **Unfinished runs:** Before starting step 1, `flow-run` checks `runs/<flow>/` for any `*.run.md` with `status: in-progress` or `status: paused` and asks whether to resume it or start a new run (unless the user already chose). On resume, use the run's recorded inputs, start at the first unfinished step, and resolve any uncertain actions **before** re-checking repeat preconditions. Starting a new run is never a reason to repeat an action whose outcome in an earlier run is unresolved.
- **Actions that must not happen twice:** Whenever repeating an action could cause an unwanted duplicate or side effect (such as sending an email twice or creating two payments), `flow-run` follows a 3-step recovery protocol — even if an older flow has no **Resume** note:
  1. **Save intent before acting:** Record a pending intent under the step in `YYYY-MM-DD-HHmm.run.md` with the action, destination, safe identifying reference, any prior approval, and a stable deduplication key if supported (one entry per item in batches; pointers instead of sensitive payloads). Do not act if the intent cannot be saved.
  2. **Save result before ticking:** Record the receipt, external ID, or evidence with that intent immediately (a queued ID is `pending`, not done). Tick `- [x]` only once all actions in the step are accounted for. Never treat a timeout, lost response, or interruption as proof of failure, and never auto-retry unless the destination guarantees deduplication for the saved key.
  3. **Check the destination read-only on resume or uncertain result:** If a saved confirmation already proves the exact action succeeded, do not repeat it even if the step box is unchecked. Otherwise perform a read-only lookup in the destination using the saved reference and the flow's **Resume** note (a read-only check adds no new gate unless `authority.rule.md` requires one):
     - **Confirmed done** → save the evidence and continue without repeating.
     - **Confirmed not done and cannot still take effect** → record it, then act under existing still-valid approval/gates (or follow the step's failure rule on a confirmed failure).
     - **Still unknown** → do not retry; record what was checked, set `status: paused`, and ask the user how to proceed.

## Skills and Stage Rules

### 1. `explore` (Open-Minded Operational Discovery and Brainstorming)

- **Inputs:** Rough operational spark, painful or broken existing flow, tool/vendor comparison, or open domain question (or an existing `.agents/findings/YYYY-MM-DD-<topic>.md` to continue).
- **Behavior:** Runs an anti-sycophantic, off-leash brainstorming session. Reads existing flows, recent `runs/<flow>/` records (deviations, failures, retros), linked `reference/*.ref.md` docs, and `library/` originals freely as **diagnostic context** (deep inspection when rethinking current operations; lighter for greenfield ideas) without letting old ADRs, rules, or habits veto ideas. Searches the web for similar workflows, tool/connector limits, and reputable primary/regulatory sources; challenges premises; proactively offers simpler (`0.1x`), bolder (`10x`), and human-vs-agent boundary alternatives; and tracks user-highlighted points, agreements, ruled-out items (with reasons), verified facts, and open questions separately from unconfirmed suggestions.
- **Output:** `.agents/findings/YYYY-MM-DD-<topic>.md` (or `scratch/<topic>-explore.md` fallback) — open exploration notes, never a premature flow, rule, or ADR. Hands off cleanly to `flow-write`, `flow-capture`, or `manifest-capture` in a future session.

### 2. `manifest-capture` (Supporting Facts, Rules, ADRs, and Flow Handoff)

- **Inputs:** Untouched `library/` files, a direct user prompt, or durable discoveries from the current session (or a combination).
- **Behavior:** Routes each piece of knowledge to its single canonical `.agents/` home (`reference/*.ref.md`, `rules/*.rule.md`, `adr/NNNN-*.adr.md`, `findings/YYYY-MM-DD-*.md`), proactively refreshes related stale `reference/*.ref.md` mechanics, and runs quick fact-review only where certainty, missing facts, or ADR/authority boundaries require it — never inventing rules or guardrails. When content is flow-like (a repeatable step-by-step routine or SOP), offers `flow-capture` (if executed in-session) or `flow-write` (if from a prompt or `library/`) instead of writing a flow itself, recording a non-automated reference routine in `reference/` only if the user insists.
- **Output:** Surgically created or updated `.agents/` files and synced `routing.rule.md` rows.

### 3. `flow-write` (Create or Change a Flow from a Verbal Prompt)

- **Inputs:** Verbal description of a new repeatable procedure (**Create mode**), or a named/`@`-mentioned existing `<flow>.flow.md` with requested changes (**Change mode**).
- **Behavior:** Reads narrow manifest context (`routing.rule.md`, `flows/README.md`, `manifest-structure.rule.md`, relevant ADRs, references, `authority.rule.md`, `data-handling.rule.md`), checks for ADR conflicts and unextracted `library/` sources, and asks **one short batch of questions** only for genuinely missing essentials (inputs, gates, failure rules, outputs, checks, non-default trigger or carry-over state). Applies the **fresh-session test** so a lighter model in a new chat can run the flow without guessing. Defaults `status` to `draft` and `trigger` to `on-demand` in Create mode unless stated otherwise; preserves existing `status` and `trigger` in Change mode unless asked to change them.
- **Output:** New or surgically updated `.agents/flows/<flow>.flow.md` (plus `.agents/flows/<flow>/` only if helpers are genuinely needed), updated `reference/*.ref.md` docs if stale, and a synced `routing.rule.md` row — followed by a clean-room `/flow-run` recommendation in a fresh chat.

### 4. `flow-capture` (Create or Update a Flow from Session or Run Evidence)

- **Inputs:** Steps actually executed in the current exploratory session (**Create mode**), or lessons, workarounds, pitfalls, and `## Deviations` / `## Retro` from a session or `runs/<flow>/*.run.md` record (**Change mode**). Run before conversation compaction when context fits; otherwise write a scrubbed brief to `scratch/<flow>-capture.md` (with `[seen]` vs. `[assumed]` provenance tags) to continue in a fresh chat.
- **Behavior:** Extracts the winning sequence from exact tool/connector calls, flags, filters, and paths; drops dead ends while converting errors and user corrections into **Pitfall** notes, **On failure** rules, and checks; tags `[seen]` vs. `[assumed]` items; parameterizes and scrubs all live names, IDs, dates, secrets, and personal/financial data; inspects `scratch/` to graduate reusable helpers into `.agents/flows/<flow>/` (or top-level `scripts/` if repo-wide); and shows a concise capture brief before asking one short batch of questions only for what evidence cannot prove (one-off vs. parameter vs. standing rule, gates, failure rules, open outputs/checks/trigger/state). Optionally uses a clean-room read-only subagent check on complex captures.
- **Output:** New or surgically updated `.agents/flows/<flow>.flow.md` matching [`flows/README.md`](../flows/README.md), graduated helpers, refreshed `reference/*.ref.md` files, synced `routing.rule.md`, and cleanup of superseded `scratch/` files — followed by a clean-room `/flow-run` recommendation in a fresh chat.

### 5. `flow-review` (Read-Only Flow Audit and Pre-Commit / Pre-Promotion Review)

- **Inputs:** Uncommitted flow changes under `.agents/flows/` (**Diff mode**), or a named/`@`-mentioned/selected `.agents/flows/<flow>.flow.md` and its companion helpers (**Full-flow mode**), such as after authoring or before promoting `draft` → `trial` → `production`. Audits written flow definitions only; never grades individual runs in `runs/<flow>/`.
- **Behavior:** Reads narrow context (`routing.rule.md`, `flows/README.md`, `manifest-structure.rule.md`, `terms.rule.md`, `authority.rule.md`, `data-handling.rule.md`, and relevant ADRs and references) with strict fresh-eyes discipline (never filling in gaps from chat memory; prefers a read-only subagent after authoring complex flows). Reviews in priority order: (1) safety, gates, authority, ADR compliance, and status/trigger changes; (2) duplicate-action recovery (**Resume** notes), **On failure** rules, and carry-over state; (3) secrets, leaked live task/personal/financial data, and protected folder boundaries; (4) fresh-session executability, companion helpers, and verifiable `## Checks`; and (5) manifest hygiene, links, and reference drift. If findings exist, checks `runs/<flow>/` only to warn if an `in-progress` or `paused` run must close before editing the flow.
- **Output:** Read-only severity-ranked report (`P0`–`P3`) in [`plain-speaker`](../personas/plain-speaker.agent.md) style with exact file/line evidence, concrete `flow-run` impact, and smallest suggested fixes, waiting for explicit instructions without editing any files.

### 6. `flow-run` (Execute, Resume, and Verify a Flow)

- **Inputs:** An `@`-mentioned `<flow>.flow.md`, a plain name or natural-language match, or no flow specified (presents an interactive picker ordered with `production` and `trial` flows first).
- **Behavior:** Reads narrow manifest context and linked references/ADRs (stopping on any ADR or `authority.rule.md` conflict), enforces `status` and `supervised` vs. `autonomous` rules, checks unfinished runs, carry-over state, `inputs/`, and preconditions, creates or reopens the live run record `runs/<flow>/YYYY-MM-DD-HHmm.run.md`, executes steps in order with in-chat `gate` stops, live step ticking, inline failure rules, and the 3-step recovery protocol for non-repeatable actions, runs every verifiable item under `## Checks`, updates carry-over state from verified results, closes `## Retro` and run status (`completed`, `paused`, or `failed`), cleans disposable `scratch/` files (retaining files needed for `flow-capture` or resumption when deviations/failures occurred), and offers post-run options for `inputs/` files.
- **Output:** Completed/paused/failed `runs/<flow>/YYYY-MM-DD-HHmm.run.md`, updated carry-over state if applicable, deliverables in `outputs/` (or external destinations), and a [`plain-speaker`](../personas/plain-speaker.agent.md) summary suggesting `flow-capture` if standing improvements surfaced and offering (with permission) to fix any `reference/*.ref.md` drift discovered during the run.

## Model Routing and Delegation

- **Strong model to explore and capture; lighter model to run:** Discovering a process (`explore`), writing a clean procedure (`flow-write`), or distilling a messy exploratory session (`flow-capture`) benefits from stronger reasoning so the finished flow passes the **fresh-session test** and runs reliably and cheaply on a lighter model in a fresh chat via `flow-run`.
- **With** [`delegator`](../personas/delegator.agent.md) **active:** During flow-building, capture, or audit sessions, `delegator` may delegate token-heavy source reading, summarization, drafting, or clean-room read-only checks (including `flow-review` or `flow-capture`'s fresh-eyes verification) to smaller or midsize subagents while keeping judgment and user Q&A in the main thread. During a `flow-run`, the **main agent** always owns the run record, checkpoints, `gate` confirmations, recovery checks, and every outside or irreversible action; subagents perform read-only or draft-only work only. `delegator` does not choose the model for a routine `flow-run`.

## Change Boundaries

- `explore` owns `.agents/findings/YYYY-MM-DD-<topic>.md` (or `scratch/<topic>-explore.md` fallback) only; it reads repo files freely for diagnosis while staying off-leash during ideation, never takes external actions, and never edits flows, rules, ADRs, references, `library/`, `inputs/`, `runs/`, or `outputs/`.
- `manifest-capture` owns durable manifest docs (`reference/`, `rules/`, `adr/`, `findings/`, and deferred coding backlog items); it never edits `library/`, `source/`, `inputs/`, `runs/`, `outputs/`, or `*.flow.md` (handing flow-like content to `flow-capture` or `flow-write`).
- `flow-write` owns `.agents/flows/<flow>.flow.md`, optional `.agents/flows/<flow>/`, related `reference/*.ref.md` refreshes, and `routing.rule.md` rows; it never edits `library/`, `inputs/`, `runs/`, or `outputs/`, and leaves existing `status` and `trigger` untouched in Change mode unless asked.
- `flow-capture` owns `.agents/flows/<flow>.flow.md`, optional `.agents/flows/<flow>/` (graduated parameterized helpers), related `reference/*.ref.md` refreshes, `routing.rule.md` rows, and cleanup of superseded `scratch/` files; it never edits `library/`, `inputs/`, `runs/`, or `outputs/`, and leaves existing `status` and `trigger` untouched in Change mode unless asked.
- `flow-review` is strictly read-only; it never edits files, applies fixes, runs flows, writes to outside systems, stages changes, or creates commits, and checks `runs/<flow>/` only to warn if an active or paused run exists before editing `<flow>.flow.md`.
- `flow-run` owns `runs/<flow>/YYYY-MM-DD-HHmm.run.md`, `runs/<flow>/<state-file>`, deliverables in `outputs/` (and `outputs/review/` when requested), disposable `scratch/` cleanup, and user-chosen `inputs/` post-run handling; it **never edits** `<flow>.flow.md` **or other** `.agents/` **files during a run** (offering post-run `reference/*.ref.md` drift fixes only with user permission after closeout).
- `sdd-wrapup` (from [`sdd-lifecycle.ref.md`](sdd-lifecycle.ref.md)) may update steps and checks in affected `.agents/flows/<flow>.flow.md` files when a coding change alters an interface or command those flows depend on, without running or testing the flows, and lists those edits in its wrap-up summary.
