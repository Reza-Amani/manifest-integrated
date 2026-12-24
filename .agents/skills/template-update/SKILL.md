---
name: template-update
description: "Brings recent advances from this integrated template into an existing *target* solo repo's `.agents/`, scripts, and top-level scaffolding without undoing any changes the user applied to their manifest. Compares template history and structure against the target repo, applies clean structural, convention, persona, script, and skill updates surgically, skips template-only content, and asks the user with a clear recommendation whenever a logical conflict or ambiguity arises. Use when the user opens their repo alongside this template in one workspace and asks to \"update from the integrated template\", \"template-update\", \"bring in recent manifest updates\", \"update my manifest from the template\", or \"pull integrated-template changes\"."
---

# Template Update

Bring **recent structural, convention, script, persona, and skill advances** from this integrated template (`manifest-integrated`) into an existing target repo, while keeping every user customization and all real target content intact.

This is the counterpart to [`template-bootstrap`](../template-bootstrap/SKILL.md): that skill bootstraps a new or un-scaffolded repo; this one updates an existing integrated repo without undoing the user's work. The schema, capability catalog, and lifecycle rules for the target's sync policy file (`.agents/rules/template-sync.rule.md`) live in [`template-sync.md`](template-sync.md).

**Persona:** Run this skill as the [`manifester`](../../personas/manifester.agent.md) — plain English, smallest surgical edit, correct placement and links, and no hard-wrapped Markdown prose.

## When to Use

- Both this integrated template (`manifest-integrated`) and the target repo are open in the same workspace.
- The target repo already uses the integrated `.agents/` layout.
- This template has recent improvements the user wants to pull into the target.

Do **not** use this on a repo that has no `.agents/` manifest yet — use [`template-bootstrap`](../template-bootstrap/SKILL.md) instead. Do **not** use an ordinary update to convert a repo from another template layout (`.manifest/` or `.team_manifest/` + `.local_manifest/`); use [`template-bootstrap`](../template-bootstrap/SKILL.md) or a deliberate migration so local decisions and files are carried forward cleanly.

## Hard Rules

