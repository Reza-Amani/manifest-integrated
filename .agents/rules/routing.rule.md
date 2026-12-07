# Routing Guide

Single discovery map for the whole repository. Scan the sections below for the row that matches your task, then open only the file it names.

**Context discipline:** Do not bulk-read `.agents/`. Open a file only when the current task touches its domain. For coding work that does not touch the manifest, use this map only when the task needs a specific ADR, reference, skill, or rule. ADRs override reference notes.

## Task → Rules

- Project vocabulary and template terms → [`terms.rule.md`](terms.rule.md)
- Folder layout, naming suffixes, and placement rules (including `library/` vs `inputs/` for files people bring in) → [`manifest-structure.rule.md`](manifest-structure.rule.md)
- What belongs in a rule, and what does not → [`rules/README.md`](README.md)
- _(add domain rules such as `authority.rule.md` and `data-handling.rule.md`, here)_

## Task → ADRs

- How ADRs are recorded, and what belongs in one → [`adr/README.md`](../adr/README.md)
- _(add durable architecture, policy, vendor, and threshold choices under `adr/NNNN-short-title.adr.md`)_

## Task → Reference

- What belongs in a reference doc, and what does not → [`reference/README.md`](../reference/README.md)
- Set up the repo on a new PC, including the `.claude/skills` link → [`reference/setup.ref.md`](../reference/setup.ref.md)
- Spec-driven development (SDD) stages, optional artifacts, and `sdd-*` workflow → [`reference/sdd-flow.ref.md`](../reference/sdd-flow.ref.md)
- _(add `commands.ref.md` and subsystem, system, connector, and lifecycle docs under `reference/*.ref.md`)_

## Task → Flows

- What a flow is, its lifecycle, and the rules for writing one → [`flows/README.md`](../flows/README.md)
- _(list repeatable procedures under `flows/<flow>.flow.md` here)_

## Task → Skills

- What a skill is, how it is discovered, and how it differs from a flow → [`skills/README.md`](../skills/README.md)
- Brainstorm an early idea off-leash with web/scientific research and critical sparring into `<stem>.initial.md` → [`skills/sdd-explore`](../skills/sdd-explore/SKILL.md)
- Run, resume, or test a flow with status checks, gates, and a run record → [`skills/flow-run`](../skills/flow-run/SKILL.md)
- Create a flow from the steps in the current session, or update a flow from a session or run record → [`skills/flow-capture`](../skills/flow-capture/SKILL.md)
- Create a flow from a verbal description, or change an existing flow from a prompt → [`skills/flow-write`](../skills/flow-write/SKILL.md)
- Capture new manifest docs or update existing ones (`reference/`, `rules/`, `adr/`, `findings/`) from `library/`, a prompt, or a session → [`skills/manifest-capture`](../skills/manifest-capture/SKILL.md)
- Re-pitch an unclear reply with brief context, plain language, and file links → [`skills/re-pitch`](../skills/re-pitch/SKILL.md)
- Clean up, deduplicate, or de-bloat the whole manifest → [`skills/sanitise-manifest`](../skills/sanitise-manifest/SKILL.md)
- Review and clean up one ADR → [`skills/sanitise-adr`](../skills/sanitise-adr/SKILL.md)
- Review and clean up one reference doc → [`skills/sanitise-ref`](../skills/sanitise-ref/SKILL.md)
- Create a new private GitHub repo, optionally using this integrated template → [`skills/create-github-repo`](../skills/create-github-repo/SKILL.md)
- Bootstrap or upgrade an integrated manifest in another solo repo using this template → [`skills/template-bootstrap`](../skills/template-bootstrap/SKILL.md)
- Update an existing target repo with recent structural, convention, script, persona, and skill changes from this template (see [`template-sync.md`](../skills/template-update/template-sync.md) for the target sync-policy schema and capability catalog) → [`skills/template-update`](../skills/template-update/SKILL.md)
- _(add more skills under `skills/<skill>/SKILL.md` here)_

## Task → Personas

- `plain-speaker` — short, complete replies in plain English → [`personas/plain-speaker.agent.md`](../personas/plain-speaker.agent.md)
- `manifester` — manifest keeper who writes and fixes manifest docs in plain English → [`personas/manifester.agent.md`](../personas/manifester.agent.md)
- `delegator` — invoked by the user (or automatically by `sdd-auto`) when a heavy model orchestrates an epic, a coding task, or a flow-building session and hands volume work to cheaper subagents → [`personas/delegator.agent.md`](../personas/delegator.agent.md)

## Task → Plans

- Where specs, plans, criteria, and epics go → [`plans/README.md`](../plans/README.md)
- Spec-driven development (SDD) flow and stage rules → [`reference/sdd-flow.ref.md`](../reference/sdd-flow.ref.md)
- Backlog: work not yet in an active plan → [`plans/backlog.plan.md`](../plans/backlog.plan.md)
- _(add active coding epics and plans here)_

## Task → Findings and Learning

- What a finding is and how to write one → [`findings/README.md`](../findings/README.md)
- Records of `teach` skill sessions → [`learning/README.md`](../learning/README.md)
- _(add dated investigations under `findings/YYYY-MM-DD-topic.md` when created)_
