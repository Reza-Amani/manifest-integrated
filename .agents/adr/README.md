# Architecture & Policy Decisions (ADRs)

Durable **choices** made in this repository, and **why** they were made: software architecture, layering, constraints, policies, vendors and tools, thresholds, cadence, and data choices.

When the reason for a choice lives only in your head, a chat, or a commit message, it gets lost. Future sessions then reopen settled questions or break limits they did not know about. An ADR keeps the *why*, not just the *what*.

## When to write one

Write an ADR only when **all three** are true:

1. **Hard to reverse.** Changing your mind later has a real cost.
2. **Surprising without context.** A future reader would ask "why did we do it this way?"
3. **A real trade-off.** There were real options, and one was picked for clear reasons.

If one of these is false, the choice does not need an ADR.

## What belongs in an ADR

The choice and the reason for it. For example:

- **Architecture:** "Domain services depend on storage interfaces, never on concrete adapters."
- **Policy:** "Supplier invoices above a set amount need confirmation before payment."
- **Vendor or tool:** "We use service X, not service Y, to send newsletters."
- **Threshold or cadence:** "The reconciliation flow runs weekly, not daily."
- **Data choice.**

Keep the context, the options weighed, the limits, and the consequences. Leave out everything else.

## What does not belong in an ADR

| Content | Put it in |
| --- | --- |
| How a subsystem, external system, account, or connector works; env-var names; command inventories | [`reference/`](../reference/) |
| Setup steps for a new PC or project CLI commands | [`reference/`](../reference/) (`setup.ref.md`, `commands.ref.md`) |
| Repo-wide laws (authority limits, data handling), routing, and canonical terms | [`rules/`](../rules/) (the rule can link back to the ADR that set it) |
| Steps of a repeatable domain procedure | [`flows/`](../flows/) |
| Reusable agent workflows and meta-tools | [`skills/`](../skills/) |
| The result of an investigation or analysis | [`findings/`](../findings/) |
| Future coding ideas and deferred coding work | [`plans/`](../plans/) (`backlog.plan.md`). Do not open a task folder unless the user asks. Flows and operational work do not go in `plans/`. |
| Raw source material (contracts, specs, PDFs) | [`library/`](../../library/), linked from the ADR if needed |
| Secret values, or personal or financial data | Nowhere in `.agents/`. Name credentials by env-var only, and point to data instead of copying it. |
| Change history | Nowhere. Git keeps it. |

## How to write one

- Name the file `NNNN-short-title.adr.md`. Number in order, starting at `0001`.
- Use these sections: **Status**, **Context**, **Decision**, **Consequences**, and optionally **References**.
- Keep it short. Mechanics, procedures, and evidence live in their own folders; link to them.
- Add a line for it in `routing.rule.md` under [`rules/`](../rules/) so agents can find it.

```markdown
# ADR NNNN: Short Title

## Status
Proposed

## Context
What problem or pressure led to this choice. Which options were real.

## Decision
What we chose.

## Consequences
What becomes easier, harder, or required because of this choice.

## References
Links to related rules, references, findings, or docs.
```

## Status values

- **Proposed** — under discussion, not yet binding.
- **Accepted** — in force. Agents and contributors must follow it.
- **Superseded by NNNN** — replaced by a newer ADR.
- **Deprecated** — no longer relevant, kept for history.

## How ADRs work over time

- **ADRs win.** When a reference doc, code, or a flow disagrees with an accepted ADR, the ADR wins and the other file must be fixed. Changing a flow still needs your agreement.
- **No silent edits.** Do not change an accepted ADR silently. Ask before editing it, or write a new ADR and set the old one's status to `Superseded by NNNN`.
- **Small fixes are fine.** Fixing wording or links, or moving out content that does not belong here, is not a change to the decision.
- **Facts stay open to checking.** If evidence shows an ADR is wrong, propose a new ADR that supersedes it rather than ignoring it or editing it quietly.

The format comes from Michael Nygard's essay "Documenting Architecture Decisions".
