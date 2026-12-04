---
name: template-update
description: "Brings recent advances from this integrated template into an existing *target* solo repo's `.agents/`, scripts, and top-level scaffolding without undoing any changes the user applied to their manifest. Compares template history and structure against the target repo, applies clean structural, convention, persona, script, and skill updates surgically, skips template-only content, and asks the user with a clear recommendation whenever a logical conflict or ambiguity arises. Use when the user opens their repo alongside this template in one workspace and asks to \"update from the integrated template\", \"template-update\", \"bring in recent manifest updates\", \"update my manifest from the template\", or \"pull integrated-template changes\"."
---

# Template Update

Bring **recent structural, convention, script, persona, and skill advances** from this integrated template (`manifest-integrated`) into an existing target repo, while keeping every user customization and all real target content intact.

This is the counterpart to [`template-bootstrap`](../template-bootstrap/SKILL.md): that skill bootstraps a new or un-scaffolded repo; this one updates an existing integrated repo without undoing the user's work.

**Persona:** Run this skill as the [`manifester`](../../personas/manifester.agent.md) — plain English, smallest surgical edit, correct placement and links, and no hard-wrapped Markdown prose.

## When to Use

- Both this integrated template (`manifest-integrated`) and the target repo are open in the same workspace.
- The target repo already uses the integrated `.agents/` layout.
- This template has recent improvements the user wants to pull into the target.

Do **not** use this on a repo that has no `.agents/` manifest yet — use [`template-bootstrap`](../template-bootstrap/SKILL.md) instead. Do **not** use an ordinary update to convert a repo from another template layout (`.manifest/` or `.team_manifest/` + `.local_manifest/`); use [`template-bootstrap`](../template-bootstrap/SKILL.md) or a deliberate migration so local decisions and files are carried forward cleanly.

## Hard Rules

