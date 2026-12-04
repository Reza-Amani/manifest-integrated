# Scratch

**Temporary working files** used while exploring, implementing a plan, working on a task or epic, or trialing a flow. Everything here except this README is gitignored.

Examples: temporary backups, baselines, comparison outputs, quick throwaway scripts, or working copies of files from [`inputs/`](../inputs/).

## Rules

- **Disposable by default.** Remove temporary files when the task, plan, or run closes unless you explicitly ask to keep them.
- **Isolate plan ephemerals.** When implementing a detailed plan, group temporary files under `scratch/<plan-stem>/` so cleanup stays scoped to that plan.
- **Graduate anything reusable.** If a scratch script or template turns out to be useful beyond one session, move it to [`scripts/`](../scripts/), [`source/`](../source/), or a flow's companion folder in [`.agents/flows/`](../.agents/flows/).
- **Never store durable work here.** Decisions, deliverables, findings, and reference facts do not belong in `scratch/`.

## What does not belong here

- Short-lived input files as handed over → [`inputs/`](../inputs/)
- Lasting source documents → [`library/`](../library/)
- Finished deliverables → [`outputs/`](../outputs/)
- Flow run records → [`runs/`](../runs/)
- Durable plans, findings, or decisions → [`.agents/`](../.agents/)
- Secret values (passwords, keys, tokens) → nowhere in the repo
