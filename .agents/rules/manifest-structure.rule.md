# Manifest Structure Rule

This rule defines how an integrated repository organizes its top-level folders and the agent-facing files under `.agents/`. Use it when adding, moving, renaming, or reviewing files.

> **Template scope:** `manifest-integrated` provides the scaffolding and common files only. Domain rules (such as authority and data handling), ADRs, references, and flows are written per target repo.

## Layout

An integrated repo is a solo repo that does both coding and flows. It has one manifest directory (`.agents/`), top-level human and code areas, and a gitignored `.claude/skills` link for Claude Code. There is no `.manifest/`, no `.team_manifest/` / `.local_manifest/` split, and no `AGENTS.md` inside `.agents/`.

```text
<repo>/
├── AGENTS.md                 # only entry point
├── README.md                 # human overview and repo usage
├── tomorrow.txt              # quick note for tomorrow morning (gitignored)
├── source/                   # application, library, or tool code
├── scripts/                  # repo and manifest helper scripts
├── library/                  # lasting raw knowledge people bring in
├── inputs/                   # task data to process now or soon (contents gitignored)
├── outputs/                  # deliverables people take away
│   └── review/               # drafts and handoffs a person asked to keep (on demand)
├── runs/                     # flow run records and per-flow carry-over state
├── scratch/                  # temporary working files (contents gitignored)
├── .claude/skills            # link to .agents/skills for Claude Code (gitignored)
└── .agents/
    ├── rules/                # global rules and routing map
    ├── adr/                  # durable architecture and policy choices (*.adr.md)
    ├── reference/            # how code, systems, tools, and setup work (*.ref.md)
    ├── flows/                # repeatable domain procedures (<flow>.flow.md)
    ├── skills/               # reusable agent workflows (<skill>/SKILL.md)
    ├── personas/             # role-specific agent instructions (*.agent.md)
    ├── plans/                # specs, plans, epics, and backlog
    ├── findings/             # dated analyses and investigations
    └── learning/             # teach-me skill workspaces, one folder per topic
```

Every folder above has a short `README.md` that explains it. Create on-demand folders (`outputs/review/`, `.agents/plans/archive/`) only when needed. Git does not track empty folders, so a folder appears once it holds a real file; do not add placeholder files.

## Top-Level Folders

### `source/`

Application, library, or tool code. A target repo may rename or replace it with its ecosystem's standard layout (for example `src/` or `packages/`). Specs and plans stay in `.agents/plans/`, not beside the code.

### `scripts/`

Repo and manifest helper scripts, such as [`link-claude-skills.ps1`](../../scripts/link-claude-skills.ps1) / [`.sh`](../../scripts/link-claude-skills.sh). Use `.ps1` on Windows and `.sh` on macOS/Linux. A script that serves only one flow goes in that flow's companion folder instead.

In a repo without `.agents/plans/` (such as a flows-only repo), each task run through [`code-auto`](../skills/code-auto/SKILL.md) gets its own `scripts/<task>/` folder holding its scripts and `<task>.auto.md`, the task's spec and run record. These folders are not archived.

### `library/`

Original files brought in from outside the repo that carry lasting knowledge: manuals, contracts, policies, API specs, diagrams, scans, and reference spreadsheets. Keep them untouched as source material; extract agent-ready facts into `.agents/reference/`. `reference/` is the working copy; `library/` stays the original.

A document that describes a process (a PDF or a diagram) also stays in `library/`. The flow an agent writes from it goes in `.agents/flows/` and links back to the source.

### `inputs/`

Data handed over for a task that is running now or will start soon, such as a customer list to write to or a bank export to reconcile. It is processed, not learned from. When the task or run is done, the user chooses whether to clear it, archive it, or keep it. Only `inputs/README.md` is tracked; the rest is gitignored because task data is short-lived and often sensitive.

The test between `library/` and `inputs/`: if the file still matters after the task ends, it belongs in `library/`.

### `outputs/`

Deliverables produced by a task, an epic, or a flow run, or short pointers to where large or sensitive files live outside git.

- `outputs/review/` — optional drafts and handoffs a person asked to keep as files. Flow confirmations happen in chat, through `flow-run`.

### `runs/`

Records of flow runs under `runs/<flow>/`, plus any carry-over state for that flow (such as cursors or items carried from the previous run). When the real state lives outside the repo, `runs/<flow>/` holds only a pointer to it. Whether a target repo tracks or gitignores `runs/` is a per-repo choice, guided by its data-handling rule.

`runs/` sits at the top level, not in `.agents/`, because run records are operational data: they grow with every run and may contain personal or financial data. Keeping them out keeps the manifest small.

### `scratch/`

Gitignored temporary files used while exploring, implementing a plan, or trialing a flow. Group a plan's temporary files under `scratch/<plan-stem>/`. Remove disposable files when the work closes; never store durable deliverables or decisions here.

### `.claude/skills`

A single gitignored link (a junction on Windows, a symlink on macOS/Linux) that points at `.agents/skills/` so Claude Code finds skills. Other tools read `.agents/skills/` directly. Create it once per clone; see [`setup.ref.md`](../reference/setup.ref.md).