1. **Never edit this integrated template repo** (or any other open template repo). It is the read-only source.
2. **Never undo user changes to the target manifest.** Preserve the target's purpose wording, custom code folder name (`src/`, `packages/`, etc.), domain rules (`authority.rule.md`, `data-handling.rule.md`), accepted ADRs, references, flows, custom personas, custom skills, coding plans and backlog items, routing rows, and deliberate edits to shared files.
3. **Ask with a recommendation on every logical conflict or ambiguity.** If a template advance clashes with a user edit, an accepted ADR, a domain rule, or an existing flow or coding convention — or if you are not sure whether a difference is an intentional user customization or just an older copy of the template — **do not guess**. Explain the conflict, give your recommended resolution, and ask the user to choose.
4. **Make the smallest surgical edit.** Adapt each incoming change to fit the target's existing wording, tone, and relative links instead of overwriting whole files (except uncustomized scripts like `scripts/link-claude-skills.*` or brand-new target-usable skills).
5. **Never touch protected code or records.** Do not edit application code (`source/` or the target's code folder), `library/` originals, `inputs/` data, `runs/` records or carry-over state, `outputs/`, or `.agents/learning/` records.
6. **Respect flow safety.** Never change what a flow does (its steps, inputs, gates, checks, trigger, or status) without explicit user agreement, and never edit a flow while a run is in progress.
7. **Respect `plans/` discipline.** Never open a `.agents/plans/<task>/` folder on your own, and never put flows or operational work in `plans/`.
8. **Never edit through `.claude/skills`.** Skills live natively in `.agents/skills/`; adding, renaming, or removing a skill there needs no link rebuild. Only update `scripts/link-claude-skills.*` when the script itself improved, and run it only if the user's `.claude/skills` link is missing or broken.
9. **Never recreate folders left out of an integrated repo** (`.manifest/`, `.team_manifest/`, `.local_manifest/`, `.local_manifest/AGENTS.md`, `.manifest/AGENTS.md`, `decisions/`, `guides/`, `actions/`, a `.agents/skills/` junction shim or `sync-skill-links.*`, `.manifest/scripts/`, top-level `flows/`, `inbox/`, `state/`, backlog at the manifest root, or `.agents/scratch/`).

## Procedure

Copy this checklist into your working notes and track progress:

```text
Task progress:
- [ ] 1. Identify source (this template) and target repo, and check target git status
- [ ] 2. Scope recent template advances from git history (and tree diff if deep sync)
- [ ] 3. Map shared structural files, scripts, personas, folder READMEs, and skills by role
- [ ] 4. Classify every diff: bring cleanly, skip, or flag as a logical conflict
- [ ] 5. Ask the user to resolve any logical conflicts or ambiguities (with recommendations)
- [ ] 6. Apply approved updates surgically without undoing user edits
- [ ] 7. Verify diff, links, rules, and optional Claude link; report a concise summary
```

### 1. Identify the Two Repos

- **Source:** this integrated template repo (`manifest-integrated`, read-only).
- **Target:** the user's solo repo with `.agents/`. If more than two workspace folders are open (for example, alongside `manifests-hub` or sibling templates) or the target is ambiguous, **ask the user** before proceeding. If only template or hub folders are open, stop and ask the user to add the target repo to the workspace.
- If the target has no `.agents/` manifest yet (or uses a different template layout such as `.manifest/` or `.team_manifest/` + `.local_manifest/`), stop and direct the user to [`template-bootstrap`](../template-bootstrap/SKILL.md).
- Run `git -C <target> status --short` so you see any uncommitted user work and preserve it.

### 2. Scope Recent Updates from Template Git History

Inspect this template's recent commits first so you know what actually advanced (do not diff or overwrite the whole tree blind):

```bash
git -C <template> log --oneline -30
git -C <template> show <commit> --name-status
git -C <template> show <commit> -- <path>
```

If the target repo already has a change (or a more advanced local version), skip it.

**Deeper sync:** if the user asks for a full/deep sync, or the target predates the last 30 template commits, compare the shared files directly across both repos by role (step 3) in addition to checking git history. Always distinguish true template advances from template-only content and target-specific edits.

### 3. Map Common Structural Files by Role

Inspect and compare these counterparts between source and target:

- Root `AGENTS.md` — sync structural and rule updates while keeping the target's purpose sentence, code folder name, and any target-specific mandates.
- `.gitignore` — sync missing integrated ignore entries (`.claude/`, `/tomorrow.txt`, `scratch/*` with `!scratch/README.md`, `inputs/*` with `!inputs/README.md`); preserve target choices (such as whether `runs/` is ignored and language-specific patterns).
- Top-level area READMEs (`source/README.md` if the target uses `source/`, `scripts/README.md`, `library/README.md`, `inputs/README.md`, `outputs/README.md`, `runs/README.md`, `scratch/README.md`).
- `scripts/link-claude-skills.ps1` and `scripts/link-claude-skills.sh` — copy whole files if the target has not customized them; if customized in the target, treat as a conflict (step 4).
- `.agents/rules/manifest-structure.rule.md` — layout, naming suffixes, placement, left-out folders, and ignore conventions (preserving any target code-folder adaptation).
- `.agents/rules/routing.rule.md` — routing discipline and section headings only; keep every target routing row intact.
- `.agents/rules/terms.rule.md` — integrated layout and work-concept terms only; preserve all target domain terms and keep template-authoring role terms omitted unless the target uses them.
- Manifest folder READMEs (`rules/README.md`, `adr/README.md`, `reference/README.md`, `flows/README.md`, `skills/README.md`, `personas/README.md`, `plans/README.md`, `findings/README.md`, `learning/README.md`).
- `.agents/reference/setup.ref.md` — sync only the shared Claude Code skills-link snippet and generic setup guidance; leave the target's real prerequisites, connectors, credentials, and verify checks untouched.
- `.agents/personas/` — `manifester.agent.md`, `plain-speaker.agent.md`, `delegator.agent.md`, and any newly added shared personas.
- `.agents/skills/` — target-usable skills (such as `flow-run`, `flow-capture`, `flow-write`, `manifest-capture`, `re-pitch`, `sanitise-manifest`, `sanitise-adr`, `sanitise-ref`, and any newly added target-usable coding, planning, or manifest skills).
- `.agents/plans/backlog.plan.md` — header/rule wording updates only if needed; never touch real backlog items.
- `THIRD_PARTY_NOTICES.md` — add or update attribution only if syncing an adapted third-party skill that requires it.

### 4. Classify Each Change — Bring, Skip, or Ask

Use this table to classify every difference you find:

| Bring across cleanly (logical integrated progress, no conflict) | Skip (template-only or target-specific) | Ask the user with a recommendation (logical conflict or ambiguity) |
| --- | --- | --- |
| New folder types, naming suffixes, placement rules, or lifecycle conventions | Template-side workspace tools (`template-bootstrap`, `template-update`, `create-github-repo`) | A template rule or convention conflicts with an accepted ADR or target domain rule (`authority.rule.md`, `data-handling.rule.md`) |
| New target-usable skills (flow, manifest, coding, planning, debugging, or review skills) | Template's own `README.md`, `LICENSE`, local `tomorrow.txt`, and template-only placeholders ("Target repos: replace this line...") | A shared file (rule, persona, skill, README, or script) has **both** a new template advance **and** local user edits that touch overlapping logic |
| Improvements to existing unmodified shared skills, personas, or folder READMEs | Target's real ADRs, references, flows, coding plans, backlog items, findings, learning records, `source/`, `library/`, `inputs/`, `outputs/`, `runs/` | Unsure whether a target difference is an intentional customization or an outdated copy of the template |
| `scripts/link-claude-skills.*` fixes and required `.gitignore` entries (`.claude/`, `/tomorrow.txt`, `scratch/*`, `inputs/*`) | Changes the target already has or improved upon locally | Adopting a new convention would require renaming, moving, or rewriting existing target files, plans, or flows |
| Integrated layout/work-concept terms in `terms.rule.md`, routing discipline wording, and required third-party attribution for copied skills | Template-authoring role terms (`integrated template`, `coding template`, `workbench template`, `target repo`) on a target that omitted them | A newly added template skill overlaps with a custom skill the target already has |

### 5. Resolve Logical Conflicts with the User

Before editing any conflicting or ambiguous file, present each conflict clearly to the user:

1. **What advanced in the template** (concise summary and template file path).
2. **What is in the target today** (and why it conflicts or looks like a user customization).
3. **Clear options** (for example: merge both, keep the target's version, or adopt the template's version).
4. **Your recommendation and why**, favoring safety and preserving the user's intent.

Use `AskQuestion` when available (with your recommended option first and marked `(Recommended)`), or numbered items in chat. Wait for the user's decision on those items before editing the affected files.

### 6. Apply Surgically

- Apply all non-conflicting advances and the user's chosen conflict resolutions in the **target** repo only.
- Match the target's existing tone, phrasing, code-folder name, and relative link style, and keep Markdown prose unwrapped.
- Add routing rows in `.agents/rules/routing.rule.md` for any newly added target-usable skills, rules, or references, while preserving every existing target row.
- If an incoming template snippet links to a file the target does not have yet (such as an optional rule, `commands.ref.md`, or a skipped folder), adjust or omit the dead link rather than leaving a broken link.
- Keep existing target ADRs, domain rules, references, flows, coding plans, backlog items, and domain terms intact.
- Do not copy template-only wording, template-only skills, or example placeholders.

### 7. Verify and Report

- **Review the diff:** run `git -C <target> diff` and `git -C <target> status --short` to confirm no user edits, ADRs, domain rules, flows, or coding plans were accidentally undone.
- **Check integrity:**
  - All edited and added files have working relative links, correct naming suffixes, valid skill frontmatter (`name` matching folder), and unwrapped Markdown prose.
  - No protected code or records (`source/`, `library/`, `inputs/`, `runs/`, `outputs/`, `.agents/learning/`) were modified.
  - No flows were placed in `.agents/skills/`, no left-out folders were created, and no template-only files or secrets were introduced.
  - If the target has a documentation check script or generated index, run read-only checks or remind the user to regenerate it.
- **Claude Code link note:** `.agents/skills/` is the native skill directory, so skill updates need no link rebuild. If `scripts/link-claude-skills.*` was updated and the target already uses `.claude/skills`, verify the link still points to `.agents/skills/` (or remind Claude Code users to run the script once if `.claude/skills` is missing).
- **Report a concise summary:**
  - Advances brought across (with file paths).
  - Conflicts discussed and how each was resolved.
  - Template changes deliberately skipped and why.
  - Verification results and any follow-up actions for the user.

## Decision Heuristic

Ask of every template diff: *"Is this a general advance that makes any integrated repo better, or is it content about this template itself / specific to the target?"* Only general integrated advances cross over. Then ask: *"Does this undo or clash with something the user changed in the target?"* If yes — or if unsure — stop and ask the user with a clear recommendation.
