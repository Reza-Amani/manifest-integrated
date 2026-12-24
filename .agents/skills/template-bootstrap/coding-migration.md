# Migrating from a Coding-Template Manifest

Companion guide to [`SKILL.md`](SKILL.md) for target repositories that currently use the coding template (`manifest-template`) layout: `.team_manifest/`, `.local_manifest/`, and a gitignored `.agents/skills/` discovery shim.

Follow this guide alongside `SKILL.md` whenever Step 3 detects `.team_manifest/` and `.local_manifest/` in the target repo. Every command and edit below targets the **destination repo**, never this template repo.

## 1. Pre-Flight Detection and Solo-vs-Team Check

Before moving or deleting anything, inspect the target repo's existing manifest state:

1. **Check `.local_manifest` link type:**
   - **Real directory (`solo` coding target):** safe to migrate in place once the user confirms.
   - **Symbolic link (`team` coding target pointing to a private external repo):** **stop and confirm with the user first.** `manifest-integrated` is strictly a solo, single-tree layout where all of `.agents/` is tracked inside the target repo. Ask whether the user wants to convert this repo to a solo integrated repo (copying wanted files out of the symlink target and then removing **only the symlink**, never the external repo) or keep the repo on `manifest-template`.
2. **Inspect `.agents/`:** confirm what sits under `.agents/` and `.agents/skills/`. Normally `.agents/` holds only `skills/<name>` directory junctions (Windows) or symlinks (macOS/Linux) created by `.team_manifest/scripts/sync-skill-links.*`. If any **real** (non-link) files or folders exist under `.agents/`, inventory them and include them in the disposition plan before touching `.agents/`.
3. **Check `.local_manifest/scratch/`:** because it was gitignored, inspect whether it holds any untracked working files the user still needs before removing `.local_manifest/`.
4. **Confirm capabilities and exemptions:** a repo migrating from `manifest-template` already has coding, so `code` stays enabled. Ask in Step 5 whether the user wants **operational flows** (`flows`) or prefers a coding-only integrated repo (exempt `flows`, and optionally `library/**`, `inputs/**`, `outputs/**`, in `.agents/rules/template-sync.rule.md` so unused areas are not created), and whether **PR skills** (`pr-ready`, `pr-create`, `pr-review`) are needed (team projects need them; solo projects probably do not — exempt `pr` if retiring them).

Present the full file-disposition and skill-disposition plan to the user and get approval before executing Steps 2–5 below.

## 2. Safely Remove the `.agents/skills/` Shim and Un-Ignore `.agents/`

In a coding-template repo, `.agents/` is gitignored and `.agents/skills/<name>` holds junctions or symlinks pointing directly into `.local_manifest/skills/<name>` (and `.team_manifest/skills/<name>` in team repos). **Never run a recursive delete command (`rm -rf .agents`, naive `Remove-Item -Recurse`) while those links exist** — traversing a directory junction can delete the real skill directories before you migrate them.

Remove the shim safely in this exact order:

1. **Delete only the links inside `.agents/skills/` (never recurse into link targets):**

   Windows (PowerShell, run from the target repo root):

   ```powershell
   $shim = Join-Path (Get-Location) '.agents\skills'
   if (Test-Path -LiteralPath $shim) {
     foreach ($item in Get-ChildItem -LiteralPath $shim -Force) {
       if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
         [IO.Directory]::Delete($item.FullName, $false)
       }
     }
   }
   ```

   macOS / Linux (Bash, run from the target repo root):

   ```bash
   if [ -d .agents/skills ]; then
     for item in .agents/skills/* .agents/skills/.[!.]*; do
       [ -L "$item" ] && rm "$item"
     done
   fi
   ```

