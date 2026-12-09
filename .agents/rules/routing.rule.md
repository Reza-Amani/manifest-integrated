# Routing Guide

Single discovery map for the whole repository. Scan the sections below for rows matching your task or topic, then open the relevant files they name.

**Context discipline:** Open every relevant file in `.agents/` when the current task touches its domain or relates to the topic the manifest file refers to. Read matching `reference/*.ref.md` files before diving into code; it gives you a hig-level view and may save you from having to infer mechanics solely from source files. Do not bulk-read unrelated folders. 

## Task → Rules

- Project vocabulary and template terms → [`terms.rule.md`](terms.rule.md)
- Folder layout, naming suffixes, and placement rules (including `library/` vs `inputs/` for files people bring in) → [`manifest-structure.rule.md`](manifest-structure.rule.md)
- What belongs in a rule, and what does not → [`rules/README.md`](README.md)
- _(add domain rules such as_ `authority.rule.md` _and_ `data-handling.rule.md`_, here)_

## Task → ADRs

- How ADRs are recorded, and what belongs in one → [`adr/README.md`](../adr/README.md)
- _(add durable architecture, policy, vendor, and threshold choices under_ `adr/NNNN-short-title.adr.md`_)_

## Task → Reference

Read any `*.ref.md` row whose topic relates to the current session before exploring code on your own, and proactively update it when the underlying mechanics change.

- What belongs in a reference doc, and what does not → [`reference/README.md`](../reference/README.md)
- Set up the repo on a new PC, including the `.claude/skills` link → [`reference/setup.ref.md`](../reference/setup.ref.md)
- Spec-driven development (SDD) stages, optional artifacts, and `sdd-*` workflow → [`reference/sdd-lifecycle.ref.md`](../reference/sdd-lifecycle.ref.md)
- Flow lifecycle, authoring, execution, recovery, and `flow-*` / `explore` workflow → [`reference/flow-lifecycle.ref.md`](../reference/flow-lifecycle.ref.md)
- _(add_ `commands.ref.md` _and subsystem, system, connector, and lifecycle docs under_ `reference/*.ref.md`_)_

## Task → Flows

- What a flow is, its lifecycle, and the rules for writing one → [`flows/README.md`](../flows/README.md)
- Flow lifecycle, authoring, execution, and safety rules → [`reference/flow-lifecycle.ref.md`](../reference/flow-lifecycle.ref.md)
- _(list repeatable procedures under_ `flows/<flow>.flow.md` _here)_

## Task → Skills

