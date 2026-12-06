# Rules

**Project-wide mandates, conventions, vocabulary, and the routing map.** Rules apply across the repository and tell agents where to look and what boundaries to respect.

## Naming and core files

Name rule files `<category>.rule.md`. Typical files in this folder include:

- **`routing.rule.md`** — the single discovery map pointing tasks to the right ADRs, references, flows, skills, personas, plans, and rules.
- **`manifest-structure.rule.md`** — folder purposes, naming patterns, and placement rules for `.agents/` and top-level folders.
- **`terms.rule.md`** — canonical project vocabulary used consistently across code, docs, and agent output.
- **`template-sync.rule.md`** (in target repos) — tracks the last synced template commit, exempted capabilities/paths, and protected local customizations.
- **Domain rules (per repo, as needed)** — such as `authority.rule.md` (what the agent may do alone vs with approval) or `data-handling.rule.md` (what may be committed vs redacted or pointed to).

## Rules for rules

- **Keep rules concise and binding.** Explain *what must be followed* here; link to [`adr/`](../adr/) for the *why* and to [`reference/`](../reference/) for mechanics.
- **Avoid duplicating target files.** Routing entries should point to a document by path and trigger condition rather than copying its contents.

## What does not belong here

- One-off decision records and trade-off rationale → [`adr/`](../adr/)
- System mechanics, setup, and command lists → [`reference/`](../reference/)
- Step-by-step reusable workflows → [`skills/`](../skills/)
- Repeatable domain procedures → [`flows/`](../flows/)
- Role-specific instructions → [`personas/`](../personas/)