2. **Verify no links remain in `.agents/skills/`:** list `.agents/` and confirm only empty directories (or inventoried real folders you intend to keep) remain. Remove empty `.agents/skills/` and `.agents/` directories if nothing real is inside, or populate the real `.agents/` tree directly.
3. **Un-ignore `.agents/` in `.gitignore` (and `.ignore` if present):**
   - Remove `.agents/` (along with its coding-template shim comment), `.local_manifest/scratch/`, and (if previously a `team` repo) `.local_manifest/` from `.gitignore`.
   - If the target has a search-tool `.ignore` file whose `!.local_manifest/` / `!.agents/` entries existed only to traverse the old gitignored links, remove those obsolete entries (or remove `.ignore` if it becomes empty).
   - Merge the required non-exempt integrated `.gitignore` rules from [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md#ignore-rules) (`.claude/`, `/tomorrow.txt`, `scratch/*` + `!scratch/README.md`, `inputs/*` + `!inputs/README.md`).
4. **Verify `.agents/` is now trackable by Git:**

   ```bash
   git -C <target> check-ignore -v .agents/rules/routing.rule.md
   ```

   This command must produce no output (exit code `1`, meaning not ignored). If any `.gitignore` rule (including a nested or global pattern) still matches `.agents/`, fix it before moving files into `.agents/`.

## 3. Folder and File Mapping

Prefer `git mv` for tracked files so git history is preserved. For files copied out of a `team` repo's symlinked `.local_manifest/`, copy them as real files into `.agents/` and leave the external private repo intact.

| Coding-template source | Integrated destination | Migration action |
| --- | --- | --- |
| `.team_manifest/adr/*.adr.md` | `.agents/adr/NNNN-short-title.adr.md` | Preserve all real ADRs intact and keep existing numbers so cross-references and `Superseded by ADR-XXXX` stay valid. If any real ADR lacks a `NNNN-` prefix, propose numbering it cleanly and confirm. If `0000-record-architecture-decisions.adr.md` is uncustomized boilerplate, propose retiring it in favor of `.agents/adr/README.md` (if customized or referenced by other ADRs, keep it or merge custom rules with approval). Remove uncustomized `0001-example-layered-architecture.adr.md`. |
| `.team_manifest/guides/setup.md` | `.agents/reference/setup.ref.md` | Carry forward real prerequisites, dependencies, env-var names, and verification checks. Drop the old `sync-skill-links.*` shim section and include `scripts/link-claude-skills.*` (unless `claude-link` is exempted). |
| `.team_manifest/guides/commands.md` | `.agents/reference/commands.ref.md` | Carry forward real build, test, run, lint, migrate, and project CLI commands. Remove or update links to `actions/verify-docs-in-sync.md`. |
| `.team_manifest/guides/manifest-layout.md` | _(retire)_ | Replaced by `.agents/rules/manifest-structure.rule.md` and `.agents/reference/setup.ref.md`. Preserve any custom repo-specific layout notes before deleting. |
| `.team_manifest/guides/notes.md` | Triage into `adr/`, `reference/`, or `plans/backlog.plan.md` | Inspect real entries with the user: promote settled choices to `.agents/adr/`, lasting mechanics to `.agents/reference/<topic>.ref.md`, and open coding questions to `.agents/plans/backlog.plan.md`. Delete if still template examples. |
| Other `.team_manifest/guides/<topic>.md` | `.agents/reference/<topic>.ref.md` | Rename to `*.ref.md` and route in `routing.rule.md` (or convert to `.agents/flows/<topic>.flow.md` if it is a repeatable operational procedure and `flows` is not exempted). |
| `.local_manifest/reference/*.ref.md` (and `.team_manifest/reference/*.ref.md` if present) | `.agents/reference/*.ref.md` | Move all real subsystem and mechanics references intact. **Retire `planning-flow.ref.md`** in favor of integrated `.agents/reference/sdd-lifecycle.ref.md` (first check for local target customizations and surface any to the user). Remove uncustomized `example-subsystem.ref.md`. |
| `.team_manifest/rules/routing.rule.md` + `.local_manifest/rules/routing.rule.md` | `.agents/rules/routing.rule.md` | Merge both files into one single routing map. Keep every real target row (domain rules, ADRs, references, custom skills, personas, plans, findings, learning), rewrite paths to `.agents/...`, replace retired coding-skill rows with integrated `sdd-*` rows, drop retired `guides/` / `actions/` / `manifest-layout.md` / `planning-flow.ref.md` rows, and add `.agents/rules/template-sync.rule.md`. |
| `.team_manifest/rules/manifest-structure.rule.md` | `.agents/rules/manifest-structure.rule.md` | Replace with integrated's `manifest-structure.rule.md`, preserving any custom code-folder name (`src/`, `packages/`, etc.) and project-specific placement notes. |
| `.team_manifest/rules/terms.rule.md` | `.agents/rules/terms.rule.md` | Preserve all project domain terms verbatim. Drop two-tree and shim terms (`team manifest`, `local manifest`, `discovery shim`, `sync-skill-links`) and add the non-exempt integrated layout and work-concept terms. |
| Other `.team_manifest/rules/<category>.rule.md` | `.agents/rules/<category>.rule.md` | Move intact and rewrite any internal `.team_manifest/` or `.local_manifest/` paths to `.agents/`. |
| `.team_manifest/actions/verify-docs-in-sync.md` | _(retire)_ | Integrated handles doc/reference sync proactively in `AGENTS.md`, `sdd-implement`, and `sdd-wrapup`. Retire if uncustomized; if the target added custom checks, fold them into a rule, skill, or `commands.ref.md` with user approval. |
| Other `.team_manifest/actions/*.md` | `skills/`, `rules/`, `commands.ref.md`, or `flows/` | `actions/` is not used in integrated. Ask the user where each custom action belongs: a skill under `.agents/skills/<name>/SKILL.md`, a check in a rule or `commands.ref.md`, or (if operational and `flows` is not exempted) a flow in `.agents/flows/<name>.flow.md`. |
| `.team_manifest/backlog.plan.md` | `.agents/plans/backlog.plan.md` | Move intact, preserving all real open and completed coding backlog items. |
| `.team_manifest/todo.plan.md` (optional) | `.agents/plans/backlog.plan.md` or `tomorrow.txt` | If it contains real unchecked items, ask whether to merge them into `.agents/plans/backlog.plan.md` or gitignored root `tomorrow.txt`; delete if still an empty template placeholder. |
| `.local_manifest/plans/*` | `.agents/plans/*` | Move active tasks, epics, and `archive/` (skip uncustomized `example-epic/` and `example-feature.planning.md`). With user confirmation, move loose simple task files (`<task>.spec.md`, `<task>.planning.md`, `<task>.criteria.md`, `<task>.manager.md`) into `.agents/plans/<task>/`, rename `*-initial.md` to `*.initial.md`, `*.master.plan` to `*.master.md`, and active `*.manager.md` to `*.auto.md`, and fix relative links. Leave historical prose and paths inside `plans/archive/` untouched unless the user explicitly asks to rewrite them. |
| `.local_manifest/findings/*` | `.agents/findings/*` | Move all real dated investigations intact (skip uncustomized `example/`). |
| `.local_manifest/learning/*` | `.agents/learning/*` | Move all real `teach` session records intact without rewriting their content (skip uncustomized `example/`). |
| `.local_manifest/scratch/*` | `scratch/` | Ask the user whether to move any needed local working files to gitignored top-level `scratch/` or discard them before deleting `.local_manifest/`. |
| `.team_manifest/personas/*.agent.md` | `.agents/personas/*.agent.md` | Refresh shared personas (`manifester.agent.md`, `plain-speaker.agent.md`, `delegator.agent.md`, `off-leash.agent.md`, `reviewer.agent.md`) from integrated after checking for local customizations (ask before overwriting customized ones). Move any custom project personas intact and rewrite internal paths to `.agents/`. |
| `.team_manifest/scripts/sync-skill-links.*` | _(retire)_ → `scripts/link-claude-skills.*` | Delete `sync-skill-links.ps1` and `.sh` (unneeded with native `.agents/skills/`). Move any custom project helper scripts in `.team_manifest/scripts/` to top-level `scripts/`. Copy `scripts/link-claude-skills.ps1` and `.sh` to `scripts/` unless `claude-link` is exempted. |
| `.local_manifest/AGENTS.md` | _(retire)_ | Integrated has only root `AGENTS.md`. Before deleting, check for any personal or project mandates beyond the template boilerplate and carry them into root `AGENTS.md` or a domain rule. |
| Root `AGENTS.md` | Root `AGENTS.md` | Upgrade to integrated's `AGENTS.md` (single `.agents/` tree, no `.team_manifest/` / `.local_manifest/` / shim references), preserving the target's real purpose line, code-folder name, and all project-specific mandates. |

## 4. Skill Disposition (Retiring Superseded Coding Skills)

Do **not** blindly preserve every skill found in `.local_manifest/skills/` (or `.team_manifest/skills/`). Keeping superseded coding-template skills alongside integrated's `sdd-*` skills creates duplicate, conflicting workflows that still point at `.local_manifest/plans/`. Classify every existing skill into one of these five buckets and confirm the plan with the user:

| Bucket | Skills in coding-template targets | Action |
| --- | --- | --- |
| **1. Superseded coding-workflow skills** | `grill-to-master` (→ `sdd-epic`), `grill-to-spec` (→ `sdd-spec`), `spec-to-plan` (→ `sdd-plan`), `plan-to-criteria` (→ `sdd-criteria`), `implement-plan` (→ `sdd-implement`), `wrap-up-plan` (→ `sdd-wrapup`), `manager` (→ `sdd-auto`) | **Retire — do not copy into `.agents/skills/`.** First inspect each for target-specific customizations; if the user customized one, flag the custom behavior and ask whether to fold it into a repo rule, ADR, or a `merge_preserve` note on the replacement `sdd-*` skill before retiring the old folder. |
| **2. Template-side tools and uncustomized examples** | `apply-manifest-template`, `sync-manifest-template`, `migrate-manifest-layout`, `create-github-repo`, and uncustomized `example-add-module` | **Remove — do not copy into `.agents/skills/`.** (If `example-add-module` was adapted into a real project skill, treat it as Bucket 5.) |
| **3. Shared skills present in both templates** | `debug-agent` (renamed `debug-code` in integrated: install `debug-code` and remove the old `debug-agent` folder), `review-changes`, `re-pitch`, `sanitise-manifest`, `sanitise-adr`, `sanitise-ref` | **Upgrade to integrated's version** (which already uses `.agents/` paths and `template-sync.rule.md`). Inspect the target copy first; if it has real local customizations, ask whether to merge them (and record `merge_preserve` or `pinned` in `template-sync.rule.md`) or adopt integrated's version cleanly. |
| **4. Coding-template PR skills** | `pr-ready`, `pr-create`, `pr-review` | **Ask whether PR skills are needed** (team projects need them; solo projects probably do not). If **needed**, upgrade to integrated's `pr-ready`, `pr-create`, and `pr-review` (which use `.agents/` and top-level `scratch/pr-create/`), checking the target copies first for local customizations (ask whether to merge with `merge_preserve` / `pinned` or adopt integrated's version). If **not needed**, retire them and add `pr` to `exempt_capabilities` in `.agents/rules/template-sync.rule.md`. |
| **5. Custom project skills** | Any other skill authored for the target repo | **Preserve:** move into `.agents/skills/<name>/` (`git mv` when tracked), rewrite internal `.team_manifest/`, `.local_manifest/`, `guides/`, `actions/`, and retired-skill references to `.agents/...`, verify `SKILL.md` frontmatter `name` matches the folder name, and keep its row in `.agents/rules/routing.rule.md`. |

