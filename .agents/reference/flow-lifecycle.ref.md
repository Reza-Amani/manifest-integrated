# Flow Lifecycle

This reference defines how repeatable operational work moves from rough discovery or verbal description to safe execution, recovery, and continuous improvement in an integrated repository.

Repeatable domain procedures live as `<flow>.flow.md` files under [`.agents/flows/`](../flows/). Keeping flows in `.agents/flows/` and running them through [`flow-run`](../skills/flow-run/SKILL.md) keeps the `/` skill menu focused on reusable agent tools and protects flows with status checks.

## Artifacts and Roles

| Location | Created / maintained by | Required? | Purpose |
| --- | --- | --- | --- |
| `.agents/findings/YYYY-MM-DD-<topic>.md` | `explore` | Optional | Off-leash operational discovery notes: current-reality friction, tool or vendor comparisons, highlights, ruled-out ideas, primary-source findings, and open questions (falls back to `scratch/<topic>-explore.md` when `findings` is exempted or disposable notes are requested) |
| `library/<source>` | User | Optional | Untouched original external files carrying lasting knowledge (SOPs, manuals, contracts, policies, diagrams, reference spreadsheets); source material for extraction |
| `.agents/reference/<topic>.ref.md` | `manifest-capture`, `flow-capture`, `flow-write`, or post-run update | As needed | Agent-ready working copy of external system mechanics, connectors, accounts, read/write access, and credential env-var names (never secret values), linking back to `library/` when extracted |
| `.agents/flows/<flow>.flow.md` | `flow-write` or `flow-capture` | Required per flow | Canonical step-by-step domain procedure in short, plain-English bullet points: metadata (`status`, `trigger`, optional `state`), flow-specific manifest sources, inputs/preconditions, ordered steps with flow-unique gates, pitfalls, non-default failure rules, and **Resume** notes, outputs, checks, and carry-over state (unused sections left completely blank) |
| `.agents/flows/<flow>/` | `flow-write` or `flow-capture` | On demand | Companion folder added only when a flow genuinely needs helper scripts, templates, or queries (parameterized and graduated from `scratch/`) |
| `inputs/` (or `inputs/<flow>/`) | User | Optional (gitignored) | Short-lived task data handed over for a run; kept untouched while running and cleared, archived, or kept at closeout per user choice |
| `runs/<flow>/YYYY-MM-DD-HHmm.run.md` | `flow-run` | Required per run | Live checkpoint and finished `run` record: inputs and state read, ticked steps, pending intents and receipts for non-repeatable actions, deviations, check results, and retro |
| `runs/<flow>/<state-file>` | `flow-run` | Optional | Carry-over state across runs (cursors, processed IDs, pending items), or a short pointer when the real state lives in an external system |
| `outputs/` (and optional `outputs/review/`) | `flow-run` | Per flow | Finished deliverables taken away (or short pointers for large, binary, or sensitive files); `outputs/review/` holds drafts or handoffs only when a person or flow asks to keep them as files |
| `scratch/` | Any session or run | Ephemeral (gitignored) | Disposable working copies of `inputs/`, trial scripts, or overflow capture briefs (`scratch/<flow>-capture.md`); reusable helpers graduate to `.agents/flows/<flow>/` or `scripts/`, and disposables are removed at closeout |

Each area has one job: `library/` holds **untouched lasting sources**, `reference/` holds **how systems work**, `flows/` holds **how repeatable procedures run**, `inputs/` holds **this run's data**, `runs/` holds **what happened and what carries over**, and `outputs/` holds **what people take away**. For the canonical flow template, writing style, empty-section rule, and no-duplication rules, see [`flows/README.md`](../flows/README.md#rules); for repo-wide placement and data boundaries, see [`manifest-structure.rule.md`](../rules/manifest-structure.rule.md); for ADR precedence, see [`adr/README.md`](../adr/README.md#how-adrs-work-over-time); and for the run-record layout, see [`runs/README.md`](../../runs/README.md).

