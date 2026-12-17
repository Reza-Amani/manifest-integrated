# Flows

**Repeatable domain procedures the agent can run.** In flow work, flows are the source code and the agent runs them.

## Intention

Instead of re-explaining the same operational task in every chat, explore it once (or describe it in plain English) and save the working procedure as a flow. Any fresh session can then run it safely and reliably, even with a lighter model.

Examples: "process this morning's supplier invoices", "send the weekly status report", "reconcile the bank statement each month".

## How flows are created and run

Flows are operated through the `flow-*` skills (and [`explore`](../skills/explore/SKILL.md) for off-leash discovery) in [`skills/`](../skills/). See [`flow-lifecycle.ref.md`](../reference/flow-lifecycle.ref.md) for the full lifecycle, safety modes, recovery model, and change boundaries:

- **`flow-run`** — runs a flow with status checks, in-chat confirmations, verification checks, live resumable run records, and optional carry-over state.
- **`flow-capture`** — creates a flow from steps just run in a session, or refines an existing flow after a run by reviewing pitfalls, misunderstandings, and smoothness improvements with the user (including graduating helpers from [`scratch/`](../../scratch/)).
- **`flow-write`** — creates a flow from a verbal description, or updates an existing flow from a prompt.
- **`flow-review`** — read-only audit of a written flow (and its git diff, if modified) for safety, logic and business correctness, recovery, leaked data, readability, and fresh-session executability.

Flows stay in `.agents/flows/` and are **not** placed in [`skills/`](../skills/). Running them through `flow-run` keeps the `/` skill menu focused on reusable agent tools and protects `draft`, `trial`, and `retired` flows with status checks.

## Lifecycle

