# manifest-integrated

A reusable, tool-agnostic **agent manifest** template for solo repositories that combine **coding** and **repeatable operational flows** under a single `.agents/` directory.

It unifies two earlier templates — the coding-focused [`manifest-template`](https://github.com/Reza-Amani/manifest-template) (`.team_manifest/` + `.local_manifest/`) and the operations-focused [`manifest-template-workbench`](https://github.com/Reza-Amani/manifest-template-workbench) (`.manifest/`) ; into one streamlined layout. Coding stays quick and light, operational flows keep their full safety and recovery lifecycle, and skills live natively in `.agents/skills/` so agents such as Cursor, Claude Code, GitHub Copilot, and Codex discover them with minimal setup.

You do not have to use both halves in every project: during setup you can exempt `flows` for a coding-only repo, exempt `code` for a flows-only repo, or exempt optional pieces like pull-request skills (`pr`) or individual folders, and those choices are remembered on every future update.

## Why use a manifest?

AI agents are stateless across sessions. Without organized project context they re-derive architecture from scratch, miss authority limits, or repeat old mistakes. A manifest gives every agent session a single, low-noise source of truth:
This architecture helps you mange your documentation, too. It is basically, a shared space for you and your agents to store your knowledge, rules, plans and procedures.

## Two workflows under one roof

- **Coding (Spec-Driven Development):** quick fixes create nothing in `.agents/plans/`. Larger tasks compose only the stages they need — `sdd-explore`, `sdd-epic`, `sdd-spec`, `sdd-plan`, `sdd-criteria`, `sdd-implement`, and `sdd-wrapup` — or run end to end with `sdd-auto`, alongside `debug-code`, `review-changes`, `sanitise-code-refs`, and optional `pr-`* skills. Small tasks and helper scripts can skip the SDD stages with `code-auto`, which also ships to flows-only repos. See [`.agents/reference/sdd-lifecycle.ref.md`](.agents/reference/sdd-lifecycle.ref.md).
- **Operational flows:** repeatable domain procedures live in `.agents/flows/<flow>.flow.md` with explicit lifecycle statuses (`draft` → `trial` → `production` → `retired`), in-chat approval gates, idempotent resume recovery, and run records under `runs/<flow>/`. Author, audit, and execute them with `explore`, `flow-write`, `flow-capture`, `flow-review`, `flow-run`, and `manifest-capture`. See [`.agents/reference/flow-lifecycle.ref.md`](.agents/reference/flow-lifecycle.ref.md).

## Repository layout

```text
<repo>/
├── AGENTS.md                 # single agent entry point
├── README.md                 # human overview and usage
├── tomorrow.txt              # local quick note for tomorrow morning (gitignored)
├── source/                   # application, library, or tool code (or src/, packages/, etc.)
├── scripts/                  # repo and manifest helper scripts (including link-claude-skills.*)
├── library/                  # lasting raw knowledge brought in from outside (kept untouched)
├── inputs/                   # short-lived task data to process now or soon (contents gitignored)
├── outputs/                  # finished deliverables (plus optional outputs/review/)
├── runs/                     # flow run records and per-flow carry-over state
├── scratch/                  # temporary working files (contents gitignored)
├── .claude/skills            # optional link to .agents/skills for Claude Code (gitignored)
└── .agents/
    ├── rules/                # global rules, routing map, terms, and template-sync policy
    ├── adr/                  # durable architecture and policy decisions (*.adr.md)
    ├── reference/            # how code, systems, tools, commands, and setup work (*.ref.md)
    ├── flows/                # repeatable domain procedures (<flow>.flow.md)
    ├── skills/               # reusable agent workflows (<skill>/SKILL.md)
    ├── personas/             # role-specific instructions (*.agent.md)
    ├── plans/                # coding specs, plans, criteria, epics, and backlog.plan.md
    ├── findings/             # dated analyses and investigations
    └── learning/             # teach-me skill workspaces, one folder per topic
```

Full placement rules, naming suffixes, and ignore conventions live in [`.agents/rules/manifest-structure.rule.md`](.agents/rules/manifest-structure.rule.md); canonical vocabulary lives in [`.agents/rules/terms.rule.md`](.agents/rules/terms.rule.md).

## Get started

### 1. Keep a local clone of this template

Clone `manifest-integrated` once on your machine. You will open this folder alongside any project repo whenever you bootstrap a new manifest or pull template improvements:

```bash
git clone https://github.com/Reza-Amani/manifest-integrated.git
```

If you use **Claude Code**, run the link script once inside `manifest-integrated` (and once per clone in any target repo) so `.claude/skills` points at `.agents/skills/`:

```powershell
# Windows (PowerShell)
.\scripts\link-claude-skills.ps1
```

Cursor, GitHub Copilot, and Codex read `.agents/skills/` directly and need no extra link step. See [`.agents/reference/setup.ref.md`](.agents/reference/setup.ref.md).

### 2. Apply to a new or existing project

Applying the template is agent-driven via [`template-bootstrap`](.agents/skills/template-bootstrap/SKILL.md). The template repo stays read-only; all created or updated files go into your target repository.

1. Open **your target project folder** in VS Code or Cursor.
2. Add **this template folder (**`manifest-integrated`**)** to the same workspace (**File → Add Folder to Workspace…**, or list both folders in a `.code-workspace` file).
3. Ask your agent to run `template-bootstrap` (for example `/template-bootstrap` or `"Run template-bootstrap on <your-target-folder>"`).
4. Answer the short interview questions and approve any proposed file moves.

### 3. Keep target repos in sync with manifest advances

As `manifest-integrated` gains better skills, rules, personas, or conventions, use [`template-update`](.agents/skills/template-update/SKILL.md) to pull those advances into any existing target repo without undoing your local customizations:

1. Pull the latest commits in your local `manifest-integrated` clone (`git pull`).
2. Open **your target repo** and `manifest-integrated` together in the same VS Code or Cursor workspace.
3. Ask your agent to run `template-update` (for example `/template-update` or `"Run template-update on <your-target-folder>"`). It will remember and respect your exemptions and customizations.

## License & Third-party notices

This project is licensed under the MIT License — see [`LICENSE`](LICENSE). Third-party material may be under separate terms; see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).

Parts of this template adapt or pair with [Matt Pocock's *Skills For Real Engineers](https://github.com/mattpocock/skills)* (`sdd-epic` and `sdd-spec` adapt `grilling` and `domain-modeling`, and `teach-me` adapts `teach`, keeping its workspaces in `.agents/learning/`).