## Common Composable Paths

Any path below is valid depending on how well understood the procedure already is:

- **Discovery first (hazy operational problem, painful existing flow, or tool comparison):** `explore` (`.agents/findings/YYYY-MM-DD-<topic>.md`) → _(future session: `flow-write`, hands-on trial + `flow-capture`, or `manifest-capture`)_
- **Hands-on capture (figure it out live, then codify):** exploratory session (using `inputs/` and `scratch/`) → `flow-capture` (writes `<flow>.flow.md` in `draft`, graduates `scratch/` helpers, updates `reference/`) → optional `flow-review` → clean-room `flow-run` in a fresh chat
- **Prompt- or SOP-led authoring (known procedure or `library/` SOP):** optional `manifest-capture` (extract system facts from `library/` into `reference/*.ref.md`) → `flow-write` (`<flow>.flow.md` in `draft`) → optional `flow-review` → clean-room `flow-run` in a fresh chat
- **Pre-commit or pre-promotion audit (`draft` → `trial` → `production`):** `flow-review` (read-only audit in diff mode or full-flow mode) → apply approved fixes via `flow-write` or `flow-capture`
- **Routine execution and continuous refinement:** `flow-run` (executes `<flow>.flow.md` as written and logs `## Deviations` and `## Retro` in `runs/<flow>/`) → `flow-capture` (reviews run pitfalls, misunderstandings, and smoothness discoveries with the user and applies approved wording updates to `<flow>.flow.md`) or `flow-write` (applies a targeted prompt change) → optional `flow-review`
- **Small helper script (for a flow or the repo):** [`code-auto`](../skills/code-auto/SKILL.md) builds it from a short grilled spec. In a repo without `.agents/plans/`, the script and its `<task>.auto.md` (spec, how to run, run log) live in `scripts/<task>/`; a helper that serves only one flow goes in `.agents/flows/<flow>/`. Wiring the script into a flow is a separate step: `flow-write`, or `code-auto` with the user's approval.
- **Reference-only routine (no automation wanted):** `manifest-capture` offers `flow-write` or `flow-capture` when material is flow-like; only if the user insists does it record a clearly labeled **non-automated / reference routine** inside `.agents/reference/<topic>.ref.md`

## Status Lifecycle, Execution Modes, and Gates

Each flow declares a single `status` in YAML frontmatter (`draft` → `trial` → `production` → `retired`) that governs how `flow-run` executes it:

| Status | Default mode | Pre-run check | Gate and action handling | Autonomous mode allowed? |
| --- | --- | --- | --- | --- |
| `draft` | Supervised | Warns that the flow is `draft`, names clear risks in its steps, and asks permission before starting | Stops at every `gate` in the flow and any action gated by `authority.rule.md` | **Never** (explain risks plainly and stay supervised) |
| `trial` | Supervised | Starts supervised by default | Confirms **every** outside or state-changing action in chat; before any **irreversible real-world change**, shows drafts or dry-run outputs first, recommends reviewing or dry-running them, and gets an extra explicit confirmation before acting | Not by default; only after explaining risks explicitly and getting explicit user acceptance (recorded in the run record) |
| `production` | Autonomous | Starts autonomous unless the user states otherwise | Autonomous skips flow-level `gate` stops (still stops on `authority.rule.md` gates); supervised stops at both flow `gate` stops and `authority.rule.md` gates | **Yes**, by default; the user may switch to supervised at invocation or in-session |
| `retired` | Supervised | Warns that the flow is `retired` and asks confirmation before starting | Supervised stops at flow `gate` stops and `authority.rule.md` gates (autonomous skips flow-level `gate` stops) | Not by default; the user may switch to autonomous at invocation or in-session (recorded in the run record) |

### Supervised vs. Autonomous Mode