## Manifest Folders (`.agents/`)

### `rules/`

Project-wide rules and the routing map (`<category>.rule.md`).

- [`routing.rule.md`](routing.rule.md) — single discovery map for the whole repo.
- `manifest-structure.rule.md` (this file) — layout and placement rules.
- [`terms.rule.md`](terms.rule.md) — canonical project vocabulary.
- `template-sync.rule.md` (in target repos) — tracks the last synced template commit, exempted capabilities/paths, and protected local customizations.
- Target repos add domain rules alongside these, for example:
  - `authority.rule.md` — what the agent may do alone, what needs approval, and what it must never do.
  - `data-handling.rule.md` — what may be committed, what must be redacted, and how binary or sensitive outputs are pointed to instead of stored.
  - `testing.rule.md` — project-specific verification hierarchy, module test map, unit-test bar, HIL/on-device standards, and test-pruning policy (when coding is included; see [`testing-rule-guide.ref.md`](../reference/testing-rule-guide.ref.md)).

### `adr/`

Durable choices and why they were made: architecture, layering, policies, vendor or tool choices, thresholds, and cadence (`NNNN-short-title.adr.md`). ADRs override generic conventions. What belongs in an ADR, and what does not, is set by [`adr/README.md`](../adr/README.md).

### `reference/`

Descriptive mechanics written for agents (`*.ref.md`): code subsystems, external systems, data sources, read/write access, env-var names for credentials (never secret values), accounts, people, and lifecycle references. Agents should read relevant `*.ref.md` files first when a session touches their topic — instead of relying on raw code reading alone — and proactively keep them up to date whenever code, commands, or systems change.

- [`setup.ref.md`](../reference/setup.ref.md) — setting up the repo and tools on a new PC.
- [`sdd-lifecycle.ref.md`](../reference/sdd-lifecycle.ref.md) — spec-driven development stages, optional artifacts, and `sdd-*` workflow (unless `code` is exempted).
- [`testing-rule-guide.ref.md`](../reference/testing-rule-guide.ref.md) — how a strong model and the human author or revise a target repo's `.agents/rules/testing.rule.md`, including a complete example (unless `code` is exempted).
- [`flow-lifecycle.ref.md`](../reference/flow-lifecycle.ref.md) — flow lifecycle, authoring, execution, recovery, and `flow-*` / `explore` workflow (unless `flows` is exempted).
- `commands.ref.md` — build, test, run, and maintenance commands (when needed).
- `legacy-docs/<legacy-repo>/<topic>.md` — self-contained findings on how a legacy codebase behaves, written by the [`study-legacy`](../skills/study-legacy/SKILL.md) skill (on demand). They describe the legacy code only, not this repo, so they use plain `.md` rather than `*.ref.md`.

### `flows/`

Repeatable domain procedures named `.agents/flows/<flow>.flow.md`. How flows are explored, authored, executed, and recovered is set by [`flows/README.md`](../flows/README.md) and [`reference/flow-lifecycle.ref.md`](../reference/flow-lifecycle.ref.md).

- Keep each flow as a single `<flow>.flow.md` file by default. Add a companion folder `.agents/flows/<flow>/` only when that flow needs extra files (templates, helper scripts, or separate checks).
- Flows stay separate from `skills/`. A **flow** is the domain work the repo performs (run through `flow-run`); a **skill** is how the agent operates the repo.

### `skills/`

Reusable agent workflows (`<skill-name>/SKILL.md`), such as coding and planning workflows, PR workflows, manifest upkeep, and the `flow-*` skills. `.agents/skills/` is the real skill directory, so adding, renaming, or removing a skill needs no rebuild step.

### `personas/`

Role-specific agent focus and constraints (`<role>.agent.md`), with `name` and `description` YAML frontmatter.

### `plans/`

Coding specs, implementation plans, criteria, initial explorations, epics, and the backlog (`backlog.plan.md`). Flows and operational work do not go here. A quick coding task with no planning files creates nothing in `plans/`. When an initial exploration, spec, plan, or criteria file is created, that task gets its own folder under `plans/`; only `backlog.plan.md` and `archive/` sit directly in `plans/`. An agent creates a task folder only when the user asks. Which files each task keeps and how stages connect are set by [`plans/README.md`](../plans/README.md) and [`reference/sdd-lifecycle.ref.md`](../reference/sdd-lifecycle.ref.md). Suffixes: `*.initial.md`, `*.master.md`, `*.spec.md`, `*.planning.md`, `*.criteria.md`, `*.auto.md`. Completed work archives under `plans/archive/`, except a [`code-auto`](../skills/code-auto/SKILL.md) task folder, which holds only `<task>.auto.md` and stays in place. Human intent controls initial ideas and specs; link between stages instead of copying them.

### `findings/`

Dated records of point-in-time investigations, discrepancies, or root-cause analyses (`YYYY-MM-DD-topic.md`). Durable choices that follow go in `adr/`; durable system facts go in `reference/`.

### `learning/`

