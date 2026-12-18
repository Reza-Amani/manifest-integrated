---
name: sanitise-manifest
description: "Sanitise or sanitize a target repository's manifest: repair duplicate, outdated, conflicting, or misplaced information; de-bloat ADRs by moving mechanics, procedures, recommendations, and future ideas to their proper homes; trim fluff. Use when asked to clean up, deduplicate, audit, shorten, or de-bloat a manifest or its ADRs."
---

# Sanitise Manifest

Repair the target repository's manifest in place. Keep one authoritative home for each fact, preserve decision intent, and leave less text to maintain. This is a repair workflow, not just a report or a template upgrade.

The manifest should end smaller and sharper than it started. Work autonomously: make obvious repairs without asking, and do not narrate them as you go.

**Persona:** Run as the [`manifester`](../../personas/manifester.agent.md).

## Inputs and Scope

- Use the repository named by the user, or the sole unambiguous target in the workspace. Ask if several repositories could be the target; do not assume the template repository is the target.
- Read the target's root [`AGENTS.md`](../../../AGENTS.md), [`routing.rule.md`](../../rules/routing.rule.md), [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md), `.agents/rules/template-sync.rule.md` (when present), and ADR policy ([`adr/README.md`](../../adr/README.md)) before editing. Follow the target's conventions, not a fresh copy of this template. Treat any capability or path listed under `exempt_capabilities` or `exempt_paths` in `template-sync.rule.md` as intentionally absent rather than missing scaffolding, and do not modify `last_synced_commit` or `last_synced_date`.
- Audit the canonical files under `.agents/`, plus root `AGENTS.md` and `README.md`. Do not edit through `.claude/skills`; it is only a link to `.agents/skills/`.
- Inspect existing changes and preserve unrelated work. Limit edits to manifest documents and affected links or routing entries.
- Treat application code and operational records as protected. Do not edit them to make a document true:
  - application code in `source/`;
  - originals in `library/`;
  - run records and carry-over state in `runs/`;
  - task data in `inputs/`;
  - deliverables and review items in `outputs/`;
  - `teach-me` learning workspaces in `.agents/learning/`.
- A flow is a procedure. You may fix its wording, links, and placement. A change to what it does (steps, inputs, gates, checks, trigger, or status) needs the user's agreement. Never edit a flow while a run of it is in progress.

## Procedure

### 1. Inventory and Compare

List every document under `.agents/`, including files absent from routing. Review them in small topic groups rather than loading everything at once. Cover each group's ADRs, rules, references, flows, and skills together; keep a short working list of issues and canonical owners across groups. Treat `AGENTS.md` and `routing.rule.md` as part of the audit.

Look for repeated facts or procedures, incompatible instructions, stale paths, commands, systems, or accounts, obsolete descriptions, misplaced sections, and unnecessary prose. Distinguish current guidance from examples, proposals, and dated history. Old age, an unlinked file, or different wording alone does not prove a defect.