## 5. Rewrite Stale Paths, Remove Old Trees, and Verify

1. **Search for stale references** across the target repo (skip `.git/`, build outputs, binaries, and historical `.agents/plans/archive/` unless the user asked to touch archive files):
   - `.team_manifest/` and `.team_manifest\`
   - `.local_manifest/` and `.local_manifest\`
   - `sync-skill-links`
   - `guides/setup.md`, `guides/commands.md`, `guides/manifest-layout.md`, `guides/notes.md`, and `actions/verify-docs-in-sync.md`
   - `planning-flow.ref.md`
   - Active workflow instructions naming retired skills (`grill-to-master`, `grill-to-spec`, `spec-to-plan`, `plan-to-criteria`, `implement-plan`, `wrap-up-plan`, `manager`)
   Rewrite active links and instructions across `.agents/`, root `AGENTS.md`, `README.md`, scripts, `.vscode/`, and `.github/`. Leave historical prose in `plans/archive/`, `findings/`, `learning/`, and accepted `adr/` decisions intact (only fix broken relative links if needed, without silently altering accepted ADR decisions).
2. **Remove obsolete `.team_manifest/` and `.local_manifest/` directories** only after confirming every kept file has been moved or merged:
   - For a **`solo`** repo: delete the empty/obsolete `.team_manifest/` and `.local_manifest/` folders (via `git rm` / filesystem removal after confirmation).
   - For a **`team`** repo converting to solo: remove `.team_manifest/` normally, and remove **only the `.local_manifest` symlink** (`$lm = Get-Item -LiteralPath '.local_manifest' -Force; if ($lm.Attributes -band [IO.FileAttributes]::ReparsePoint) { [IO.Directory]::Delete($lm.FullName, $false) }` in PowerShell; `rm .local_manifest` in Bash) — **never recurse into the external private repo.**
3. **Run migration-specific verification** (in addition to `SKILL.md` Step 8):
   - Neither `.team_manifest/` nor `.local_manifest/` remains in the target repo.
   - `.agents/skills/` holds real directories (no leftover junctions or symlinks), and no superseded coding skills (`grill-to-*`, `spec-to-plan`, `plan-to-criteria`, `implement-plan`, `wrap-up-plan`, `manager`) remain alongside `sdd-*`.
   - `git -C <target> check-ignore -v .agents/rules/routing.rule.md` reports that `.agents/` is **not** ignored.
   - All real content from `guides/`, `actions/`, `.team_manifest/backlog.plan.md`, ADRs, references, personas, plans, findings, and learning records is accounted for in `.agents/` (or explicitly retired with user approval).
   - No stale `.team_manifest/`, `.local_manifest/`, `sync-skill-links`, `guides/`, or `planning-flow.ref.md` links remain in active files, and every link in the merged `.agents/rules/routing.rule.md` resolves.