1. **Never edit this integrated template repo** (or any other open template repo). It is the read-only source.
2. **Enforce `.agents/rules/template-sync.rule.md` and always keep it present and current.** Read the target's `.agents/rules/template-sync.rule.md` first (see [`template-sync.md`](template-sync.md)). Never import, recreate, or add shared-file references for anything covered by `exempt_capabilities` or `exempt_paths`, never edit files listed under `protected_files.pinned`, and preserve `protected_files.merge_preserve` areas plus any `<!-- local:keep -->` blocks. If `.agents/rules/template-sync.rule.md` does not exist yet in the target, **create it** (and route to it in `routing.rule.md`). Before finishing any applied update, **mandatorily** update `last_synced_commit` to `git -C <template> rev-parse HEAD` and `last_synced_date` to today (`YYYY-MM-DD`).
3. **Never undo user changes to the target manifest.** Preserve the target's purpose wording, custom code folder name (`src/`, `packages/`, etc.), domain rules (`authority.rule.md`, `data-handling.rule.md`, `testing.rule.md`), accepted ADRs, references, flows, custom personas, custom skills, coding plans and backlog items, routing rows, and deliberate edits to shared files.
4. **Ask with a recommendation on every logical conflict or ambiguity.** If a template advance clashes with a user edit, an accepted ADR, a domain rule, or an existing flow or coding convention — or if you are not sure whether a difference is an intentional user customization or just an older copy of the template — **do not guess**. Explain the conflict, give your recommended resolution, and ask the user to choose.
5. **Make the smallest surgical edit.** Adapt each incoming change to fit the target's existing wording, tone, and relative links instead of overwriting whole files (except uncustomized scripts like `scripts/link-claude-skills.*` or brand-new target-usable skills).
6. **Never touch protected code or records.** Do not edit application code (`source/` or the target's code folder), `library/` originals, `inputs/` data, `runs/` records or carry-over state, `outputs/`, or `.agents/learning/` records.
7. **Respect flow safety.** Never change what a flow does (its steps, inputs, gates, checks, trigger, or status) without explicit user agreement, and never edit a flow while a run is in progress.
8. **Respect `plans/` discipline.** Never open a `.agents/plans/<task>/` folder on your own, and never put flows or operational work in `plans/`.
9. **Never edit through `.claude/skills`.** Skills live natively in `.agents/skills/`; adding, renaming, or removing a skill there needs no link rebuild. Only update `scripts/link-claude-skills.*` when the script itself improved, and run it only if the user's `.claude/skills` link is missing or broken.
10. **Never recreate folders left out of an integrated repo** (`.manifest/`, `.team_manifest/`, `.local_manifest/`, `.local_manifest/AGENTS.md`, `.manifest/AGENTS.md`, `decisions/`, `guides/`, `actions/`, a `.agents/skills/` junction shim or `sync-skill-links.*`, `.manifest/scripts/`, top-level `flows/`, `inbox/`, `state/`, backlog at the manifest root, or `.agents/scratch/`).

## Procedure

Copy this checklist into your working notes and track progress:

```text
Task progress:
- [ ] 1. Identify source and target repos, read target's `template-sync.rule.md` (if present), and check target git status
- [ ] 2. Scope incoming template commits from `last_synced_commit..HEAD` (or fallback deep sync if missing/requested)
- [ ] 3. Map non-exempt shared structural files, scripts, personas, folder READMEs, and skills by role
- [ ] 4. Classify every diff using exemptions, `protected_files`, and 3-way check against `last_synced_commit`
- [ ] 5. Ask the user to resolve any logical conflicts, ambiguities, or new exemptions/pins (with recommendations)
- [ ] 6. Apply approved updates surgically and mandatorily create/update `.agents/rules/template-sync.rule.md` (`last_synced_commit` + `last_synced_date`)
- [ ] 7. Verify diff, links, rules, sync policy, and optional Claude link; report a concise summary
```

### 1. Identify the Two Repos and Read the Sync Policy

- **Source:** this integrated template repo (`manifest-integrated`, read-only).
- **Target:** the user's solo repo with `.agents/`. If more than two workspace folders are open (for example, alongside `manifests-hub` or sibling templates) or the target is ambiguous, **ask the user** before proceeding. If only template or hub folders are open, stop and ask the user to add the target repo to the workspace.
- If the target has no `.agents/` manifest yet (or uses a different template layout such as `.manifest/` or `.team_manifest/` + `.local_manifest/`), stop and direct the user to [`template-bootstrap`](../template-bootstrap/SKILL.md).
- Read [`template-sync.md`](template-sync.md) and the target's `.agents/rules/template-sync.rule.md`. If `.agents/rules/template-sync.rule.md` does not exist yet in the target, note that you must create it in Step 6 (and add its row in `.agents/rules/routing.rule.md`).
- Run `git -C <target> status --short` so you see any uncommitted user work and preserve it.

### 2. Scope Incoming Updates from `last_synced_commit`

Use `last_synced_commit` from the target's `.agents/rules/template-sync.rule.md` to find the exact number and list of template commits to review:

```bash
git -C <template> rev-parse HEAD
git -C <template> cat-file -e <last_synced_commit>^{commit}
git -C <template> rev-list --count <last_synced_commit>..HEAD
git -C <template> log --oneline <last_synced_commit>..HEAD
git -C <template> show <commit> --name-status
git -C <template> show <commit> -- <path>
```

- **When `last_synced_commit` is valid and reachable:** walk through all commits in `<last_synced_commit>..HEAD` (whether that is 1 commit or 60). If the count is `0` and the user did not request a deep sync, a new exemption/pin, or un-exempting a previously skipped item, tell the user the target is already up to date at `<last_synced_commit>` and stop cleanly.
- **When `template-sync.rule.md` is missing, `last_synced_commit` is blank or unreachable, or the user asks for a deep sync:** inspect recent template history (`git -C <template> log --oneline -30`) **and** compare all non-exempt shared files directly across both repos by role (Step 3). Always distinguish true template advances from template-only content and target-specific edits.
- **When the user un-exempts an item** (removed a capability or path from `exempt_capabilities` / `exempt_paths` and asks to bring it in): run a targeted deep comparison for that capability or path even though its template files predate `last_synced_commit`.

If the target repo already has a change (or a more advanced local version), skip it.

### 3. Map Common Structural Files by Role

Inspect and compare these counterparts between source and target, skipping any folder, skill, persona, script, or file covered by `exempt_capabilities` or `exempt_paths` in `.agents/rules/template-sync.rule.md` (see the capability and path tables in [`template-sync.md`](template-sync.md)):

- Root `AGENTS.md` — sync structural and rule updates while keeping the target's purpose sentence, code folder name, and any target-specific mandates (and omitting mentions of exempted capabilities/paths).
- `.gitignore` — sync missing integrated ignore entries (`.claude/`, `/tomorrow.txt`, `scratch/*` with `!scratch/README.md`, `inputs/*` with `!inputs/README.md`) unless covered by an exemption; preserve target choices (such as whether `runs/` is ignored and language-specific patterns).
- Top-level area READMEs (`source/README.md` if the target uses `source/`, `scripts/README.md`, `library/README.md`, `inputs/README.md`, `outputs/README.md`, `runs/README.md`, `scratch/README.md`), skipping any exempted area.
- `scripts/link-claude-skills.ps1` and `scripts/link-claude-skills.sh` — copy whole files if `claude-link` is not exempted and the target has not customized them; if customized in the target, treat as a conflict (Step 4).
- `.agents/rules/manifest-structure.rule.md` — layout, naming suffixes, placement, left-out folders, and ignore conventions (preserving any target code-folder adaptation and omitting exempted capabilities/paths).
- `.agents/rules/routing.rule.md` — sync routing discipline, section headings, and rows for newly added shared files; keep existing target rows intact and omit exempted sections/rows.
- `.agents/rules/terms.rule.md` — integrated layout and work-concept terms only (omitting terms for exempted capabilities/paths); preserve all target domain terms and keep template-authoring role terms omitted unless the target uses them.
- `.agents/rules/template-sync.rule.md` — target-owned policy and sync state (create if missing; update `last_synced_commit`, `last_synced_date`, and any user-approved exemption/protection changes in Step 6).
- Manifest folder READMEs (`rules/README.md`, `adr/README.md`, `reference/README.md`, `flows/README.md`, `skills/README.md`, `personas/README.md`, `plans/README.md`, `findings/README.md`, `learning/README.md`), skipping any exempted folder.
- `.agents/reference/setup.ref.md` — sync only the shared Claude Code skills-link snippet (unless `claude-link` is exempted) and generic setup guidance; leave the target's real prerequisites, connectors, credentials, and verify checks untouched.
- `.agents/reference/sdd-lifecycle.ref.md` — sync SDD workflow updates unless `code` is exempted.
- `.agents/reference/testing-rule-guide.ref.md` — sync testing-policy authoring guide updates unless `code` is exempted (never overwrite the target's own `.agents/rules/testing.rule.md`).
- `.agents/reference/flow-lifecycle.ref.md` — sync flow lifecycle updates unless `flows` is exempted.
- `.agents/personas/` — `manifester.agent.md`, `plain-speaker.agent.md`, `delegator.agent.md`, `off-leash.agent.md`, `reviewer.agent.md` (unless `code` is exempted), and any other non-exempt shared personas.
- `.agents/skills/` — non-exempt target-usable skills, including `flow-*` and `explore` unless `flows` is exempted, `sdd-*`, `debug-code`, `review-changes`, and `sanitise-code-refs` unless `code` is exempted, `pr-*` (`pr-ready`, `pr-create`, `pr-review`) unless `pr` is exempted, and `teach-me` unless `learning` is exempted.
- `.agents/plans/backlog.plan.md` — header/rule wording updates only if `code` is not exempted; never touch real backlog items.
- `THIRD_PARTY_NOTICES.md` — add or update attribution only if syncing an adapted third-party skill that requires it.

### 4. Classify Each Change — Bring, Skip, or Ask

First apply `.agents/rules/template-sync.rule.md`:

- **Exempted (`exempt_capabilities` or `exempt_paths`):** skip automatically, including any shared-file hunks or ripple effects that only exist for that capability or path.
- **Pinned (`protected_files.pinned`):** skip editing completely. If the template made a notable upstream change to a pinned file, note it for the closing summary so the user can review it voluntarily.
- **Preserved (`protected_files.merge_preserve` or `<!-- local:keep -->` blocks):** keep the documented local edits or fenced blocks untouched; if an incoming template advance overlaps them, classify as **Ask**.
- **3-way check for unregistered customizations:** whenever `last_synced_commit` is valid and a non-pinned shared file changed in the template between `last_synced_commit` and `HEAD`, compare the target's current file against the baseline template copy (`git -C <template> show <last_synced_commit>:<path>`). If the target differs from that baseline in a way not explained by standard target adaptations (purpose line, code folder name, routing rows, domain terms, exemptions), treat it as an unregistered local customization and classify as **Ask** rather than overwriting.

Use this table to classify every remaining difference:

| Bring across cleanly (logical integrated progress, no conflict) | Skip (template-only, exempted, pinned, or target-specific) | Ask the user with a recommendation (logical conflict or ambiguity) |
| --- | --- | --- |
| New non-exempt folder types, naming suffixes, placement rules, or lifecycle conventions | Anything matched by `exempt_capabilities` or `exempt_paths` (including future `flow-*`, `sdd-*`, or `pr-*` skills and shared-file ripples) | A template rule or convention conflicts with an accepted ADR or target domain rule (`authority.rule.md`, `data-handling.rule.md`, `testing.rule.md`) |
| New non-exempt target-usable skills (flow, coding/`sdd-*`, PR/`pr-*`, manifest, debugging, or review skills) | Files listed under `protected_files.pinned` (mention notable upstream changes in the summary only) | A shared file (rule, persona, skill, README, or script) has **both** a new template advance **and** local user edits (listed in `merge_preserve` or detected by the 3-way check) that touch overlapping logic |
| Improvements to existing unmodified, non-pinned shared skills, personas, or folder READMEs | Template-side workspace tools (`template-bootstrap`, `template-update`, `create-github-repo`), template `README.md`, `LICENSE`, local `tomorrow.txt`, and template-only placeholders | Unsure whether a target difference is an intentional customization or an outdated copy of the template |
| `scripts/link-claude-skills.*` fixes (unless `claude-link` is exempted) and required non-exempt `.gitignore` entries | Target's real ADRs, references, flows, coding plans, backlog items, findings, learning records, `source/`, `library/`, `inputs/`, `outputs/`, `runs/` | Adopting a new convention would require renaming, moving, or rewriting existing target files, plans, or flows |
| Integrated layout/work-concept terms in `terms.rule.md` (for non-exempt capabilities), routing discipline wording, and required third-party attribution for copied skills | Changes the target already has or improved upon locally, and template-authoring role terms on a target that omitted them | A newly added template skill overlaps with a custom skill the target already has, or belongs to a newly added optional capability (such as `pr` on a solo repo bootstrapped before `pr` existed) where the user might prefer to exempt the capability or item permanently |

### 5. Resolve Logical Conflicts with the User

Before editing any conflicting or ambiguous file, present each conflict clearly to the user:

1. **What advanced in the template** (concise summary and template file path).
2. **What is in the target today** (and why it conflicts or looks like a user customization).
3. **Clear options**, such as:
   - Merge both (and optionally add the preserved area to `protected_files.merge_preserve`),
   - Keep the target's version as-is and **add the file to `protected_files.pinned`** (so future syncs stop asking),
   - Adopt the template's version, or
   - **Exempt this item permanently** (add it to `exempt_capabilities` or `exempt_paths` in `.agents/rules/template-sync.rule.md`).
4. **Your recommendation and why**, favoring safety and preserving the user's intent.

Use `AskQuestion` when available (with your recommended option first and marked `(Recommended)`), or numbered items in chat. Wait for the user's decision on those items before editing the affected files.

### 6. Apply Surgically and Update `template-sync.rule.md`

- Apply all non-conflicting advances and the user's chosen conflict resolutions in the **target** repo only.
- Match the target's existing tone, phrasing, code-folder name, and relative link style, and keep Markdown prose unwrapped.
- Add routing rows in `.agents/rules/routing.rule.md` for newly added non-exempt target-usable skills, personas, rules, and references, while preserving every existing target row.
- Strip or omit any incoming snippet, term, `.gitignore` line, or link that references an exempted capability or path (or an optional file the target does not have yet) rather than leaking exempted features or leaving broken links.
- Keep existing target ADRs, domain rules, references, flows, coding plans, backlog items, domain terms, `pinned` files, and `<!-- local:keep -->` blocks intact.
- Do not copy template-only wording, template-only skills, or example placeholders.
- **Mandatory sync-policy update:**
  1. If `.agents/rules/template-sync.rule.md` does not exist yet in the target, create it using the starter template in [`template-sync.md`](template-sync.md) and add a routing row for it under `Task → Rules` in `.agents/rules/routing.rule.md`.
  2. Record any new `exempt_capabilities`, `exempt_paths`, `protected_files.pinned`, or `protected_files.merge_preserve` decisions the user made during this run (and if the user asked to remove now-exempted files, delete them and clean up affected links).
  3. Set `last_synced_commit` to the template's current full SHA (`git -C <template> rev-parse HEAD`) and `last_synced_date` to today's ISO date (`YYYY-MM-DD`). Only skip updating these two fields if the user aborted the update before any changes were applied.

### 7. Verify and Report

- **Review the diff:** run `git -C <target> diff` and `git -C <target> status --short` to confirm no user edits, ADRs, domain rules, flows, coding plans, `pinned` files, or `<!-- local:keep -->` blocks were accidentally undone.
- **Check integrity:**
  - `.agents/rules/template-sync.rule.md` exists, is listed in `.agents/rules/routing.rule.md`, and records the template's current `HEAD` SHA in `last_synced_commit` and today's date in `last_synced_date`.
  - No files, skills, routing rows, terms, or `.gitignore` entries covered by `exempt_capabilities` or `exempt_paths` were created or reintroduced.
  - All edited and added files have working relative links, correct naming suffixes, valid skill frontmatter (`name` matching folder), and unwrapped Markdown prose.
  - No protected code or records (`source/`, `library/`, `inputs/`, `runs/`, `outputs/`, `.agents/learning/`) were modified.
  - No flows were placed in `.agents/skills/`, no left-out folders were created, and no template-only files or secrets were introduced.
  - If the target has a documentation check script or generated index, run read-only checks or remind the user to regenerate it.
- **Claude Code link note:** `.agents/skills/` is the native skill directory, so skill updates need no link rebuild. Unless `claude-link` is exempted, if `scripts/link-claude-skills.*` was updated and the target already uses `.claude/skills`, verify the link still points to `.agents/skills/` (or remind Claude Code users to run the script once if `.claude/skills` is missing).
- **Report a concise summary:**
  - Commit range synced (how many template commits from previous `last_synced_commit` to new `HEAD`, or deep-sync baseline if `template-sync.rule.md` was just created).
  - Advances brought across (with file paths).
  - Conflicts discussed and how each was resolved (including any newly added exemptions, `pinned`, or `merge_preserve` entries).
  - Template changes deliberately skipped (template-only, exempted, or `pinned` — briefly noting any notable upstream changes to `pinned` files so the user can inspect them if desired).
  - Verification results and any follow-up actions for the user.

## Decision Heuristic

Ask of every template diff: *"Is this a general advance that makes any integrated repo better, or is it content about this template itself / specific to the target?"* Only general integrated advances cross over. Then ask: *"Does this undo or clash with something the user changed in the target?"* If yes — or if unsure — stop and ask the user with a clear recommendation.
