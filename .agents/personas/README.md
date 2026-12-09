# Personas

**Role-specific agent instructions** that focus an agent on a particular job, perspective, tone, or set of constraints without duplicating project-wide rules.

Examples: a strict code reviewer, a plain-language explainer, a manifest maintainer, or a delegator that coordinates sub-tasks.

## Format and naming

- Name each file `<role>.agent.md` using lowercase letters and hyphens (for example `reviewer.agent.md` or `plain-speaker.agent.md`).
- Include YAML frontmatter with `name` and `description` so tools and routing tables can identify the persona:

```yaml
---
name: <role>
description: "One-line summary of when and how to use this persona."
---
```

- Personas are invoked explicitly rather than listed individually in `routing.rule.md`.

## What belongs here

- Role focus, priorities, communication style, and decision boundaries for that persona.
- Links to the rules, skills, references, or ADRs the role relies on.

## What does not belong here

- Project-wide mandates, vocabulary, or placement rules → [`rules/`](../rules/)
- Step-by-step reusable workflows → [`skills/`](../skills/)
- Repeatable domain procedures → [`flows/`](../flows/)
- Durable repo choices → [`adr/`](../adr/)