- What a skill is, how it is discovered, and how it differs from a flow → [`skills/README.md`](../skills/README.md)
- Brainstorm a coding idea, refactoring direction, or flaw repair off-leash with codebase reconnaissance, web/scientific research, and critical sparring into `<stem>.initial.md` → [`skills/sdd-explore`](../skills/sdd-explore/SKILL.md)
- Grill a large coding task or `<epic>.initial.md` into a high-level phased roadmap (`<epic>.master.md`) → [`skills/sdd-epic`](../skills/sdd-epic/SKILL.md)
- Grill a task, `<stem>.initial.md`, or epic phase into a plain-language behavioral spec (`<stem>.spec.md`) → [`skills/sdd-spec`](../skills/sdd-spec/SKILL.md)
- Turn a spec, verbal prompt, or single epic phase into a Cursor Plan Mode implementation plan (`<stem>.planning.md`) → [`skills/sdd-plan`](../skills/sdd-plan/SKILL.md)
- Turn a plan, spec, verbal prompt, or single epic phase into acceptance criteria (`<stem>.criteria.md`) and pre-implementation red tests → [`skills/sdd-criteria`](../skills/sdd-criteria/SKILL.md)
- Build and verify a planned coding task or single epic phase from `<stem>.planning.md`, `<stem>.criteria.md`, and/or `<stem>.spec.md` → [`skills/sdd-implement`](../skills/sdd-implement/SKILL.md)
- Close out a completed coding task, epic phase, or epic: update `reference/*.ref.md` and affected flows, tick checkboxes, clean `scratch/`, and archive → [`skills/sdd-wrapup`](../skills/sdd-wrapup/SKILL.md)
- Orchestrate one coding task or single epic phase end to end (inline grilling, user-selected optional stages, `delegator` subagents, `<stem>.auto.md` checkpoint, wrap-up) → [`skills/sdd-auto`](../skills/sdd-auto/SKILL.md)
- Brainstorm an operational idea, new flow concept, existing-flow rethink, or tool comparison off-leash into `findings/YYYY-MM-DD-<topic>.md` (exploration on flows and general ideas) → [`skills/explore`](../skills/explore/SKILL.md)
- Diagnose and fix a specific bug or performance regression using runtime evidence → [`skills/debug-agent`](../skills/debug-agent/SKILL.md)
- Review staged, unstaged, and untracked changes without editing files → [`skills/review-changes`](../skills/review-changes/SKILL.md)
- Check whether the current branch is ready for a GitHub PR against a target branch (deterministic checks plus naming, ADR, reference, and architecture warnings, read-only) → [`skills/pr-ready`](../skills/pr-ready/SKILL.md)
- Create a new GitHub draft PR (splitting unrelated purposes into separate branches/PRs when warranted) or edit an existing PR's title and description → [`skills/pr-create`](../skills/pr-create/SKILL.md)
- Review someone else's GitHub PR in chat for architecture, bugs, single-source-of-truth violations, and duplication without posting to GitHub → [`skills/pr-review`](../skills/pr-review/SKILL.md)
- Run, resume, or test a flow with status checks, gates, and a run record → [`skills/flow-run`](../skills/flow-run/SKILL.md)
- Create a flow from the steps in the current session, or update a flow from a session or run record → [`skills/flow-capture`](../skills/flow-capture/SKILL.md)
- Create a flow from a verbal description, or change an existing flow from a prompt → [`skills/flow-write`](../skills/flow-write/SKILL.md)
- Review uncommitted flow changes or audit a written flow for safety, gates, recovery, leaked data, and executability without editing files → [`skills/flow-review`](../skills/flow-review/SKILL.md)
- Capture new manifest docs or update existing ones (`reference/`, `rules/`, `adr/`, `findings/`) from `library/`, a prompt, or a session → [`skills/manifest-capture`](../skills/manifest-capture/SKILL.md)
- Re-pitch an unclear reply with brief context, plain language, and file links → [`skills/re-pitch`](../skills/re-pitch/SKILL.md)
- Clean up, deduplicate, or de-bloat the whole manifest → [`skills/sanitise-manifest`](../skills/sanitise-manifest/SKILL.md)
- Review and clean up one ADR → [`skills/sanitise-adr`](../skills/sanitise-adr/SKILL.md)
- Review and clean up one reference doc → [`skills/sanitise-ref`](../skills/sanitise-ref/SKILL.md)
- Audit and autonomously fix all coding reference docs (`reference/*.ref.md`) one by one against the codebase and manifest using `delegator` subagents (coding projects only; never edits code, ADRs, or flows) → [`skills/sanitise-code-refs`](../skills/sanitise-code-refs/SKILL.md)
- Create a new private GitHub repo, optionally using this integrated template → [`skills/create-github-repo`](../skills/create-github-repo/SKILL.md)
- Bootstrap or upgrade an integrated manifest in another solo repo using this template (see [`coding-migration.md`](../skills/template-bootstrap/coding-migration.md) when migrating a coding-template target) → [`skills/template-bootstrap`](../skills/template-bootstrap/SKILL.md)
- Update an existing target repo with recent structural, convention, script, persona, and skill changes from this template (see [`template-sync.md`](../skills/template-update/template-sync.md) for the target sync-policy schema and capability catalog) → [`skills/template-update`](../skills/template-update/SKILL.md)
- _(add more skills under_ `skills/<skill>/SKILL.md` _here)_

## Task → Personas

- `plain-speaker` — short, complete replies in plain English → [`personas/plain-speaker.agent.md`](../personas/plain-speaker.agent.md)
- `manifester` — manifest keeper who writes and fixes manifest docs in plain English → [`personas/manifester.agent.md`](../personas/manifester.agent.md)
- `reviewer` — read-only code review for correctness, safety, and ADR compliance → [`personas/reviewer.agent.md`](../personas/reviewer.agent.md)
- `delegator` — invoked by the user (or automatically by `sdd-auto` and `sanitise-code-refs`) when a heavy model orchestrates an epic, a coding task, a code-ref audit, or a flow-building session and hands volume work to cheaper subagents → [`personas/delegator.agent.md`](../personas/delegator.agent.md)

## Task → Plans

- Where specs, plans, criteria, and epics go → [`plans/README.md`](../plans/README.md)
- Spec-driven development (SDD) flow and stage rules → [`reference/sdd-lifecycle.ref.md`](../reference/sdd-lifecycle.ref.md)
- Backlog: work not yet in an active plan → [`plans/backlog.plan.md`](../plans/backlog.plan.md)
- _(add active coding epics and plans here)_

## Task → Findings and Learning

- What a finding is and how to write one → [`findings/README.md`](../findings/README.md)
- Records of `teach` skill sessions → [`learning/README.md`](../learning/README.md)
- _(add dated investigations under_ `findings/YYYY-MM-DD-topic.md` _when created)_
