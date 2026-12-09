# Flows

**Repeatable domain procedures the agent can run.** In flow work, flows are the source code and the agent is what runs them.

## Intention

Instead of re-explaining the same operational task in every chat, you can explore a task once with an agent (or describe it in plain language) and turn the winning procedure into a durable flow. Once captured, any fresh session can run that flow reliably, safely, and with a lighter model. Later sessions can update a flow from steps just followed (`flow-capture`) or from a prompt (`flow-write`).

Examples: "process this morning's supplier invoices", "send the weekly status report", "reconcile the bank statement each month".

## How flows are created and run

Flows are operated through the `flow-*` skills (and [`explore`](../skills/explore/SKILL.md) for off-leash discovery) in [`skills/`](../skills/) — see [`../reference/flow-lifecycle.ref.md`](../reference/flow-lifecycle.ref.md) for the full end-to-end lifecycle, composable paths, safety modes, recovery protocol, and change boundaries:

- **`flow-run`** — executes a flow with status checks, in-chat confirmations, verification checks, live resumable run records, and optional carry-over state.
- **`flow-capture`** — creates a flow from the steps followed in the current session, or updates an existing flow with lessons learned (winning steps, parameterized inputs, helpers graduated from [`scratch/`](../../scratch/), system facts placed in [`reference/`](../reference/)).
- **`flow-write`** — creates a flow from a verbal description, or modifies an existing flow from a prompt.
- **`flow-review`** — performs a read-only audit of uncommitted flow changes or a written flow for safety, gates, duplicate-action recovery, authority and ADR compliance, leaked data, and fresh-session executability.
- **`flow-review`** — read-only review of uncommitted flow changes or a specific written flow for safety, gates, duplicate-action recovery, leaked live data or secrets, and fresh-session executability.

Flows stay in `.agents/flows/` and are **not** placed in [`skills/`](../skills/). Running them through `flow-run` keeps the `/` skill menu focused on reusable agent tools and prevents a `draft` or `retired` flow from running by accident.

## Lifecycle

Each flow has a single **`status`** (`draft` → `trial` → `production` → `retired`) that sets how safely `flow-run` executes it: `draft` while authoring (warns and asks permission first), `trial` while practising (confirms every outside or state-changing action, and requires an extra explicit confirmation after showing drafts or dry-run outputs before any irreversible real-world change), `production` once trusted (supervised by default, or autonomous when explicitly permitted), and `retired` when archived.

Human confirmations happen in chat: quick confirmations use a structured prompt, while proposed actions that need time to review stop and report the proposed action so you can continue, revise, or cancel in the next message.

## What a flow holds

- **Metadata** — `status`, `trigger` (`on-demand`, `schedule`, or `event`), and optional `state` (stateless by default).
- **Purpose and manifest sources** — what outcome the flow produces, linking to processed docs in [`reference/`](../reference/) and [`adr/`](../adr/).
- **Inputs and preconditions** — per-run parameters, task data placed in [`inputs/`](../../inputs/) (or a subfolder inside `inputs/`), external sources, quick pre-flight checks, and the exact schedule or event when `trigger` is `schedule` or `event`.
- **Steps and gates** — ordered steps with inline `gate` stops before external or irreversible actions, inline failure rules on risky steps (skip item and log vs stop the run), pitfalls learned during exploration, and **Resume** notes for actions that must not happen twice.
- **Outputs** — where deliverables land (usually [`outputs/`](../../outputs/) or an external system) and how they are named.
- **Checks** — verifiable checks confirming the run succeeded.
- **Optional carry-over state** — only when a run spans multiple days, breaks large volume into chunks, or pauses to resume later. Even when the state data live in an external system, the pointer to them sits in [`runs/`](../../runs/) (`runs/<flow>/`) and is treated the same way.

## Template

Name the file `<flow>.flow.md` using lowercase letters, numbers, and hyphens. Include optional `state` in frontmatter and `## Carry-over State` only when the flow carries state across runs.

