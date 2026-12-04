# Source

**Application, library, or tool source code** for coding work in this repository.

## Conventions

- **Ecosystem layout is fine.** Target repos may keep code under `source/` or rename or replace this folder with their language or framework's standard layout (for example `src/`, `cmd/`, `app/`, or `packages/`).
- **Keep coding light.** Record build, test, run, and CLI commands in `.agents/reference/commands.ref.md`, subsystem mechanics in [`.agents/reference/`](../.agents/reference/), and durable architectural decisions in [`.agents/adr/`](../.agents/adr/).
- **Keep planning separate.** Specs, implementation plans, and acceptance criteria live in [`.agents/plans/`](../.agents/plans/), not mixed into source directories.

## What does not belong here

- Repo and manifest helper scripts → [`scripts/`](../scripts/)
- Repeatable operational flows → [`.agents/flows/`](../.agents/flows/)
- Temporary experiments and baselines → [`scratch/`](../scratch/)
- External manuals and raw source docs → [`library/`](../library/)
