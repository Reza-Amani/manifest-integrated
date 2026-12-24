# Template Sync Policy Specification

This note defines the format, capability catalog, and lifecycle rules for a target repository's `.agents/rules/template-sync.rule.md`. Both [`template-bootstrap`](../template-bootstrap/SKILL.md) and [`template-update`](SKILL.md) read and maintain it.

## Purpose and Placement

Every target repository bootstrapped from `manifest-integrated` must keep a tracked **`.agents/rules/template-sync.rule.md`** file and route to it from `.agents/rules/routing.rule.md`.

It lives under `.agents/rules/` because exemptions and file locks are binding repo-wide rules, not passive notes: `template-update`, `template-bootstrap`, `sanitise-manifest`, and `manifest-capture` all obey them, while keeping `.agents/` strictly within the nine folders defined in [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md).

- **`template-bootstrap`** must always create `.agents/rules/template-sync.rule.md` and record the template's current `HEAD` commit.
- **`template-update`** must create `.agents/rules/template-sync.rule.md` if missing, use `last_synced_commit` to scope incoming changes and detect local customizations, and always update `last_synced_commit` and `last_synced_date` before finishing.
- **Target-side work at any time** (directly or via `manifest-capture`) may add or remove exemptions and file protections without having `manifest-integrated` open. Target-side edits must never change `last_synced_commit` or `last_synced_date`.

## YAML Frontmatter Schema

`.agents/rules/template-sync.rule.md` starts with YAML frontmatter holding machine-clear policy and sync state:

```yaml
---
source: manifest-integrated
last_synced_commit: <full-40-char-sha>
last_synced_date: YYYY-MM-DD

exempt_capabilities: []
exempt_paths: []

protected_files:
  pinned: []
  merge_preserve: []
---
```

### Field Reference

| Field | Required | Meaning |
| --- | --- | --- |
| `source` | Yes | Upstream template repository name (`manifest-integrated`). |
| `last_synced_commit` | Yes | Full 40-character commit SHA from `git -C <template> rev-parse HEAD` at the last completed bootstrap or update. Mandatory; updated on every completed `template-bootstrap` or `template-update`. |
| `last_synced_date` | Yes | ISO date (`YYYY-MM-DD`) of the last completed bootstrap or update. |
| `exempt_capabilities` | Yes (may be `[]`) | List of canonical capability names from the Capability Catalog below. Exempts both current and future template items belonging to each capability, plus their shared-file ripple effects. |
| `exempt_paths` | Yes (may be `[]`) | List of repo-relative file paths or glob patterns (such as `library/**`, `inputs/**`, `outputs/**`, `.agents/skills/re-pitch/**`, `.agents/personas/delegator.agent.md`, or `tomorrow.txt`) excluded from bootstrap and future updates. |
| `protected_files.pinned` | Yes (may be `[]`) | List of `{ path, reason }` entries for files `template-update` must never modify. When the template makes a notable upstream change to a pinned file, `template-update` leaves the file untouched and mentions the upstream change in its closing summary. |
| `protected_files.merge_preserve` | Yes (may be `[]`) | List of `{ path, preserve }` entries for shared files where `template-update` may still apply unrelated template advances surgically, while keeping the described local customizations intact and asking before touching overlapping logic. |

### Optional Inline Preservation Fence

Inside shared Markdown files (such as `AGENTS.md`, `manifest-structure.rule.md`, or `terms.rule.md`), a target repo may wrap local custom blocks in HTML comment markers:

```markdown
<!-- local:keep -->
...local content that template-update must never overwrite or remove...
<!-- /local:keep -->
```

`template-update` must leave everything inside a `<!-- local:keep -->` block untouched unless the user explicitly approves changing it.

## Canonical Capability Catalog

Use these exact names under `exempt_capabilities`. Exempting a capability covers both existing files and any future files matching the capability's pattern, along with the shared-file references listed below.