Also look for content that must not be in the manifest at all: secret values (record credentials by env-var name only) and personal or financial data copied from `inputs/`, `runs/`, `outputs/`, or `library/` (point to it instead, and follow the target's data-handling rule when present).

For each candidate repair, identify the source, evidence, intended canonical home, and any readers or links affected. Check evidence only as needed to verify a concrete claim: code (`source/`, config, tests), flows, recent run records, `library/` originals, scripts, and read-only checks against a source when access exists. Never write to an outside system, send anything, or take an action the authority rule gates in order to verify a claim.

### 2. Resolve by Authority and Evidence

- **Duplicates:** merge unique, still-valid information into the owning document; replace other copies with short links only where discovery needs them. Prefer an existing owner over creating another file.
- **Outdated mechanics:** correct references using verified evidence. Remove obsolete instructions only when their replacement or lack of relevance is established.
- **Conflicts:** follow the target's authority rules and ADR status or explicit supersession chain, not file timestamps. Accepted ADRs govern intended architecture and behaviour; code, flows, run records, and source systems show current practice. If they disagree, describe the gap accurately and flag it, rather than silently changing the ADR, the flow, or claiming practice complies.
- **Autonomy:** make obvious repairs on your own judgment, including moving clearly misplaced content out of an ADR. Ask only when a repair would change what an ADR requires, change what a flow does, or rests on a fact you cannot verify. Collect those few questions for the final summary instead of interrupting. Do not invent facts, choose between equally authoritative ADRs, or accept a proposal on the user's behalf.

### 3. Keep ADRs to Decisions

Inspect every ADR section, not just its title. An ADR is bloated when it also carries current mechanics, command walkthroughs, config snippets, step-by-step procedures, account or connector detail, inventories, advisory preferences, interim habits, or future ideas.

Apply the commitment test to each passage. Keep it in the ADR when it states a choice the repo committed to (architecture, layering, policy, vendor or tool choice, threshold, cadence, data choice), or supplies the context, trade-offs, constraints, or consequences needed to understand that choice. Interim and reversible decisions still pass. Guidance an agent could reasonably set aside within an ordinary task does not; neither does detail that merely mentions an API, system, or tool. Move what fails the test to its proper home under the target's placement rules, without inventing new document types:

| Content found in an ADR | Home |
| --- | --- |
| Codebase mechanics, wiring, config, system/source/account/connector setup, env-var names, inventories | `reference/*.ref.md` |
| Recommended defaults and "best way for now" guidance | `reference/*.ref.md`, worded plainly as guidance rather than a requirement |
| New-PC setup or project command inventories | `reference/setup.ref.md` or `reference/commands.ref.md` |
| Repo-wide laws (such as authority limits or data handling), conventions, or canonical terms | `rules/` |
| Steps of a repeatable domain procedure | `flows/<flow>.flow.md` (with the user's agreement) |
| Reusable agent workflows that operate the repo | `skills/<skill>/SKILL.md` |
| Future coding idea or coding improvement worth keeping | `plans/backlog.plan.md`. Open a `plans/<task>/` folder only when the user asks. Flows and operational work do not go in `plans/`. |
| Evidence from an investigation or measurement | `findings/` |

Relocation is not preservation. Delete stale, self-evident, or low-value material instead of rehoming it, and prefer an existing owner over a new file. Verify extracted mechanics against current code or evidence before presenting them as current, and keep the reasoning that makes an ADR understandable.

Preserve ADR numbers, statuses, supersession links, and historical context. Extraction leaves the decision itself intact, so it is neither a decision change nor grounds for a replacement ADR. Demoting an accepted requirement to advice, or altering what an ADR requires, follows the target's supersession process and needs user confirmation. Where the target forbids editing accepted ADRs outright, leave those bodies intact and list the proposed extractions in the summary.

Where the target documents ADR authority, make sure it separates the binding choice from the claims around it: accepted ADRs govern code, flows, and practice within their scope, factual claims and assumptions inside an ADR stay open to verification, and agents may propose a superseding ADR with evidence instead of treating every sentence as settled. Correct that wording in place; do not add a document for it.

### 4. Trim and Repair Discovery

Remove filler, repeated introductions, redundant examples, and restatements of linked authority. Prefer short, direct sentences. Keep necessary caveats, safety checks, gates, rationale, and actionable detail; brevity is not a word quota. Do not split a small coherent document into many tiny files.

Hold the line on volume. Do not add framing, transitional prose, migration notes, or fresh caveats to justify a repair, and do not let a move turn two lines of ADR text into a page elsewhere.

Preserve plan progress, checkboxes, and historical records. Do not rewrite archives as current guidance, archive active work, or delete files in `scratch/`. Report issues in protected records (`library/`, `runs/`, `outputs/`, `.agents/learning/`, archived plans) rather than changing them.

Delete an editable duplicate file only after preserving its useful content and updating incoming links. Repair relative paths, section anchors, routing, and affected entry points in the same change. Search for both the old path and distinctive section names to catch non-link references. Skills live directly in `.agents/skills/`, so adding, renaming, or removing a skill needs no link rebuild.

### 5. Verify and Summarise

- Review the diff for lost meaning, accidental ADR changes, changes to what a flow does, and unrelated edits. Each repair must have an evidence-based reason.
- Confirm the manifest did not grow: no new document that an existing owner could have absorbed, and no section that only restates what it replaced.
- Check moved content has one canonical home, remaining references resolve, routing points to the right documents, and skill frontmatter remains valid.
- Confirm no secret values or copied personal or financial data remain in the manifest.
- Run the target's relevant documentation checks and whitespace check. Report unavailable checks and inaccessible files or sources instead of claiming full coverage.
- Recheck repaired topic groups for remaining duplication or contradictions; do not broaden the task into implementation fixes, rewriting flows, or redesigning the repo.

## Output

Leave the repaired files in the target repository. Give a brief summary of what was consolidated, corrected, moved, or removed, followed by verification results and a short closing list of anything that needs the user: unresolved issues, blocked extractions, proposed flow changes, and proposed ADR changes, each with its path and the decision needed. State any coverage exclusions. Do not add a permanent audit report unless requested.
