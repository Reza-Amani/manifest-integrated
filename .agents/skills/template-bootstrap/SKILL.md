---
name: template-bootstrap
description: "Bootstraps, upgrades, or migrates an integrated agent manifest in a *target* solo repository using this integrated template as the source of truth. Handles new/empty repos, existing repos with code/docs/operational files, and migrations from coding-template (`.team_manifest/` + `.local_manifest/`) targets: studies the target, interviews the user for what files cannot reveal, safely removes legacy skill junctions and un-ignores `.agents/`, moves or maps approved existing files and retires superseded coding skills, and creates or upgrades root AGENTS.md, top-level areas, and `.agents/` with real, repo-specific content. Use when the user opens a target repo alongside this template in one workspace and asks to \"bootstrap the integrated template\", \"template-bootstrap\", \"set up the manifest in my repo\", \"scaffold .agents for this repo\", \"bootstrap an integrated manifest\", or \"migrate from coding template\"."
---

# Template Bootstrap

This skill installs a working integrated manifest into **another solo repository** in the same workspace, using this template (`manifest-integrated`) as the pattern. It handles both brand-new repos and existing repos with code, docs, or operational files, producing real documents tailored to the target repo instead of copying template examples or placeholders.

**Persona:** Run this skill as the [`manifester`](../../personas/manifester.agent.md) — plain English, one fact in one place, correct placement and links, and no hard-wrapped Markdown prose.

## The Scenario

1. The user has their own solo repository (the **target repo**) open in a VS Code or Cursor workspace.
2. They open **this template repo** (`manifest-integrated`) as another folder in the same workspace (directly or alongside `manifests-hub`).
3. They invoke this skill from this template repo.
4. The agent studies the target repo, interviews the user for what files cannot reveal, moves approved existing files into the integrated layout, and creates or upgrades `.agents/`, root `AGENTS.md`, top-level folders, and `.gitignore` in the **target** repo.

## Inputs You Must Resolve First

- **Template repo (source):** the folder that contains this skill (`manifest-integrated`). This is the *pattern*, never the edit target.
- **Target repo (destination):** the other workspace folder where the integrated manifest is written.

If the workspace has exactly two folders, the one that is **not** this template is the target. If there are more than two folders (for example, when `manifests-hub` or sibling templates are also open), or it is ambiguous, **ask the user** which folder is the target before writing anything. If only template or hub folders are open, stop and tell the user to add their target repo to the workspace first.

> **Safety:** Never edit files in this template repo (or any other open template repo). Every create, move, edit, and script run in this skill targets the destination repo.

An integrated repo is a **solo** repo with **one** `.agents/` **manifest tree** and no `solo` / `team` split. Skills live natively in `.agents/skills/`, so no per-skill junction shim is needed; only Claude Code needs the single optional `.claude/skills` link created once per clone by `scripts/link-claude-skills.ps1` / `.sh`.

## Procedure

Copy this checklist into your working notes and track progress:

```text
Task progress:
- [ ] 1. Identify source (this template) and target repo
- [ ] 2. Read the integrated template structure, rules, and folder guides
- [ ] 3. Inspect and classify the target repo (new/semi-empty vs. existing with content, and whether a manifest already exists)
- [ ] 4. If existing: study code, docs, prompts, systems, and files; prepare a file-disposition plan
- [ ] 5. Interview the user (tailored to new vs. existing repo) and confirm any file moves or merges
- [ ] 6. Move or merge approved existing files into the integrated layout without losing content
- [ ] 7. Create or upgrade the target manifest, top-level folders, scripts, and `.gitignore` with real content
- [ ] 8. Verify links, suffixes, placement, safety, and optional Claude Code link
- [ ] 9. Report a concise summary and next steps
```

### 1. Identify the Repos

Resolve source and target per **Inputs You Must Resolve First**. Confirm the target folder with the user whenever more than two workspace folders are open or there is any doubt.

### 2. Learn the Template Structure

Read these template files so the output follows the integrated conventions exactly:

