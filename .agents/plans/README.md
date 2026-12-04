# Plans

**Multi-session planning, specs, roadmaps, and the backlog.** Use this folder to track work that spans sessions so you and agents can pick up cleanly where the last session stopped.

## What lives here

### small tasks (`plans/<spec>/`)

For small tasks that are not worth a full SDD process, and will fit in one session

all of these files are optional. Yet, they sit in a separate folder under plans/ :

- `<topic>.spec.md` — intended behavior and scenarios in plain language.
- `<topic>.planning.md` — detailed implementation plan.
- `<topic>.criteria.md` — high-level behavioral and verification criteria.

The user decides which of the above files need to generate.

- If the spec is complicated or it has some details that are not thought about fully, the spec (grilling process) is recommended.
- If the volume of changes is big, and there is a risk of token bloating, a plan file is recommended. Once it is created, a new session might be created to implement the plan with a smaller model, or the user may compact the session and continue with implementation with a smaller model.
- If the task is about a feature that needs to give more assurance on quality (either design decency or bug proof), writing criteria ( either verbal criteria or unit test/ integration test) before implementation is recommended



### midsize tasks (`plans/<spec>/`) (directly under `plans/`)

For tasks that are supposed to finish within a day.

Keep files for a small task, mission, or standalone feature directly in `plans/`:

- `<topic>.spec.md` — intended behavior and scenarios in plain language.
- `<topic>.planning.md` — detailed implementation plan.
- `<topic>.criteria.md` — high-level behavioral and verification criteria (recommended, optional).
- `<topic>.manager.md` — stage checkpoint when managed end to end.

### Epics and large tasks (`plans/<epic>/`)

For multi-day tasks that need to be broken down to independent phases.

 Give each epic one dash-case subfolder under `plans/` and keep all of its files together:

- `<epic>-initial.md` — the human-written starting idea (source of truth for initial intent).
- `<epic>.master.md` — high-level roadmap with architecture and independently plannable numbered phases (such as `01-<phase-slug>`).
- `<01-phase-slug>.spec.md`, `<01-phase-slug>.planning.md`, `<01-phase-slug>.criteria.md`, `<01-phase-slug>.manager.md` — per-phase artifacts.

### Backlog and daily continuity

- [`backlog.plan.md`](backlog.plan.md) — a plain checkbox list of work that is not in an active plan yet. Check an item when it is done. ADRs in [`adr/`](../adr/) remain authoritative if an item conflicts with a decision.
- [`tomorrow.txt`](../../tomorrow.txt) at the repo root — a short, human-recorded note of what needs to be done tomorrow morning. It is gitignored. Keep it quick and informal; move anything durable into `backlog.plan.md` or a plan file.

### Archive (`plans/archive/`)

Created on demand when closing completed work. Archiving preserves the relative layout of finished tasks or epics while leaving active plans and `backlog.plan.md` in place.

## Rules

- **Keep source order.** Human intent controls initial ideas and specs; master plans stay consistent with initial ideas, and implementation plans stay consistent with their specs. Link between files instead of copying them.
- **Keep ephemerals out.** Put temporary implementation backups, baselines, and scratch files in [`scratch/`](../../scratch/) (`scratch/<plan-stem>/`), never beside plans.

## What does not belong here

- Durable architecture or policy decisions → [`adr/`](../adr/)
- Current system or subsystem mechanics → [`reference/`](../reference/)
- Point-in-time analyses and investigations → [`findings/`](../findings/)
- Repeatable domain procedures → [`flows/`](../flows/)
- Temporary working files → [`scratch/`](../../scratch/)
