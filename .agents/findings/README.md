# Findings

Durable records of **discoveries, analyses, and investigations**: what question was asked (if any), how it was answered, and what the result was. Findings make one-off analysis reproducible and reusable so a future session does not start from scratch. They also preserve useful discoveries that were not the result of a planned investigation.

Examples: why a flow run failed, a performance dig, a root-cause analysis, a mismatch between two data sources, or a vendor comparison before a decision.

> Findings are **not** decisions, **not** mechanics, and **not** run records. A choice goes in [`adr/`](../adr/); how a system or subsystem works goes in [`reference/`](../reference/); what happened in one flow run stays in [`runs/`](../../runs/). A finding records a specific question and its answer at a point in time.

## Naming

Use dated, descriptive Markdown files:

- `YYYY-MM-DD-topic.md`

## What belongs in a finding (all optional)

- **Question:** what was asked and why.
- **Sources and parameters:** which sources (code revision, mailbox, drive, export, system), date range, filters, and query details, enough to **reproduce** the result. Use env-var names for any credential, never secret values.
- **Method:** the steps, query, or script used.
- **Result:** the numbers, outputs, or charts and what they mean.
- **Caveats:** data-quality issues, assumptions, and open questions.

Summarise sensitive data instead of copying it. Point to personal or financial records where they live, and follow the repo's data-handling rule when present.

## What does not belong here

- Decisions → [`adr/`](../adr/)
- System, subsystem, and account mechanics → [`reference/`](../reference/)
- Repeatable domain procedures → [`flows/`](../flows/)
- Multi-session plans and specs → [`plans/`](../plans/)
- `teach-me` learning workspaces → [`learning/`](../learning/)
- The log of a single flow run → [`runs/`](../../runs/)

## Promote durable insights

If a finding leads to a lasting choice, write an ADR in [`adr/`](../adr/) and link back. If it shows how a system or subsystem works, move that into [`reference/`](../reference/). If it shows a flow needs to change, propose the change and link the finding.