```markdown
---
name: <flow>
description: "One-line summary in plain English for discovery and the flow-run picker."
status: draft
trigger: on-demand
---

# <Flow Title>

## Purpose & Manifest Sources

Short summary of the outcome this flow produces.

- Reference: [`../reference/<topic>.ref.md`](../reference/<topic>.ref.md)
- Decisions: [`../adr/NNNN-short-title.adr.md`](../adr/NNNN-short-title.adr.md) _(omit when none apply)_

## Inputs & Preconditions

- **Trigger detail:** _(include only when `trigger` is `schedule` or `event` — state the exact schedule or event)_
- **Parameters:** per-run values provided at invocation (for example, target period or recipient).
- **Task files & external sources:** expected path in `inputs/` (or `inputs/<flow>/`), and outside systems read.
- **Preconditions:** quick pre-flight checks before starting (access, required files present, no conflicting state).

## Steps & Gates

1. **<Step name>.** Exact action, tool or connector, filters, and paths.
   - **On failure:** stop the run and report _(or: skip the item, record it in the run log, and continue)_.
2. **<Step with outside or irreversible action>.** Prepare the draft or payload first.
   - **Gate (`quick confirm` | `stop and review`):** what to show in chat and confirm before acting.
   - **On failure:** stop the run and report _(or: skip the item, record it in the run log, and continue)_.
   - **Resume:** _(only when the action must not happen twice)_ what safe reference identifies the action, where to check it, and what proves it happened or did not happen.
   - **Pitfall:** known edge case or guardrail to watch for.

## Outputs

- Exact file path and naming pattern in `outputs/`, and/or exact external record created or updated.

## Checks

- [ ] Verifiable check confirming expected outputs exist and match inputs.
- [ ] Verifiable check confirming counts, totals, or external updates succeeded without duplicate actions.

## Carry-over State

_Optional — include only when the flow carries state across runs, chunks large volume, or supports pause-and-resume._

- **Location:** `runs/<flow>/<state-file>` (holds the state directly, or a pointer to external state data, treated the same way).
- **Fields read and updated:** exact cursor, processed IDs, or pending items.
```

## Rules

- **One file per flow by default:** `<flow>.flow.md`. Add a companion folder `<flow>/` next to it only when the flow genuinely needs helper scripts, templates, or extra files.
- **Run flows through `flow-run`.** Never place flows in [`skills/`](../skills/) or run them raw without safety checks.
- **Describe recovery only where duplication matters.** For each action that must not happen twice, specify the receipt or external ID and the read-only destination check (including how to match the exact action and tell a pending request from a failed one). If the destination cannot reliably answer, say so. [`flow-run`](../skills/flow-run/SKILL.md#actions-that-must-not-happen-twice) saves the intent before acting and pauses for input only if it cannot resolve the outcome. A **Resume** note is not a new `gate` or a requirement for carry-over state.
- **Do not change a flow during a run.** Log deviations in the run record under [`runs/`](../../runs/) and update the flow afterwards with `flow-capture`.
- **Process `library/` files into `.agents/` first.** Raw SOPs and reference files in [`library/`](../../library/) should be extracted into [`reference/`](../reference/) (or [`adr/`](../adr/)) before a flow uses them, so flows link to processed manifest docs rather than raw source files whenever possible.
- **Keep task data and secrets out of flows.** Per-run files belong in [`inputs/`](../../inputs/) and are never copied into `.agents/`. Never store secret values or live personal/financial data in a flow.
- **Keep `adr/` clean.** Put rules specific to one flow inside the flow itself; only add an ADR in [`adr/`](../adr/) for durable, hard-to-reverse repo-level trade-offs.
- **Discover flows on demand.** Flows live in `.agents/flows/` and are picked up by `flow-run` and the `flow-*` skills; do not list individual flows in `routing.rule.md`.

## What does not belong here

- Records of each run, and optional carry-over state → [`runs/`](../../runs/)
- Short-lived task data for a run → [`inputs/`](../../inputs/)
- Raw lasting source documents and SOPs → [`library/`](../../library/) (extract into [`reference/`](../reference/) first)
- How a system, connector, or account works → [`reference/`](../reference/)
- Repo-wide durable decisions and trade-offs → [`adr/`](../adr/)
- Reusable agent tools (`flow-run`, `flow-capture`, `flow-write`, planning skills, etc.) → [`skills/`](../skills/)
- Disposable temporary work → [`scratch/`](../../scratch/) (graduate reusable flow helpers into `.agents/flows/<flow>/` when capturing a flow)
- A one-time coding change → [`source/`](../../source/), and [`plans/`](../plans/) only when the user asks for a coding plan. Operational work is not filed under `plans/` either; that process comes later.