- [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md) — top-level folders, `.agents/` folders, naming suffixes, placement rules, ignore rules, and folders left out on purpose.
- [`routing.rule.md`](../../rules/routing.rule.md) — single discovery map layout.
- [`terms.rule.md`](../../rules/terms.rule.md) — canonical integrated vocabulary.
- [`template-sync.md`](../template-update/template-sync.md) — schema, capability catalog, and starter template for the target's mandatory `.agents/rules/template-sync.rule.md`.
- [`coding-migration.md`](coding-migration.md) — read whenever the target currently uses the coding-template layout (`.team_manifest/` + `.local_manifest/` + `.agents/skills/` shim).
- [`AGENTS.md`](../../../AGENTS.md) — root entry point shape.
- Folder guides as needed: [`rules/README.md`](../../rules/README.md), [`adr/README.md`](../../adr/README.md), [`reference/README.md`](../../reference/README.md), [`reference/setup.ref.md`](../../reference/setup.ref.md), [`reference/sdd-lifecycle.ref.md`](../../reference/sdd-lifecycle.ref.md), [`reference/testing-rule-guide.ref.md`](../../reference/testing-rule-guide.ref.md), [`reference/flow-lifecycle.ref.md`](../../reference/flow-lifecycle.ref.md), [`flows/README.md`](../../flows/README.md), [`skills/README.md`](../../skills/README.md), [`personas/README.md`](../../personas/README.md), [`plans/README.md`](../../plans/README.md), [`plans/backlog.plan.md`](../../plans/backlog.plan.md), [`findings/README.md`](../../findings/README.md), [`learning/README.md`](../../learning/README.md), and the top-level area READMEs (`source/`, `scripts/`, `library/`, `inputs/`, `outputs/`, `runs/`, `scratch/`).

Never recreate folders left out of an integrated repo: `.manifest/`, `.team_manifest/`, `.local_manifest/`, `.local_manifest/AGENTS.md`, `.manifest/AGENTS.md`, `decisions/`, `guides/`, `actions/`, a `.agents/skills/` junction shim or `sync-skill-links.*`, `.manifest/scripts/`, top-level `flows/`, `inbox/`, `state/`, backlog at the manifest root, or `.agents/scratch/`.

### 3. Inspect and Classify the Target Repo

Scan the target repo's files (excluding `.git/`) and classify it into one of two paths:

- **Path A — New, empty, or semi-empty repo:** the repo is empty or holds only minimal boilerplate (such as a short `README.md`, `.gitignore`, or `LICENSE`) with no extensive valuable content.
- **Path B — Existing repo with real content:** the repo already holds application code, scripts, documents, PDFs, spreadsheets, notes, deliverables, SOPs, existing agent instructions/prompts (for example in `.github/`, `.cursor/`, `docs/`, or root `*.md`), or a partial/existing manifest.

Also check whether the target already has `.agents/` or `AGENTS.md` (or an older manifest layout such as `.manifest/` or `.team_manifest/` + `.local_manifest/`):

- **No manifest yet:** build the integrated scaffolding cleanly.
- **Partial or existing** `.agents/` **manifest:** upgrade in place. Keep good content, fill gaps, fix broken links or suffixes, and treat existing accepted ADRs (`*.adr.md`) as authoritative — never silently rewrite a decision; only add or flag it.
- **Coding-template layout (**`.team_manifest/` **+** `.local_manifest/`**):** confirm with the user that they want to migrate the target to the solo integrated `.agents/` layout, and follow [`coding-migration.md`](coding-migration.md) for the solo-vs-team check, safe removal of `.agents/skills/` junctions/symlinks, un-ignoring `.agents/`, mapping `guides/` → `reference/*.ref.md`, `actions/`, `backlog.plan.md`, `plans/`, and `planning-flow.ref.md`, retiring superseded coding skills (`grill-to-`*, `spec-to-plan`, `plan-to-criteria`, `implement-plan`, `wrap-up-plan`, `manager`), rewriting stale paths, and removing old manifest trees.
- **Other template layout (for example** `.manifest/`**):** confirm with the user that they want to convert the target to the integrated `.agents/` layout, and carry forward all local decisions, rules, references, flows, skills, personas, plans, findings, and learning records without losing content.

### 4. Study an Existing Repo (Path B)

Before asking questions or moving anything, run a read-only survey of the target repo manifest (use a fast exploration subagent if available) to gather:

- **Purpose and domain:** READMEs, docs, package metadata, top-level comments, and whether the repo does coding, flows, or both.
- **Codebase (if present):** language(s), framework(s), build system, package manager, directory structure (`source/` vs an ecosystem layout such as `src/` or `packages/`), module boundaries, entry points, and key abstractions.
- **Commands (if present):** real build, test, run, lint, format, and migrate commands (from `Makefile`, `package.json`, `*.toml`, CI config, etc.) **plus the code's own CLI commands, if any** (commands users run to interact with the software, such as Cobra, Click, or Commander subcommands) — both belong in `.agents/reference/commands.ref.md` so agents never guess.
- **Files and operational artifacts:** raw source files (PDFs, scans, diagrams, contracts, process manuals, reference spreadsheets), task data, finished deliverables, execution logs or state, scripts, and arbitrary `*.md` / system prompt files (especially in `.github/`, `.cursor/`, `docs/`, or the repo root).
- **Systems, sources, accounts, and tools** mentioned in files (record env-var names only; flag any accidental secrets or personal/financial data immediately).
- **Conventions, vocabulary, settled decisions, and repeatable procedures** already written down.
- **Open coding work:** `TODO`/`FIXME` markers, roadmaps, or task lists that could seed `.agents/plans/backlog.plan.md` (coding work only).

Try to get the info you need fro the target repo manifest, rather than reading massive volume of its code.

Build a **proposed file-disposition plan** for every existing file or folder that sits outside the integrated layout:

| What you found                                                                                                         | Default recommendation                                                                                                                                                                                |
| ---------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Application, lib, or tool code                                                                                         | **Keep in place** if it follows its ecosystem's standard layout (`src/`, `packages/`, etc.), or **move to** `source/` if loose                                                                        |
| Repo or manifest helper scripts                                                                                        | **Move to** `scripts/` (keep flow-only helper scripts in `.agents/flows/<flow>/`)                                                                                                                     |
| Lasting raw source files brought from outside (PDFs, diagrams, SOPs, contracts, manuals, reference spreadsheets)       | **Move to** `library/` (keep untouched as source material; extract agent-ready facts into `.agents/reference/*.ref.md` and link back)                                                                 |
| Short-lived task data waiting to be processed (exports, customer lists, batches)                                       | **Move to** `inputs/` (warn the user that `inputs/`* is gitignored, so moving drops them from git tracking; confirm first)                                                                            |
| Finished deliverables or reports already produced                                                                      | **Move to** `outputs/` (or keep in place if external tools depend on the path)                                                                                                                        |
| Existing execution logs or carry-over state                                                                            | **Move to** `runs/<flow>/` (or flag for `runs/` placement once flow names are settled)                                                                                                                |
| Existing agent mandates, authority limits, or data-handling rules (in `.cursor/`, `.github/`, `docs/`, or root `*.md`) | **Move or merge into** `.agents/rules/<category>.rule.md`                                                                                                                                             |
| Settled architecture, layering, policy, vendor/tool, threshold, or cadence choices                                     | **Capture in** `.agents/adr/NNNN-short-title.adr.md` (move mechanics out to `reference/*.ref.md`)                                                                                                     |
| Subsystem mechanics, external systems, connectors, accounts, setup steps, or command lists                             | **Move or extract into** `.agents/reference/*.ref.md` (`setup.ref.md`, `commands.ref.md`, `<topic>.ref.md`)                                                                                           |
| Step-by-step repeatable domain procedures written for agents                                                           | **Move to** `.agents/flows/<flow>.flow.md` (if derived from a human SOP/PDF, keep the original in `library/` and link back)                                                                           |
| Reusable agent workflows or meta-skills                                                                                | **Move to** `.agents/skills/<skill>/SKILL.md`                                                                                                                                                         |
| Role instructions                                                                                                      | **Move to** `.agents/personas/<role>.agent.md`                                                                                                                                                        |
| Open coding work or existing coding specs/plans                                                                        | **Seed** `.agents/plans/backlog.plan.md` for open coding work; move existing coding specs/plans into `.agents/plans/<task>/` only with user approval. Never put flows or operational work in `plans/` |
| Dated analyses or investigations                                                                                       | **Move to** `.agents/findings/YYYY-MM-DD-topic.md`                                                                                                                                                    |
| `teach` or `teach-me` session records or workspaces                                                                    | **Move to** `.agents/learning/` intact (a `teach-me` workspace becomes its own `<topic>/` folder)                                                                                                     |
| Duplicate documents or prompts                                                                                         | **Merge** unique valid content into the single canonical home and delete the duplicate                                                                                                                |
| Temporary or obsolete files                                                                                            | **Delete** or move to `scratch/` (only with user approval)                                                                                                                                            |