| Capability | Files and skills exempted | Shared-file ripple effects skipped or removed |
| --- | --- | --- |
| `flows` | `.agents/flows/**`, `runs/**`, `.agents/skills/flow-*` (current and future), `.agents/skills/explore/**`, `.agents/reference/flow-lifecycle.ref.md` | Flow section and rows in `routing.rule.md` (including `explore` and `flow-lifecycle.ref.md`); `flow`, `run`, `gate`, `trigger`, and `status` terms in `terms.rule.md`; `runs/` and flow mentions in `AGENTS.md`, `manifest-structure.rule.md`, and `outputs/review/` |
| `code` | `source/**` (or the target's code folder), `.agents/plans/**` (including `backlog.plan.md`), `.agents/skills/sdd-*` (current and future), `.agents/skills/debug-code/**`, `.agents/skills/review-changes/**`, `.agents/skills/sanitise-code-refs/**`, `.agents/personas/reviewer.agent.md`, `.agents/reference/sdd-lifecycle.ref.md`, `.agents/reference/testing-rule-guide.ref.md` | Code-folder mention and backlog/plans bullets in `AGENTS.md`; `source/` and `plans/` sections and placement rules in `manifest-structure.rule.md`; `Plans` section and routing rows for the covered skills, persona, and references; `testing.rule.md` mentions in `rules/README.md`, `manifest-structure.rule.md`, and `routing.rule.md`; `task` and `epic` terms in `terms.rule.md`; code-only setup boilerplate |
| `pr` | `.agents/skills/pr-*` (currently `pr-ready`, `pr-create`, `pr-review`, and future `pr-*` skills) | `pr-*` skill rows in `routing.rule.md` |
| `learning` | `.agents/learning/**`, `.agents/skills/teach-me/**` | Learning row in `routing.rule.md`; `learning/` section and placement rule in `manifest-structure.rule.md`; `teach-me` row in `THIRD_PARTY_NOTICES.md` |
| `findings` | `.agents/findings/**` | Findings row in `routing.rule.md`; `findings/` section and placement rule in `manifest-structure.rule.md` |
| `claude-link` | `scripts/link-claude-skills.ps1`, `scripts/link-claude-skills.sh` | `.claude/` entry in `.gitignore`; `Claude skills link` term in `terms.rule.md`; Claude link notes in `AGENTS.md`, `manifest-structure.rule.md`, and `setup.ref.md` |

`code-auto` belongs to no capability, so exempting `code` or `flows` keeps it: flows-only repos use it for small scripts, keeping its task folders under `scripts/<task>/`. Keep the `scripts/<task>/` notes in `manifest-structure.rule.md` and `scripts/README.md` even when `code` is exempted. Exempt the skill alone with `.agents/skills/code-auto/**` under `exempt_paths`.

## Individual Top-Level Paths (`exempt_paths`)

Top-level work areas (`library/`, `inputs/`, `outputs/`) are exempted **individually** under `exempt_paths` rather than as one bundle, so a repo can keep one and drop another. When exempted, skip both the folder and its shared-file ripple effects:

| Path pattern | Ripple effects skipped or removed |
| --- | --- |
| `library/**` | `library/README.md`; `library` term in `terms.rule.md`; `library/` mentions in `AGENTS.md` and `manifest-structure.rule.md` |
| `inputs/**` | `inputs/README.md`; `inputs/*` and `!inputs/README.md` in `.gitignore`; `raw inputs` / `inputs folder` term in `terms.rule.md`; `inputs/` mentions in `AGENTS.md` and `manifest-structure.rule.md` |
| `outputs/**` | `outputs/README.md`; `outputs/` and `outputs/review/` mentions in `AGENTS.md` and `manifest-structure.rule.md` |
| `scratch/**` | `scratch/README.md`; `scratch/*` and `!scratch/README.md` in `.gitignore`; `scratch/` mentions in `AGENTS.md` and `manifest-structure.rule.md` |
| `tomorrow.txt` | `/tomorrow.txt` in `.gitignore`; `tomorrow.txt` entry in `manifest-structure.rule.md` |
| `.agents/skills/<name>/**` or `.agents/personas/<role>.agent.md` | The named skill or persona and its row in `routing.rule.md`. If `reviewer.agent.md` alone is exempted, also omit the optional persona references in `review-changes` and `sdd-lifecycle.ref.md`; keep their read-only review behavior. `explore` and `sdd-explore` depend on `off-leash.agent.md`; warn the user before exempting it while either skill stays. |

## Starter Template for Target Repos

When `template-bootstrap` or `template-update` creates `.agents/rules/template-sync.rule.md` in a target repo, use this structure (filling in the real commit SHA, date, exemptions, and protections):

```markdown
---
source: manifest-integrated
last_synced_commit: <full-40-char-sha>
last_synced_date: YYYY-MM-DD

exempt_capabilities: []
exempt_paths: []

protected_files:
  pinned: []
  merge_preserve: []
---

# Template Sync Policy

This file governs how this repository syncs with `manifest-integrated`. `template-bootstrap`, `template-update`, `sanitise-manifest`, and `manifest-capture` must follow it.

## How to update this policy

- **Exempt a capability** (covers current and future template files plus shared-file references): add one of `flows`, `code` (includes the code folder, plans, SDD workflow, debugging and review skills, and reviewer persona), `pr` (PR readiness, creation, and review skills — typically needed for team projects, exempted for solo projects), `learning` (the `teach-me` skill and its workspaces), `findings`, or `claude-link` to `exempt_capabilities`.
- **Exempt individual items:** add repo-relative paths or globs (such as `library/**`, `inputs/**`, `outputs/**`, `.agents/skills/<name>/**`, `.agents/personas/<role>.agent.md`, or `tomorrow.txt`) to `exempt_paths`.
- **Protect customized files:** add `{ path, reason }` under `protected_files.pinned` to make a file hands-off for syncs, or `{ path, preserve }` under `protected_files.merge_preserve` to keep local edits while still taking unrelated template advances. You may also wrap local prose blocks in `<!-- local:keep --> ... <!-- /local:keep -->`.
- **Do not hand-edit `last_synced_commit` or `last_synced_date`.** Only `template-bootstrap` and `template-update` update them.

## Local Notes

_(Optional short notes on why specific exemptions or file protections exist.)_
```

## Lifecycle Rules

1. **Bootstrap (`template-bootstrap`):** Ask the user which capabilities or paths to exempt, skip creating them and their ripple effects, and create `.agents/rules/template-sync.rule.md` with `last_synced_commit` set to the template's `HEAD` SHA and `last_synced_date` set to today. Add a routing row in `.agents/rules/routing.rule.md`.
2. **Ad-hoc local changes:** At any time, a user working in the target repo may ask to exempt an item or pin/preserve a customized file. Update `.agents/rules/template-sync.rule.md` directly (and if the user asks to remove now-exempted files, delete them and clean up dead links in `routing.rule.md` and `manifest-structure.rule.md`). Leave `last_synced_commit` and `last_synced_date` unchanged.
3. **Sync (`template-update`):**
   - Read `.agents/rules/template-sync.rule.md` first (or plan to create it if missing).
   - Use `git -C <template> rev-list --count <last_synced_commit>..HEAD` and `git -C <template> log --oneline <last_synced_commit>..HEAD` to determine the exact commits to review. Fall back to recent history plus deep tree comparison if the file is missing, the commit is unreachable, or the user requests a deep sync.
   - Skip all incoming files, skills, and shared-file hunks covered by `exempt_capabilities` or `exempt_paths`.
   - Never edit `pinned` files; mention notable upstream changes to them in the closing summary.
   - For non-pinned shared files that changed in the template since `last_synced_commit`, run a 3-way check against `git -C <template> show <last_synced_commit>:<path>` to detect unregistered local edits before applying changes.
   - If the user asks during sync to exempt an incoming item or pin/preserve a file, record it in `.agents/rules/template-sync.rule.md` in the same run.
   - **Un-exempting:** If the user removes an entry from `exempt_capabilities` or `exempt_paths` and wants it imported, run a targeted deep comparison for that capability or path even though its template files predate `last_synced_commit`.
   - Before finishing any applied update, **mandatorily** update `last_synced_commit` to `git -C <template> rev-parse HEAD` and `last_synced_date` to today.
4. **Local hygiene (`sanitise-manifest`):** Read `.agents/rules/template-sync.rule.md` when present and treat exempted capabilities and paths as intentionally absent rather than missing scaffolding.
