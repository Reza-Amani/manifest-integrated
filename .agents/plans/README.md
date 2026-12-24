# Plans

**Coding plans, specs, roadmaps, and the backlog.** This folder is for coding work only. Flows and operational work do not go here; flows get their own process later. Use it to track coding work that spans sessions so you and agents can pick up cleanly where the last session stopped.

## What lives here

A quick coding task that needs no exploration, spec, plan, or criteria file creates nothing in `plans/`.

When any initial exploration (`*.initial.md`), spec, plan, or criteria file is created, that planned task gets its own dash-case folder under `plans/`. Never leave those files loose in `plans/`. Only [`backlog.plan.md`](backlog.plan.md) and `archive/` sit directly in `plans/`.

Only the user can ask an agent to create a task and its folder. Agents do not create tasks or `plans/<task>/` folders on their own.

```text
plans/
├── backlog.plan.md
├── <task>/              # small or midsize task
├── <epic>/              # epic or large task
└── archive/             # completed work (on demand)
```

### Planned tasks (`plans/<task>/`)

For single-feature or day-scale coding tasks. All pre-implementation files are optional; you choose which stages to run (or let `sdd-auto` recommend them). Creating any of these files makes the work a planned task, so its files go in `plans/<task>/` — see [`../reference/sdd-lifecycle.ref.md`](../reference/sdd-lifecycle.ref.md) for full stage and input rules:

- `<task>.initial.md` — pre-spec coding exploration notes, observed codebase reality/flaws, highlighted ideas, ruled-out options, and technical/scientific findings (from [`sdd-explore`](../skills/sdd-explore/SKILL.md)), before a clear spec or epic exists.
- `<task>.spec.md` — intended behavior and scenarios in plain language (from [`sdd-spec`](../skills/sdd-spec/SKILL.md)). When skipped, `sdd-plan` or `sdd-criteria` embeds a brief `## Spec` section instead.
- `<task>.planning.md` — detailed implementation plan (from [`sdd-plan`](../skills/sdd-plan/SKILL.md)).
- `<task>.criteria.md` — behavioral and narrative criteria plus the highest-value verification checks per `.agents/rules/testing.rule.md` (integration/HIL/on-device procedures, targeted pure-core red tests only where justified, or zero new automated tests; from [`sdd-criteria`](../skills/sdd-criteria/SKILL.md)).
- `<task>.auto.md` — orchestration checkpoint when run end to end through [`sdd-auto`](../skills/sdd-auto/SKILL.md). For a small task run through [`code-auto`](../skills/code-auto/SKILL.md), it is the only file in the folder and holds the task's spec, optional plan and review, and run log.

When to add each stage:

- **Explore (`sdd-explore`):** when a feature idea is still rough, or when brainstorming refactoring directions, flaw repairs, or technical/scientific trade-offs with codebase reconnaissance and candid sparring before committing to a spec or epic.
- **Spec (`sdd-spec`):** when requirements are ambiguous or edge cases are not thought through yet. Grilling surfaces the gaps.
- **Plan (`sdd-plan`):** when architecture is non-trivial, boundaries are tricky, or change volume is large enough that a separate session or smaller model benefits from a file-by-file blueprint.
- **Criteria (`sdd-criteria`):** when the feature is risk-sensitive or benefits from an explicit verification contract (integration/simulator/HIL/on-device checks or targeted tests per `.agents/rules/testing.rule.md`) before coding.

### Epics and large tasks (`plans/<epic>/`)

For multi-day coding tasks that need to be broken down into independent phases:

- `<epic>.initial.md` — starting intent and pre-epic discovery notes (carried over from `sdd-explore` or written by the user, or captured from the user's starting prompt by `sdd-epic`).
- `<epic>.master.md` — high-level roadmap with architecture and independently plannable numbered phases (such as `01-<phase-slug>`), produced by [`sdd-epic`](../skills/sdd-epic/SKILL.md).
- `<01-phase-slug>.spec.md`, `<01-phase-slug>.planning.md`, `<01-phase-slug>.criteria.md`, `<01-phase-slug>.auto.md` — optional per-phase artifacts following the same flexible SDD stages (plus optional `<01-phase-slug>.initial.md` if a phase is explored separately).

### Backlog and daily continuity

- [`backlog.plan.md`](backlog.plan.md) — a plain checkbox list of coding work that is not in an active plan yet. Check an item when it is done. ADRs in [`adr/`](../adr/) remain authoritative if an item conflicts with a decision. Do not list flows or operational work here.
- [`tomorrow.txt`](../../tomorrow.txt) at the repo root — a short, human-recorded note of what needs to be done tomorrow morning. It is gitignored. Keep it quick and informal; move anything durable into `backlog.plan.md` or a plan file.

### Archive (`plans/archive/`)

Created on demand when closing completed work. Move each finished task or epic folder into `archive/` as a whole, keeping its name, while active folders and `backlog.plan.md` stay in place. `code-auto` task folders are not archived: they stay in place so a later session finds the spec of the code they describe.

## Rules

- **Coding only.** Do not put flows, flow-building, or operational work in `plans/`.
- **The user asks first.** Create a task and its folder only when the user asks. Do not open one on your own.
- **One folder per planned task.** A planned task is one that has an initial exploration, spec, plan, or criteria file. That file lives in `plans/<task>/` or `plans/<epic>/`, never directly in `plans/`. A quick task with none of those files creates no folder.
- **Keep source order.** Human intent controls initial ideas and specs; master plans stay consistent with initial ideas, and implementation plans stay consistent with their specs. Link between files instead of copying them.
- **Keep ephemerals out.** Put temporary implementation backups, baselines, and scratch files in [`scratch/`](../../scratch/) (`scratch/<plan-stem>/`), never beside plans.

## What does not belong here

- Durable architecture or policy decisions → [`adr/`](../adr/)
- Current system or subsystem mechanics → [`reference/`](../reference/)
- Point-in-time analyses and investigations → [`findings/`](../findings/)
- Repeatable domain procedures → [`flows/`](../flows/)
- Flow-building and operational work → not here. Flows get their own process later.
- Temporary working files → [`scratch/`](../../scratch/)