Workspaces of the [`teach-me`](../skills/teach-me/SKILL.md) skill, one dash-case folder per topic (`<topic>/`), laid out by the skill. The `teach-me` skill manages these files; do not put project decisions, mechanics, or plans here.

## Placement Rules

1. Put application, library, or tool code in `source/` (or the ecosystem's standard layout).
2. Put repo and manifest helper scripts in top-level `scripts/`. In a repo without `.agents/plans/`, a `code-auto` task keeps its scripts and `<task>.auto.md` together in `scripts/<task>/`.
3. Put raw external files that carry lasting knowledge in `library/`, and data to process for a current or upcoming task in `inputs/`.
4. Put finished deliverables in `outputs/`. Put a draft or handoff in `outputs/review/` only when a person asked to keep it as a file.
5. Put flow run records and per-flow carry-over state in `runs/<flow>/`.
6. Put disposable temporary files in top-level `scratch/`.
7. Put project-wide mandates, vocabulary, placement rules, and routing in `.agents/rules/`.
8. Put durable architecture and policy choices in `.agents/adr/`.
9. Put code and system mechanics, connector inventories, commands, and new-PC setup in `.agents/reference/`.
10. Put repeatable domain procedures in `.agents/flows/<flow>.flow.md` (add a companion `.agents/flows/<flow>/` folder only when extra files are needed).
11. Put reusable agent workflows in `.agents/skills/<skill>/SKILL.md`.
12. Put role behavior in `.agents/personas/`.
13. Put coding specs and plans in `.agents/plans/`. A planned task or epic gets its own folder, and `backlog.plan.md` stays directly in `.agents/plans/`. Create that folder only when the user asks. Quick coding work with no planning files, and all flows and operational work, stay out of `plans/`.
14. Put dated investigations in `.agents/findings/` and `teach-me` workspaces in `.agents/learning/<topic>/`.

Keep each canonical fact in one place and link to it instead of copying it.

## Not Used in an Integrated Repo

These folders exist in the coding or workbench templates but are left out on purpose. Do not recreate them, including when importing from either template.

| Left out | Use instead | 
| --- | --- | 
| `.manifest/`, `.team_manifest/`, `.local_manifest/` | `.agents/` |
| `.local_manifest/AGENTS.md`, `.manifest/AGENTS.md` | root `AGENTS.md` | 
| `decisions/` | `adr/` | 
| `guides/` | `reference/` (`setup.ref.md`, `commands.ref.md`) | 
| `actions/` | `skills/` or per-flow checks | 
| `.agents/skills/` junction shim and `sync-skill-links.ps1` / `.sh` | real skills in `.agents/skills/`, plus `.claude/skills` via `link-claude-skills.ps1` / `.sh` | 
| `.manifest/scripts/` | top-level `scripts/` | 
| top-level `flows/` | `.agents/flows/` | 
| `inbox/` | `outputs/review/` | 
| `state/` | `runs/<flow>/` | 
| backlog at the manifest root | `.agents/plans/backlog.plan.md` | 
| `.agents/scratch/` | top-level `scratch/` (gitignored) | 

## Ignore Rules

Every integrated repo ignores the Claude Code link, the local morning note, scratch files, and task input data (except their READMEs) in `.gitignore`:

```gitignore
.claude/
/tomorrow.txt
scratch/*
!scratch/README.md
inputs/*
!inputs/README.md
```

do noy ignore `.agents/`, unless for any team-related reason, manifest is not to place in the main repo. In that case, highly recommended to put .agents in a separate repo.

## Naming Suffix Cheat Sheet

| Folder | Naming pattern |
| --- | --- |
| `rules/` | `<category>.rule.md` |
| `adr/` | `NNNN-short-title.adr.md`, numbered from `0001` |
| `reference/` | `*.ref.md` (including `setup.ref.md` and `commands.ref.md`); legacy findings as `legacy-docs/<legacy-repo>/<topic>.md` |
| `flows/` | `<flow>.flow.md` (optional `<flow>/` folder only when needed) |
| `skills/` | `<skill>/SKILL.md` |
| `personas/` | `<role>.agent.md` |
| `plans/` | `<task>/` or `<epic>/` folders holding `*.initial.md`, `*.master.md`, `*.spec.md`, `*.planning.md`, `*.criteria.md`, `*.auto.md`; plus `backlog.plan.md` |
| `findings/` | `YYYY-MM-DD-topic.md` |
| `learning/` | `<topic>/` folders (inner layout set by the `teach-me` skill) |
| `scripts/` | `<verb>-<noun>.ps1` / `.sh`; `code-auto` task folders `<task>/` holding `<task>.auto.md` (repos without `.agents/plans/`) |

Every folder also keeps its `README.md`.

## Discovery Flow

1. Start from root [`AGENTS.md`](../../AGENTS.md).
2. Read [`routing.rule.md`](routing.rule.md) and open the ADRs, rules, and `reference/*.ref.md` files relevant to the current task before diving into code alone.
3. Read [`terms.rule.md`](terms.rule.md) when terminology matters, and this file when editing or reorganizing manifest content.
4. For new-PC setup, read [`../reference/setup.ref.md`](../reference/setup.ref.md).
