# Skills

**Reusable agent workflows and meta-tools** that operate this repository and its manifest, such as planning skills, manifest hygiene skills, and the `flow-*` skills (`flow-run`, `flow-capture`, `flow-write`, `flow-review`).

## Discovery

`.agents/skills/` is the **native skill directory**. Tools that scan `.agents/skills/<skill-name>/SKILL.md` discover skills directly here with no shim. For Claude Code, `.claude/skills` (gitignored) points to `.agents/skills` via a single symlink or junction maintained by a script in [`scripts/`](../../scripts/).

## Format and naming

- Give each skill its own folder: `<skill-name>/SKILL.md`, using lowercase letters, numbers, and hyphens.
- Keep optional helper scripts, templates, or extra references inside `<skill-name>/`.
- Include YAML frontmatter in `SKILL.md` with `name` and `description`:

```yaml
---
name: <skill-name>
description: "One-line summary of what the skill does and when to use it."
---
```

- Rely on native auto-discovery via YAML frontmatter; do not list individual skills in `routing.rule.md`.

## Skills vs flows

- A **skill** lives here and teaches the agent how to operate the repo or run a reusable workflow (coding workflow, manifest maintenance, running or capturing flows).
- A **flow** lives in [`flows/`](../flows/) and defines a specific domain procedure executed through `flow-run`. Do not place flows in `skills/`.

## What does not belong here

- Repeatable domain procedures → [`flows/`](../flows/)
- Role-specific agent focus → [`personas/`](../personas/)
- Repo-wide rules and routing → [`rules/`](../rules/)
- Standalone repo or manifest maintenance scripts → [`scripts/`](../../scripts/)
