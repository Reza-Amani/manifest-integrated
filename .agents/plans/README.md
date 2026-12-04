# Plans

**Coding plans, specs, roadmaps, and the backlog.** This folder is for coding work only. Flows and operational work do not go here; flows get their own process later. Use it to track coding work that spans sessions so you and agents can pick up cleanly where the last session stopped.

## What lives here

A quick coding task that needs no spec, plan, or criteria file creates nothing in `plans/`.

When any spec, plan, or criteria file is created, that planned task gets its own dash-case folder under `plans/`. Never leave those files loose in `plans/`. Only [`backlog.plan.md`](backlog.plan.md) and `archive/` sit directly in `plans/`.

Only the user can ask an agent to create a task and its folder. Agents do not create tasks or `plans/<task>/` folders on their own.

```text
plans/
├── backlog.plan.md
├── <task>/              # small or midsize task
├── <epic>/              # epic or large task
└── archive/             # completed work (on demand)
```

### Small tasks (`plans/<task>/`)

For coding tasks that are not worth a full spec-driven process and fit in one session. All of these files are optional; the user decides which ones to create. Creating any of them makes the task a planned task, so the file goes in `plans/<task>/`:

- `<task>.spec.md` — intended behavior and scenarios in plain language.
- `<task>.planning.md` — detailed implementation plan.
- `<task>.criteria.md` — high-level behavioral and verification criteria.

When to add each file:

- **Spec:** when the task is complicated or some details are not fully thought through. The grilling process that writes it surfaces the gaps.
- **Plan:** when the change is large and the session risks token bloat. Once the plan exists, a new session (or the same session after compacting) can implement it with a smaller model.
- **Criteria:** when the task needs extra assurance on quality, either sound design or freedom from bugs. Write the criteria (in words, or as unit or integration tests) before implementation.

### Midsize tasks (`plans/<task>/`)

For coding tasks that should finish within a day:

- `<task>.spec.md` — intended behavior and scenarios in plain language.
- `<task>.planning.md` — detailed implementation plan.
- `<task>.criteria.md` — high-level behavioral and verification criteria (recommended, optional).
- `<task>.manager.md` — stage checkpoint when managed end to end.

### Epics and large tasks (`plans/<epic>/`)

For multi-day coding tasks that need to be broken down into independent phases:

- `<epic>-initial.md` — the human-written starting idea (source of truth for initial intent).
- `<epic>.master.md` — high-level roadmap with architecture and independently plannable numbered phases (such as `01-<phase-slug>`).
- `<01-phase-slug>.spec.md`, `<01-phase-slug>.planning.md`, `<01-phase-slug>.criteria.md`, `<01-phase-slug>.manager.md` — per-phase artifacts.

### Backlog and daily continuity

- [`backlog.plan.md`](backlog.plan.md) — a plain checkbox list of coding work that is not in an active plan yet. Check an item when it is done. ADRs in [`adr/`](../adr/) remain authoritative if an item conflicts with a decision. Do not list flows or operational work here.
- [`tomorrow.txt`](../../tomorrow.txt) at the repo root — a short, human-recorded note of what needs to be done tomorrow morning. It is gitignored. Keep it quick and informal; move anything durable into `backlog.plan.md` or a plan file.

### Archive (`plans/archive/`)

Created on demand when closing completed work. Move each finished task or epic folder into `archive/` as a whole, keeping its name, while active folders and `backlog.plan.md` stay in place.

## Rules

- **Coding only.** Do not put flows, flow-building, or operational work in `plans/`.
- **The user asks first.** Create a task and its folder only when the user asks. Do not open one on your own.
- **One folder per planned task.** A planned task is one that has a spec, plan, or criteria file. That file lives in `plans/<task>/` or `plans/<epic>/`, never directly in `plans/`. A quick task with none of those files creates no folder.
- **Keep source order.** Human intent controls initial ideas and specs; master plans stay consistent with initial ideas, and implementation plans stay consistent with their specs. Link between files instead of copying them.
- **Keep ephemerals out.** Put temporary implementation backups, baselines, and scratch files in [`scratch/`](../../scratch/) (`scratch/<plan-stem>/`), never beside plans.

## What does not belong here

- Durable architecture or policy decisions → [`adr/`](../adr/)
- Current system or subsystem mechanics → [`reference/`](../reference/)
- Point-in-time analyses and investigations → [`findings/`](../findings/)
- Repeatable domain procedures → [`flows/`](../flows/)
- Flow-building and operational work → not here. Flows get their own process later.
- Temporary working files → [`scratch/`](../../scratch/)
