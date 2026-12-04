# Reference

**How things actually work right now**, written for agents and humans: codebase subsystems, external systems, data sources, accounts, connectors, people, commands, and machine setup. Agents read these files to understand mechanics before acting.

## What belongs here

- **Environment setup** — `setup.ref.md` for setting up the repository and tools on a new PC (absorbs the old `guides/setup.md`).
- **Commands** — `commands.ref.md` (when needed) for build, test, run, maintenance, and project CLI commands (absorbs the old `guides/commands.md`).
- **Codebase subsystems** — wiring, pipelines, data flows, inventories, and rollout caveats (`<subsystem>.ref.md`).
- **External systems and sources** — mailboxes, drives, SaaS tools, APIs, and connectors: what they are, how to reach them, and whether access is read or write.
- **Credentials** — env-var names only and how to obtain them, never secret values.
- **Accounts and people** — which account is used for what, and who to contact.
- **Lifecycle references** — how plans, flows, and runs move from one stage to the next.
- **Facts extracted from [`library/`](../../library/)** — the agent-ready working copy of facts from raw source files, with a link back to the original.

Name files `<topic>.ref.md` (for example `setup.ref.md`, `commands.ref.md`, `mailbox.ref.md`, or `billing-pipeline.ref.md`). Add a line for each file in `routing.rule.md` under [`rules/`](../rules/).

## What does not belong here

| Content | Put it in |
| --- | --- |
| A durable choice and the reason for it | [`adr/`](../adr/) |
| Steps of a repeatable domain procedure | [`flows/`](../flows/) (unless explicitly kept as a non-automated reference routine) |
| The result of an investigation or analysis | [`findings/`](../findings/) |
| Original raw source files | [`library/`](../../library/) |
| Secret values, or personal or financial data | Nowhere in `.agents/` |

## Keep it true

A reference describes how things are now. When code, commands, or an external system changes, update the reference in the same change. If a reference disagrees with an accepted ADR in [`adr/`](../adr/), the ADR wins and the reference must be fixed.