Each flow declares one **`status`** (`draft` → `trial` → `production` → `retired`) that controls how `flow-run` runs it: `draft`, `trial`, and `retired` start **supervised**; `production` starts **autonomous** by default (and the user can switch modes at invocation or in-session). See [`flow-lifecycle.ref.md`](../reference/flow-lifecycle.ref.md#status-lifecycle-execution-modes-and-gates) for the full mode and gate rules.

## Template

Name the file `<flow>.flow.md` using lowercase letters, numbers, and hyphens. Keep all six `##` headings below so every flow has the same scannable layout, and **leave any section that is not genuinely needed completely blank** (nothing underneath). Add `state: runs/<flow>/<state-file>` in frontmatter only when the flow carries state across runs (omit it when stateless). Omit any template sub-bullet that does not apply.

```markdown
---
name: <flow>
description: "One-line plain-English summary for the flow-run picker."
status: draft
trigger: on-demand
---

# <Flow Title>

## Purpose & Manifest Sources

- One-line summary of the outcome this flow produces.
- Reference: [`../reference/<topic>.ref.md`](../reference/<topic>.ref.md)
- Decisions: [`../adr/NNNN-short-title.adr.md`](../adr/NNNN-short-title.adr.md)
- Helpers: [`<flow>/<helper>`](<flow>/<helper>)

## Inputs & Preconditions

- **Trigger detail:** exact schedule or event _(only when `trigger` is `schedule` or `event`)_.
- **Parameters:** per-run values provided when starting the run.
- **Inputs & sources:** path in `inputs/` (or `inputs/<flow>/`), and outside systems read.
- **Preconditions:** flow-specific pre-flight checks before step 1.

## Steps & Gates

1. **<Step name>**
   - Short action bullets: exact tool or connector, filter, command, or path.
2. **<Step with outside or irreversible action>**
   - Prepare the draft or payload first.
   - **Gate (`quick confirm` | `stop and review`):** what to show and confirm in chat.
   - **Resume:** _(only if repeating this action would cause a duplicate)_ safe reference, where to check read-only, and what proves done vs not done.
   - **On failure:** _(only when different from `flow-run`'s default "stop and report")_ e.g. skip the item, log it, and continue.
   - **Pitfall:** _(only for a known flow-specific edge case)_.

## Outputs

- Exact file path and naming pattern in `outputs/`, and/or exact external record created or updated.

## Checks

- [ ] Verifiable check proving expected outputs, counts, or updates succeeded.

## Carry-over State

- **Location:** `runs/<flow>/<state-file>` (or a pointer file to external state).
- **Fields:** exact cursor, processed IDs, or pending items read and updated.
```

## Rules

- **Write for easy human review.** Use short bullet points, plain English, and common words. Avoid jargon, filler, and long sentences.
- **Keep only what is unique to this flow.** Do not repeat repo-wide rules (`authority.rule.md`, `data-handling.rule.md`, ADRs), `flow-run` runtime rules (status modes, saving intents before acting, not editing flows during a run, default "stop and report" on unexpected failure), or system setup already in [`reference/`](../reference/). Link only to flow-specific `reference/`, `adr/`, or helper files.
- **Leave unused sections empty.** Keep all six `##` headings from the template, and leave any section that is not genuinely required completely blank. Never invent filler, fake preconditions, redundant `On failure: stop and report` bullets, or artificial checks just to fill space. Omit any optional sub-bullet (`Trigger detail`, `Parameters`, `Gate`, `Resume`, `On failure`, `Pitfall`) that does not apply.
- **Pass the fresh-session test.** Keep steps brief yet concrete enough (exact tool or connector, filters, commands, paths, helper paths) that a lighter model in a new chat can run the flow via `flow-run` without guessing.
- **One file per flow by default:** `<flow>.flow.md`. Add a companion folder `<flow>/` next to it only when the flow genuinely needs helper scripts, templates, or queries.
- **Run flows through `flow-run`.** Never place flows in [`skills/`](../skills/) or run them raw without safety checks. If the user wants to promote a flow to a standalone skill, they do that themselves.
- **Add `Resume` notes only where duplication matters.** For actions that must not happen twice, name the safe reference or external ID, where to check read-only in the destination, and how to tell done, pending, and not done apart (or say if the destination cannot reliably answer). Do not copy [`flow-run`'s recovery steps](../skills/flow-run/SKILL.md#actions-that-must-not-happen-twice) into the flow.
- **Do not change a flow during a run.** Log deviations in [`runs/`](../../runs/) and update the flow afterwards with `flow-capture` or `flow-write`.
- **Process `library/` files into `.agents/` first.** Extract reusable facts from raw [`library/`](../../library/) SOPs and manuals into [`reference/`](../reference/) (or [`adr/`](../adr/)) so flows link to processed manifest docs whenever available.
- **Keep task data and secrets out of flows.** Per-run files stay in [`inputs/`](../../inputs/) and are never copied into `.agents/`. Never store secret values (record env-var names only) or live personal/financial data in a flow or helper.
- **Keep `adr/` clean.** Put rules specific to one flow inside the flow itself; only add an ADR in [`adr/`](../adr/) for durable, hard-to-reverse repo-level trade-offs.
- **Discover flows on demand.** Flows live in `.agents/flows/` and are picked up by `flow-run` and the `flow-*` skills; do not list individual flows in [`routing.rule.md`](../rules/routing.rule.md).

## What does not belong here

- Records of each run, and optional carry-over state → [`runs/`](../../runs/)
- Short-lived task data for a run → [`inputs/`](../../inputs/)
- Raw lasting source documents and SOPs → [`library/`](../../library/) (extract into [`reference/`](../reference/) first)
- How a system, connector, or account works → [`reference/`](../reference/)
- Repo-wide durable decisions and trade-offs → [`adr/`](../adr/)
- Reusable agent tools (`flow-run`, `flow-capture`, `flow-write`, `flow-review`, etc.) → [`skills/`](../skills/)
- Disposable temporary work → [`scratch/`](../../scratch/) (graduate reusable flow helpers into `.agents/flows/<flow>/` when capturing a flow)
- Coding work and plans → [`source/`](../../source/) and [`plans/`](../plans/) (never put flows or operational work in `plans/`).