Never lose content: delete an existing file only after its useful content has been moved or merged into the new scaffolding, or the user explicitly approves deleting it.

### 5. Interview the User

Ask concise, focused questions for what the repo cannot tell you. Use a structured question tool (`AskQuestion`) when helpful, or short grouped questions in chat. Offer sensible defaults inferred from step 4 so the user can confirm quickly. Never ask for secret values.

**For Path A (new, empty, or semi-empty repo), ask:**

1. **Goal and mix of work:** in one or two sentences, what is this repo for — **coding, operational flows, or both**? Exempt `flows` for coding-only repos and `code` for flows-only repos. Use the [capability catalog](../template-update/template-sync.md#canonical-capability-catalog) for what each choice includes or skips.
2. **PR skills needed?** Are PR skills (`pr-ready`, `pr-create`, `pr-review`) needed in this repo? Team projects (or repos using GitHub PR review) need them; solo projects probably do not. If not needed, add `pr` to `exempt_capabilities` so they are skipped now and on future syncs.
3. **Other exemptions (optional):** any other template capabilities (`learning`, `findings`, `claude-link`) or individual paths (`library/`**, `inputs/**`, `outputs/**`, `scratch/**`) this repo won't use and should exempt from bootstrap and future syncs? (Do not exempt `.agents/plans/` when coding is included.)
4. **Coding details (if coding):** language/stack, preferred code layout (`source/` vs an ecosystem layout like `src/`), and any non-negotiable mandates or settled architecture choices.
5. **Flows and external systems (if flows):** any recurring procedures you expect to build (if known) and which external systems, drives, mailboxes, or tools the repo will touch.
6. **Authority and sensitive data:** any obvious boundaries right away (what the agent may do alone, what needs approval, what it must never do), sensitive-data rules, and whether `runs/` should be tracked in git or gitignored (when `flows` is not exempted).
7. **Settled choices, personas, or vocabulary (optional):** any fixed policies, vendor choices, project-specific personas, or domain terms worth recording from day one.

**For Path B (existing repo with real content), share what you found first, then ask:**

1. **Confirm your inferred goal and mix of work:** offer a one-sentence draft goal and confirm whether the target has **coding, operational flows, or both (guess from a brief look at the repo and recommend responce)**, and whether **PR skills (**`pr-ready`**,** `pr-create`**,** `pr-review`**)** are needed (team projects need them; solo projects probably do not).
2. **Confirm the proposed file-disposition plan** from step 4 — show a clear table of source path → proposed destination and reason. If the user disagrees with moving a file, keep it where it is and flag it for review instead.
3. **Confirm template exemptions:** derive `code`, `flows`, and `pr` exemptions from the confirmed mix of work and PR workflow as in Path A. Propose any other applicable capability (`learning`, `findings`, `claude-link`) or path (`library/`**, `inputs/**`, `outputs/**`, `scratch/**`, `tomorrow.txt`) exemptions so they are left out now and stay out on future syncs.
4. **Fill the gaps code and files could not reveal:** unwritten mandates or architecture/DevOps/deployment decisions that belong in `adr/`, planned flows or external systems (env-var names only), authority limits and approval gates, sensitive-data rules and whether `runs/` should be tracked or gitignored, extra personas, unwritten domain terms, and current coding backlog focus.
5. On any of the Personas, skills, etc that the target repo has a counterpart to the manifest repo, and target repo has some custom stuff in it, you need to create a version of that file that is logically a mix of both and contains both ingredients. Keep the mix logical, smooth and sensible. If there is a conflict, explain the confliect ask the user which one gets priority.

### 6. Move and Merge Approved Existing Files (Path B)

Once the user approves the disposition plan:

- When migrating from a coding-template target (`.team_manifest/` + `.local_manifest/`), follow [`coding-migration.md`](coding-migration.md): remove the `.agents/skills/` junctions/symlinks safely **without recursing into link targets**, remove `.agents/` from `.gitignore`, and verify `git check-ignore` reports `.agents/` as trackable **before** moving files into `.agents/`.
- Create destination folders as needed and move files cleanly (prefer `git mv` when the target is a git repo and the file is tracked, so git history is preserved).
- Keep originals moved into `library/` untouched — do not rewrite them to look like manifest files. Extract reusable agent-ready facts into `.agents/reference/*.ref.md` and link back to `library/`.
- Merge duplicates into their single canonical home before removing the redundant copy, and repair any links that pointed to moved files.
- Never silently rewrite existing accepted ADRs (`*.adr.md`), `library/` originals, `runs/` records, or `.agents/learning/` records.
- If you discover accidental secret values or personal/financial data inside files being moved into `.agents/`, do **not** copy them into `.agents/` — record credentials by env-var name only, point to sensitive files where they belong, and alert the user.

### 7. Create or Upgrade the Target Manifest

Write into the **target** repo, following [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md), [`template-sync.md`](../template-update/template-sync.md), and keeping Markdown prose unwrapped (one line per paragraph). Skip every file, folder, skill, persona, `.gitignore` entry, term, and shared-file mention covered by any user-approved `exempt_capabilities` or `exempt_paths` so no exempted items or dead links are created.

**Always produce (required core, minus any explicitly exempted items):**

- `AGENTS.md` — based on the template's [`AGENTS.md`](../../../AGENTS.md), replacing the placeholder quote with the target's real one-sentence purpose. Keep any valid existing target mandates, update the code folder name if the target uses an ecosystem layout other than `source/`, and omit mentions of exempted capabilities or paths.
- `README.md` — if missing or empty, write a short human overview (purpose, layout, how to get started). If the target already has a real `README.md`, preserve its content and only add or update a brief pointer to the repo layout if helpful.
- `.gitignore` — merge the required non-exempt integrated ignore rules from [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md#ignore-rules) (`.claude/`, `/tomorrow.txt`, `scratch/*` with `!scratch/README.md`, `inputs/*` with `!inputs/README.md`), plus standard OS/editor/Office/`.env` rules if starting fresh, `runs/` if the user uses flows and decided to gitignore run records, and standard ignore patterns for the target's programming language if it has code. Never ignore `.agents/` — remove any legacy `.agents/` ignore rule (and coding-template `.local_manifest/scratch/` or `.local_manifest/` ignore rules) so `.agents/` is tracked.
- Top-level area READMEs — copy `library/README.md`, `inputs/README.md`, `outputs/README.md`, `runs/README.md`, `scratch/README.md`, `scripts/README.md`, and `source/README.md` if missing and not exempted (skip `source/README.md` if `code` is exempted or the target uses another standard code directory like `src/` or `packages/`). Do not overwrite tailored READMEs, do not create on-demand folders (`outputs/review/`, `.agents/plans/archive/`) until they hold real files, and do not add empty placeholder files.
- `scripts/link-claude-skills.ps1` and `scripts/link-claude-skills.sh` — copy both verbatim from this template (skip if `claude-link` is exempted).
- `.agents/rules/manifest-structure.rule.md` — copy from this template (remove the template-scope quote, keep the code folder note accurate for the target, and omit sections for exempted capabilities/paths).
- `.agents/rules/routing.rule.md` — write a real discovery map pointing only to files that actually exist in the target repo, including `.agents/rules/template-sync.rule.md` under `Task → Rules`. Remove template-only rows (`template-bootstrap`, `template-update`, `create-github-repo`), exempted sections/rows, and template placeholder comments that no longer apply.
- `.agents/rules/terms.rule.md` — keep the non-exempt integrated layout and work-concept terms (`manifest`, `Claude skills link`, `ADR`, `library`, `raw inputs` / `inputs folder`, `task`, `epic`, `flow`, `run`, `gate`, `trigger`, `status`) and add the target's real domain terms. Remove the template-authoring role terms (`integrated template`, `coding template`, `workbench template`, `target repo`) unless the target needs them.
- `.agents/rules/template-sync.rule.md` — **mandatory on every target repo** (even when exemptions and protections are empty). Create it from the starter template in [`template-sync.md`](../template-update/template-sync.md), setting `source: manifest-integrated`, `last_synced_commit` to `git -C <template> rev-parse HEAD` (full 40-char SHA), `last_synced_date` to today (`YYYY-MM-DD`), any user-chosen `exempt_capabilities` and `exempt_paths`, and any initial `protected_files` (such as `merge_preserve` notes for a custom code folder like `src/` or tailored `AGENTS.md` mandates). If the target already has a `template-sync.rule.md`, preserve its exemptions/protections and update `last_synced_commit` and `last_synced_date`.
- Manifest folder READMEs — copy `rules/README.md`, `adr/README.md`, `reference/README.md`, `flows/README.md` (unless `flows` is exempted), `skills/README.md`, `personas/README.md`, `plans/README.md` (always when coding is included; skip if `code` is exempted), `findings/README.md`, and `learning/README.md` if missing and not exempted.
- `.agents/reference/setup.ref.md` — fill with the target's real prerequisites, runtime/build setup, external connectors, env-var names (never secret values), verify checks, and the `scripts/link-claude-skills` command for Claude Code (unless `claude-link` is exempted). Where details are not known yet, leave a brief, clearly marked `_(to be filled in)_` note instead of inventing fake tools.
- `.agents/reference/sdd-lifecycle.ref.md` — copy from this template whenever coding is included (skip if `code` is exempted), and route to it in `routing.rule.md`.
- `.agents/reference/testing-rule-guide.ref.md` — copy from this template whenever coding is included (skip if `code` is exempted), and route to it in `routing.rule.md` so a strong model and the user can author or revise `.agents/rules/testing.rule.md` directly inside the target repo.
- `.agents/reference/flow-lifecycle.ref.md` — copy from this template whenever flows are included (skip if `flows` is exempted), and route to it in `routing.rule.md`.
- `.agents/personas/` — copy `manifester.agent.md`, `plain-speaker.agent.md`, `delegator.agent.md`, and `off-leash.agent.md`; include `reviewer.agent.md` when coding is included. Respect `exempt_paths` and preserve existing target personas.
- `.agents/skills/` — copy all non-exempt **target-usable** skills from this template: `flow-`* and `explore` when flows are included, `sdd-*`, `debug-code`, `review-changes`, and `sanitise-code-refs` when coding is included, `pr-ready`, `pr-create`, and `pr-review` when PR skills are needed (`pr` is not exempted), `teach-me` unless `learning` is exempted, plus general target-usable skills such as `code-auto` (copied to coding and flows-only targets alike), `manifest-capture`, and `re-pitch`. Preserve custom target skills, but when migrating from a coding-template target follow [`coding-migration.md`](coding-migration.md#4-skill-disposition-retiring-superseded-coding-skills) to **retire** superseded coding-workflow skills (`grill-to-master`, `grill-to-spec`, `spec-to-plan`, `plan-to-criteria`, `implement-plan`, `wrap-up-plan`, `manager`) rather than keeping them alongside `sdd-`*, upgrade shared skills after checking for local edits, and either upgrade `pr-*` skills (if PR skills are needed) or retire them and exempt `pr`. **Never copy template-side workspace tools** (`template-bootstrap`, `template-update`, `create-github-repo`) into the target.
- `.agents/plans/backlog.plan.md` — always include whenever coding is included (skip if `code` is exempted), keeping the coding-backlog structure seeded with real open coding work from steps 4–5 if any (never invent fake items, and never list flows or operational work here).

**Produce as the target warrants (real content only, never template examples):**

- `.agents/rules/authority.rule.md` — create when the user gives real authority boundaries (what the agent may do alone, what needs approval gates, what it must never do), and add a row in `routing.rule.md`.
- `.agents/rules/data-handling.rule.md` — create when the user gives real sensitive-data, redaction, binary-output, or `runs/` tracking rules, and add a row in `routing.rule.md`.
- `.agents/rules/testing.rule.md` — for coding repos whose architecture and verification harnesses (integration, simulator, HIL/on-device, unit) are already concrete, collaborate with the user using a strong model following [`testing-rule-guide.ref.md`](../../reference/testing-rule-guide.ref.md) to draft a tailored testing policy and route to it under `Rules → Read when triggered` in `routing.rule.md`. For brand-new repos with no code or harnesses yet, leave it for later rather than writing generic boilerplate.
- `.agents/adr/NNNN-short-title.adr.md` — write one per real, already-settled architecture, policy, vendor/tool, threshold, or cadence choice (starting at `0001` or continuing existing numbering), keeping mechanics out of ADRs and listing each ADR in `routing.rule.md`.
- `.agents/reference/commands.ref.md` — create when the target has build/test/run/lint/migrate commands or its own project CLI commands, and list it in `routing.rule.md`.
- `.agents/reference/<topic>.ref.md` — proactively document real codebase subsystems (entry points, module wiring, interfaces, caveats), external systems, connectors, accounts, people, or facts extracted from `library/` (linking back to `library/`), and list each in `routing.rule.md` so future sessions can work from references first rather than re-reading raw code alone.
- `.agents/flows/<flow>.flow.md` — create only when migrating an existing repeatable procedure or when the user provided concrete steps (start at `draft` status, link to processed `reference/` docs or `library/` sources, and list in `routing.rule.md`). Do not write empty stub flows for rough ideas, and do not put flow ideas in `.agents/plans/backlog.plan.md`.
- `.agents/plans/<task>/` or `.agents/plans/<epic>/` — create only when migrating existing real coding specs/plans with user approval or when the user explicitly asks to open a task folder. Never open a `plans/<task>/` folder on your own.
- `.agents/findings/YYYY-MM-DD-topic.md` — migrate or record real dated investigations only.
- `THIRD_PARTY_NOTICES.md` — preserve or add required third-party notices if any copied template skill carries third-party attribution.

**Upgrade path specifics:** for an existing manifest, make the smallest set of changes that brings it into line with `manifest-structure.rule.md` — add missing core files, fix misplaced docs, repair suffixes and relative links, and fill obvious gaps. If upgrading legacy coding plans, rename former `*-initial.md` files to `*.initial.md`, `*.master.plan` files to `*.master.md`, legacy detailed plans to `*.planning.md`, and `*.manager.md` files to `*.auto.md`, move loose spec/plan/criteria files into `plans/<task>/` only with user confirmation, keep `backlog.plan.md` directly in `.agents/plans/`, and repair all affected links. List anything that needs human judgment instead of guessing.

**Never copy template-only files into the target:**

- `template-bootstrap`, `template-update`, `create-github-repo`
- This template's `README.md`, `LICENSE` (unless the user explicitly asks for a license), or local `tomorrow.txt`

### 8. Verify and Handle the Optional Claude Code Link

If the user uses Claude Code (or asks you to wire it up now), run the link script once from the **target repo root** (skip if the user does not use Claude Code, and simply note it in the summary):

- Windows: `.\scripts\link-claude-skills.ps1`
- macOS/Linux: `bash scripts/link-claude-skills.sh`

Then verify:

- `.agents/rules/template-sync.rule.md` exists, is listed in `.agents/rules/routing.rule.md`, and records the template's current `HEAD` commit SHA (`last_synced_commit`) and today's date (`last_synced_date`).
- No files, folders, skills, routing rows, terms, or `.gitignore` entries covered by `exempt_capabilities` or `exempt_paths` were created.
- When coding is included, the non-exempt coding files in the [capability catalog](../template-update/template-sync.md#canonical-capability-catalog) are present; when `code` is exempted, none were created.
- When `pr` is not exempted, `pr-ready`, `pr-create`, and `pr-review` are present and routed in `routing.rule.md`; when `pr` is exempted, none were created.
- Every file sits in the right folder with the right naming suffix from [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md), and no left-out folders (`.manifest/`, `.team_manifest/`, `.local_manifest/`, `decisions/`, `guides/`, `actions/`, etc.) were created.
- Every skill lives natively as a real folder at `.agents/skills/<name>/SKILL.md` (no junctions or symlinks inside `.agents/skills/`) with valid frontmatter (`name` matching folder), and **no flow** was placed in `.agents/skills/`.
- All internal relative links in `AGENTS.md`, `routing.rule.md`, and every created/edited manifest file resolve.
- No template-only files, template-authoring placeholders, or example domain text leaked into the target.
- `.gitignore` ignores the non-exempt required entries (`.claude/`, `/tomorrow.txt`, `scratch/*` with `!scratch/README.md`, and `inputs/*` with `!inputs/README.md`), and does **not** ignore `.agents/` (confirm with `git -C <target> check-ignore -v .agents/rules/routing.rule.md` returning no match).
- When migrating from a coding-template target, every migration check in [`coding-migration.md`](coding-migration.md#5-rewrite-stale-paths-remove-old-trees-and-verify) passes (no leftover `.team_manifest/` or `.local_manifest/`, no superseded coding skills alongside `sdd-*`, and no stale `.team_manifest/` / `.local_manifest/` / `guides/` / `sync-skill-links` / `planning-flow.ref.md` links in active files).
- No secret values or copied personal/financial data were written into `.agents/`.
- Existing accepted ADRs, `library/` originals, `runs/` records, and `.agents/learning/` records were preserved intact.
- No `plans/<task>/` folder was created without the user asking, and no flows or operational work were placed in `plans/`.

### 9. Report a Summary

Give the user a concise closing summary:

- Target path and path taken (Path A new/semi-empty vs. Path B existing, create vs. upgrade).
- Files created, updated, moved, merged, or deleted.
- Baseline template commit recorded in `.agents/rules/template-sync.rule.md`, plus any recorded exemptions or file protections.
- Rules, ADRs, references, flows, and coding backlog items seeded.
- Anything left as `_(to be filled in)_` or flagged for human review (for example, `authority.rule.md`, `data-handling.rule.md`, or `testing.rule.md` still to be defined, files kept in place, or sensitive files found in the repo).
- Next steps: point to the target's `.agents/reference/setup.ref.md` and remind them that if they use Claude Code (and did not exempt `claude-link`) they only need to run `scripts/link-claude-skills.ps1` (or `.sh`) once per clone.

## Decision Tree

```text
Workspace folders?
├─ Only template/hub folders open ........ STOP: ask user to add target repo
├─ Exactly two (template + target) ....... target = the other folder
└─ More than two / ambiguous ............. ASK which folder is the target

Target repo state?
├─ New, empty, or semi-empty (Path A) .... ASK about goal, code/flows/PR mix, systems, limits
└─ Existing with content (Path B) ........ READ repo → build disposition plan → ASK to confirm goal, code/flows/PR mix, moves, and gaps
    └─ Has existing manifest?
        ├─ No ............................ CREATE integrated manifest + move approved files + verify
        ├─ Yes (.agents/) ................ UPGRADE in place (preserve ADRs/records) + move approved files + verify
        ├─ Yes (.team_manifest/ + .local_manifest/) .. CONFIRM coding migration → follow coding-migration.md + verify
        └─ Yes (other layout) ............ CONFIRM migration to integrated layout → carry forward local content + verify
```

## Completion Checks

- Target has root `AGENTS.md`, `.gitignore` (with non-exempt required entries, never ignoring `.agents/`), `.agents/rules/template-sync.rule.md` (with `last_synced_commit` set to template `HEAD` and `last_synced_date` set to today, routed in `routing.rule.md`), `.agents/rules/manifest-structure.rule.md`, `.agents/rules/routing.rule.md`, `.agents/rules/terms.rule.md`, `.agents/reference/setup.ref.md`, and all non-exempt top-level area READMEs, Claude link scripts, manifest folder READMEs, personas, and target-usable skills, including the coding files when `code` is not exempted.
- No exempted capability, exempted path, template-only skill, or example placeholder was created.
- Every substantive file reflects the target's real business.
- Existing files were moved or deleted only with user approval, and no valuable content, accepted ADR, or protected record was lost.
- Relative links, suffixes, frontmatter, and unwrapped Markdown prose were verified.
- Summary lists changes, recorded template commit and exemptions, open items, and next steps.