- **Supervised mode** (default for `draft`, `trial`, and `retired`): Stops at every `gate` written in the flow, plus every action requiring approval under `authority.rule.md` (and in `trial`, every outside or state-changing action, with the extra draft/dry-run confirmation before irreversible changes).
- **Autonomous mode** (default for `production`): Skips flow-level `gate` stops, but **still stops** whenever `authority.rule.md` forbids or gates an action, or whenever an unexpected error, missing input, or ambiguity blocks safe continuation.

### In-Chat Gates

Human confirmations happen in chat through two `gate` kinds:

- `Gate (quick confirm)` — show key details concisely and ask via `AskQuestion` (or a brief inline question) before acting.
- `Gate (stop and review)` — prepare the full draft or payload first, present it clearly in chat, set `status: paused` in the run record at that step, and **stop** to wait for the user's next message to approve, revise, or cancel. Write a file to `outputs/review/` only when the flow or user asks to keep it as a file.

### Triggers and Carry-Over State

- **`trigger`:** `on-demand` (default), `schedule`, or `event`. Include a **Trigger detail** bullet in `## Inputs & Preconditions` only when `trigger` is `schedule` or `event`.
- **Carry-over state:** Keep the `## Carry-over State` heading in the flow, left completely blank when stateless (and omit frontmatter `state`). Fill it in and set `state` in frontmatter only when work spans multiple days, chunks large volume, or pauses across runs. Store the state file (or a short pointer to external state) in `runs/<flow>/`, update it only from verified results, and never mark an unresolved item as processed.

## Failure Rules, Idempotency, and Resume Recovery

