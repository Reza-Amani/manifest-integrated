# Routing Guide

Single discovery map for the repository. Use this file to decide which rules, ADRs, and reference docs to load for the current session.

## Loading Protocol

1. **Always read** every file listed under **Rules → Always read** at the start of every session.
2. **Selectively read** every matching file under **Rules → Read when triggered**, **Task → ADRs**, and **Task → Reference** before planning or editing. Read relevant `reference/*.ref.md` files before diving into code alone; they give a high-level view and save you from inferring mechanics solely from source files.
3. **Re-check on scope expansion:** if a task grows into a new area mid-session, re-scan this file and open the newly relevant rules, ADRs, and references.
4. **Do not bulk-read** unrelated folders or un-triggered files.

## Task → Rules

### Always read (every session)

Keep this list tiny (1–3 short, universal guardrail files such as `global.rule.md`, `authority.rule.md`, or `data-handling.rule.md`).

- Canonical project vocabulary and template terms → [`terms.rule.md`](terms.rule.md)
- _(add short repo-wide guardrail rules such as_ `global.rule.md`_,_ `authority.rule.md`_, or_ `data-handling.rule.md` _here)_

### Read when triggered

Open a rule below only when the current task matches its trigger.

- Adding, moving, renaming, or reorganizing files or editing `.agents/` (including `library/` vs `inputs/`) → [`manifest-structure.rule.md`](manifest-structure.rule.md)
- Authoring, editing, or reviewing a rule file → [`rules/README.md`](README.md)
- _(add scoped domain or language rules with concrete triggers here, e.g. "Planning, writing criteria, implementing, debugging, or reviewing code or tests →_ `testing.rule.md`_" or "Editing_ `.c`_/_`.h` _files →_ `c-code.rule.md`_")_

## Task → ADRs

Open an ADR when the current task touches its area. Format each row with **the trigger and the one-line decision** (`<trigger> (<decision gist>) → path`) so every active constraint is visible at a glance without loading full ADR text until needed.

- Authoring, updating, or superseding an ADR → [`adr/README.md`](../adr/README.md)
- _(add durable architecture, policy, vendor, and threshold choices under_ `adr/NNNN-short-title.adr.md` _here, e.g. "Changing persistence or schemas (SQLite + WAL, no ORM) →_ `adr/0001-storage.adr.md`_")_

## Task → Reference

Read any `*.ref.md` row whose topic relates to the current session before exploring code on your own, and proactively update it when the underlying mechanics change.

- Authoring or reviewing a reference doc → [`reference/README.md`](../reference/README.md)
- Setting up the repo on a new PC, including the `.claude/skills` link → [`reference/setup.ref.md`](../reference/setup.ref.md)
- Spec-driven development (SDD) stages, optional artifacts, and `sdd-*` workflow → [`reference/sdd-lifecycle.ref.md`](../reference/sdd-lifecycle.ref.md)
- Authoring, revising, or reviewing a project's `.agents/rules/testing.rule.md` testing policy (strong model + human guide and worked example) → [`reference/testing-rule-guide.ref.md`](../reference/testing-rule-guide.ref.md)
- Flow lifecycle, authoring, execution, recovery, and `flow-*` / `explore` workflow → [`reference/flow-lifecycle.ref.md`](../reference/flow-lifecycle.ref.md)
- How a legacy codebase behaved around a topic (legacy behaviour only, not this repo's intended behaviour; written by the `study-legacy` skill) → `reference/legacy-docs/<legacy-repo>/<topic>.md`, when present
- _(add other technical reference docs like_ `commands.ref.md` _and subsystem, system, connector, and lifecycle docs under_ `reference/*.ref.md` _here. Any new document needs a trigger context here)_

## Other Manifest Areas (Not Individually Listed)

The folders below are discovered on demand or by tooling rather than listed file-by-file here.

- **Flows** (`.agents/flows/<flow>.flow.md`) — repeatable domain procedures, loaded only when invoked via `flow-run` or authored/edited/reviewed via the `flow-`* skills. See [`flows/README.md`](../flows/README.md) and [`reference/flow-lifecycle.ref.md`](../reference/flow-lifecycle.ref.md).
- **Skills** (`.agents/skills/<skill>/SKILL.md`) — reusable agent workflows, auto-discovered by the agent harness from each skill's YAML frontmatter (`name` and `description`) and loaded only when invoked or triggered. See [`skills/README.md`](../skills/README.md).
- **Personas** (`.agents/personas/<role>.agent.md`) — role-specific instructions, loaded only when explicitly invoked by the user or a skill. See [`personas/README.md`](../personas/README.md).
- **Plans** (`.agents/plans/`) — coding-only specs, plans, criteria, and epics (created in task folders on user request, not listed individually here). See [`plans/README.md`](../plans/README.md), [`reference/sdd-lifecycle.ref.md`](../reference/sdd-lifecycle.ref.md), and [`plans/backlog.plan.md`](../plans/backlog.plan.md).
- **Findings and Learning** (`.agents/findings/`, `.agents/learning/`) — dated point-in-time investigations, and one workspace per topic written by the [`teach-me`](../skills/teach-me/SKILL.md) skill (started only by the user with `/teach-me <topic>`), browsed on demand rather than listed here. See [`findings/README.md`](../findings/README.md) and [`learning/README.md`](../learning/README.md).
