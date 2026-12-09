# Reference

**How things actually work right now**, written for agents and humans: codebase subsystems, external systems, data sources, accounts, connectors, people, commands, and machine setup. Check [`routing.rule.md`](../rules/routing.rule.md) and read relevant `*.ref.md` files first whenever a session touches their topic — use them alongside the codebase rather than bypassing them and re-deriving mechanics from raw code alone.

## What belongs here

- **Environment setup** — `setup.ref.md` for setting up the repository and tools on a new PC (absorbs the old `guides/setup.md`).
- **Commands** — `commands.ref.md` (when needed) for build, test, run, maintenance, and project CLI commands (absorbs the old `guides/commands.md`).
- **Codebase subsystems** — wiring, pipelines, data flows, inventories, and rollout caveats (`<subsystem>.ref.md`).
- **External systems and sources** — mailboxes, drives, SaaS tools, APIs, and connectors: what they are, how to reach them, and whether access is read or write.
- **Credentials** — env-var names only and how to obtain them, never secret values.
- **Accounts and people** — which account is used for what, and who to contact.
- **Lifecycle references** — how plans, flows, and runs move from one stage to the next.
- **Facts extracted from [`library/`](../../library/)** — the agent-ready working copy of facts from raw source files, with a link back to the original.
- **Legacy behaviour** — `legacy-docs/<legacy-repo>/<topic>.md`: self-contained findings on how a legacy codebase behaves, written by the [`study-legacy`](../skills/study-legacy/SKILL.md) skill. They describe the legacy code only and never name its files or symbols; they are not this repo's intended behaviour and are not listed one by one in routing.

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

A reference describes how things are now, and agents can only rely on references when they stay continuously up to date. Proactively update affected `*.ref.md` files during implementation, debugging, wrap-up, or manifest capture whenever code, commands, subsystems, interfaces, caveats, or external systems change — or whenever inspecting code reveals a stale or missing mechanic that matters to future sessions. When a lasting new subsystem, integration, or command surface has no owner yet, create a focused `<topic>.ref.md` and add it to [`routing.rule.md`](../rules/routing.rule.md) (prefer updating an existing owner over splitting a topic).

If a reference disagrees with an accepted ADR in [`adr/`](../adr/), the ADR wins and the reference must be fixed. If code or runtime evidence shows a reference has drifted, verify against current code and update the reference (or flag the gap to the user if code diverged from an accepted ADR).