- **Default failure rule:** `flow-run` stops the run, sets `status: failed`, and reports plainly on any unexpected failure with no inline rule. Flows only declare an inline **On failure** bullet when a step needs different handling (for example, `skip the item, record it in the run log, and continue`).
- **Unfinished runs:** Before step 1, `flow-run` checks `runs/<flow>/` for any `*.run.md` with `status: in-progress` or `status: paused` and asks whether to resume it or start fresh (unless the user already chose). Starting a new run is never a reason to repeat an unresolved action from an earlier run.
- **Actions that must not happen twice:** Whenever repeating an action could cause an unwanted duplicate or side effect, `flow-run` runs its 3-step recovery protocol (**save intent before acting** → **save receipt/result before ticking** → **check the destination read-only on resume or uncertain outcome**, pausing if still unknown). See [`flow-run`](../skills/flow-run/SKILL.md#actions-that-must-not-happen-twice) for the exact runtime procedure; flows themselves include only a short **Resume** note naming the flow-specific reference and lookup check.

## Skills and Stage Rules

### 1. [`explore`](../skills/explore/SKILL.md) — Operational Discovery and Brainstorming

- **Inputs:** Rough operational spark, painful existing flow, tool/vendor comparison, or existing exploration note.
- **Behavior:** Runs as the [`off-leash`](../personas/off-leash.agent.md) persona, with brainstorming grounded in current repo reality (flows, runs, references, `library/`) and web research; challenges premises, offers simpler (`0.1x`) and bolder (`10x`) alternatives, and separates user agreements from open suggestions and ruled-out ideas.
- **Output:** `.agents/findings/YYYY-MM-DD-<topic>.md` (or `scratch/<topic>-explore.md` fallback) — never a premature flow, rule, or ADR.

### 2. [`manifest-capture`](../skills/manifest-capture/SKILL.md) — Supporting Facts, Rules, ADRs, and Flow Handoff

- **Inputs:** `library/` files, a user prompt, or the current conversation, including knowledge shared entirely in chat. Infers the intent, topic, and source when clear; otherwise stops to ask.
- **Session capture:** Uses the conversation as the primary source, asks the user to settle corrected or doubtful assumptions, and checks that the result stands on its own in a fresh session.
- **Behavior:** Routes each fact to its single `.agents/` home (`reference/`, `rules/`, `adr/`, `findings/`), refreshes stale `reference/*.ref.md` mechanics, and runs fact-review only where certainty or authority requires it. Hands flow-like content to `flow-capture` or `flow-write` (recording a non-automated reference routine in `reference/` only if the user insists).
- **Output:** Surgically created or updated `.agents/` files and synced `routing.rule.md` rows.

### 3. [`flow-write`](../skills/flow-write/SKILL.md) — Create or Change a Flow from a Verbal Prompt

- **Inputs:** Verbal description of a new procedure (**Create mode**) or a named/`@`-mentioned `<flow>.flow.md` with requested changes (**Change mode**).
- **Behavior:** Checks ADRs, `authority.rule.md`, references, and `library/` sources; asks short gap-filling questions only for genuinely needed essentials; writes short, human-readable bullet points following [`flows/README.md`](../flows/README.md) (flow-unique content only, unused sections left completely blank, fresh-session ready). Defaults to `status: draft` and `trigger: on-demand` in Create mode; preserves existing `status` and `trigger` in Change mode unless asked.
- **Output:** New or surgically updated `.agents/flows/<flow>.flow.md` (plus `.agents/flows/<flow>/` only when helpers are genuinely needed) and refreshed `reference/*.ref.md` docs (updating `routing.rule.md` only for new or changed reference docs, never for flows).

### 4. [`flow-capture`](../skills/flow-capture/SKILL.md) — Create or Refine a Flow from Session or Run Evidence

- **Inputs:** Proven steps from the current session (**Create mode**), or the chat conversation and `runs/<flow>/*.run.md` record after running an existing flow (**Change mode**). Writes a scrubbed brief to `scratch/<flow>-capture.md` if context is too full to finish safely.
- **Behavior:** In Create mode, distills winning commands/filters and drops dead ends; in Change mode, compares `<flow>.flow.md` against the session and run record to surface misunderstandings/unclear wording, mistakes/retries, pitfalls, user corrections, and smoothness discoveries (stopping cleanly if nothing needs changing). Tags `[seen]` vs `[assumed]`, scrubs and parameterizes live data, graduates reusable `scratch/` helpers into `.agents/flows/<flow>/` (or `scripts/`), presents proposed updates for the user to approve, correct, or skip before editing, and asks targeted questions only for open gaps or doubtful assumptions. Follows [`flows/README.md`](../flows/README.md) (plain bullet points, flow-unique content only, unused sections left completely blank).
- **Output:** New or surgically updated `.agents/flows/<flow>.flow.md` (tightening ambiguous wording in place where possible), graduated helpers, refreshed `reference/*.ref.md` docs (updating `routing.rule.md` only for reference docs), and cleaned `scratch/` files.

### 5. [`flow-review`](../skills/flow-review/SKILL.md) — Read-Only Flow and Diff Audit

- **Inputs:** Always requires a target flow — resolved from an explicit flow input, a git-modified flow and its diff (**Diff mode**), or the flow run in the current session (**Full-flow mode**). Audits written flow definitions and helpers only; never reviews what happened in a `run` (offers to switch to `flow-capture` if asked to learn from a run).
- **Behavior:** Fresh-eyes audit (preferring a read-only subagent on complex flows) checking: (1) safety, gates, authority, ADRs, and status/trigger changes; (2) logical and business-logic correctness (primary focus in Diff mode); (3) duplicate-action recovery, non-default failure rules, and carry-over state; (4) secrets, leaked live data, and protected folders; (5) fresh-session executability, helpers, and checks; and (6) readability (plain bullets, no jargon), no duplicated repo/`flow-run`/reference rules, empty-section hygiene (no forced filler), links, and reference drift.
- **Output:** Read-only `P0`–`P3` report in [`plain-speaker`](../personas/plain-speaker.agent.md) style with exact evidence, impact, and smallest suggested fixes, warning if an active or paused run exists in `runs/<flow>/`.

### 6. [`flow-run`](../skills/flow-run/SKILL.md) — Execute, Resume, and Verify a Flow

- **Inputs:** `@`-mentioned `<flow>.flow.md`, plain name/match, or interactive picker (ordered with `production` and `trial` flows first).
- **Behavior:** Checks ADR and `authority.rule.md` limits, enforces `status` and `supervised`/`autonomous` rules, checks unfinished runs, carry-over state (when non-blank), inputs, and preconditions (skipping blank sections cleanly), maintains the live run record `runs/<flow>/YYYY-MM-DD-HHmm.run.md`, executes steps with gates, default/inline failure rules, and the 3-step recovery protocol, runs checks, updates state from verified results, closes the run record, cleans disposable `scratch/` files, and offers post-run `inputs/` choices.
- **Output:** Closed run record, updated carry-over state if applicable, deliverables in `outputs/` (or external systems), and a [`plain-speaker`](../personas/plain-speaker.agent.md) summary suggesting `flow-capture` to review run lessons and make future runs smoother, and offering (with permission) to fix any `reference/*.ref.md` drift.

## Model Routing and Delegation

- **Strong model to explore and capture; lighter model to run:** Discovering a process (`explore`), writing a clean procedure (`flow-write`), or distilling a messy session (`flow-capture`) benefits from stronger reasoning so the finished flow passes the **fresh-session test** and runs reliably and cheaply on a lighter model via `flow-run`.
- **If [`delegator`](../personas/delegator.agent.md) is active:** During flow-building, capture, or audit sessions, `delegator` may delegate token-heavy reading, summarization, drafting, or clean-room read-only checks to smaller or midsize subagents while keeping judgment and user Q&A in the main thread. During a `flow-run`, the **main agent** always owns the run record, checkpoints, `gate` confirmations, recovery checks, and every outside or irreversible action; subagents do read-only or draft-only work only.

## Change Boundaries

- `explore` owns `.agents/findings/YYYY-MM-DD-<topic>.md` (or `scratch/<topic>-explore.md` fallback) only; it reads repo files freely for diagnosis, never takes external actions, and never edits flows, rules, ADRs, references, `library/`, `inputs/`, `runs/`, or `outputs/`.
- `manifest-capture` owns durable manifest docs (`reference/`, `rules/`, `adr/`, `findings/`, and deferred coding backlog items); it never edits `library/`, `source/`, `inputs/`, `runs/`, `outputs/`, or `*.flow.md` (handing flow-like content to `flow-capture` or `flow-write`).
- `flow-write` owns `.agents/flows/<flow>.flow.md`, optional `.agents/flows/<flow>/`, related `reference/*.ref.md` refreshes, and `routing.rule.md` rows for new or changed reference docs only (never listing individual flows); it never edits `library/`, `inputs/`, `runs/`, or `outputs/`, and preserves existing `status` and `trigger` in Change mode unless asked.
- `flow-capture` owns `.agents/flows/<flow>.flow.md`, optional `.agents/flows/<flow>/` (graduated parameterized helpers), related `reference/*.ref.md` refreshes, `routing.rule.md` rows for new or changed reference docs only (never listing individual flows), and cleanup of superseded `scratch/` files; it never edits `library/`, `inputs/`, `runs/`, or `outputs/`, and preserves existing `status` and `trigger` in Change mode unless asked.
- `flow-review` is strictly read-only; it never edits files, applies fixes, runs flows, writes to outside systems, stages changes, or creates commits, and checks `runs/<flow>/` only to warn if an active or paused run exists before editing `<flow>.flow.md`.
- `flow-run` owns `runs/<flow>/YYYY-MM-DD-HHmm.run.md`, `runs/<flow>/<state-file>`, deliverables in `outputs/` (and `outputs/review/` when requested), disposable `scratch/` cleanup, and user-chosen `inputs/` post-run handling; it **never edits `<flow>.flow.md` or other `.agents/` files during a run** (offering post-run `reference/*.ref.md` drift fixes only with user permission after closeout).
