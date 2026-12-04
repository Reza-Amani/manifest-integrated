---
name: sanitise-ref
description: "Critically review and sanitise (sanitize) a single user-specified reference doc (*.ref.md) with an open mind: check against ADRs (violations), the codebase and systems it describes (drifts and important omissions), other manifest files (duplications and conflicts), and placement (wrong file, mixed irrelevant content, unnecessary topic splits); demonstrate each problem with fix options; and apply approved edits following manifester standards. Use when asked to review, audit, verify, clean up, or sanitise a specific reference file."
---

# Sanitise Ref

Critically review one reference document (`*.ref.md`) chosen by the user, demonstrate every finding with concrete options, and apply the approved changes cleanly.

## Mindset: Treat the Reference Doc as Unverified Notes

While this skill runs, **do not assume the reference doc is right.**

- Read the target `*.ref.md` with an open, critical mind. Question every claim, path, command, system name, account, access level, env-var name, and step in it.
- Follow manifest authority: **ADRs govern intended choices** (`ADRs > reference notes`), and **the codebase and systems themselves establish current mechanics** (what the code, source, connector, or account actually does today).
- If the ref doc disagrees with an ADR or with how the code or a system actually works, flag the mismatch plainly. If code, a flow, or current practice appears to break an accepted ADR, report that gap honestly rather than hiding it or changing the ADR.

## Inputs and Scope

- **Target ref file:** the `*.ref.md` file, path, or title given by the user. If none is given or several files match (including across repositories in a workspace), ask the user to pick one before reviewing.
- **Read context narrowly:** before auditing, read the target repo's root [`AGENTS.md`](../../../AGENTS.md), [`routing.rule.md`](../../rules/routing.rule.md), [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md), and the [`manifester`](../../personas/manifester.agent.md) persona.
- **No edits before approval:** do not edit any file until the user chooses what to do. Never edit application code (`source/`), `library/` originals, run records in `runs/`, `inputs/`, or `outputs/`.
- **Read-only verification:** never write to an outside system, send anything, or change an account to check a claim. Follow the target's authority rule; if a check would need more than read access, list the claim as unverified instead.

## Procedure

### 1. Audit Against ADRs (Violations)

Find ADRs relevant to the ref doc's domain using routing and `.agents/adr/` listings. Read only the relevant ADRs and check for:

- **Direct violations:** guidance, wiring, setup, access levels, or defaults in the ref doc that contradict an accepted ADR.
- **Silent overrides:** wording that softens, reinterprets, or adds exceptions to an ADR without authority.
- **Code/practice-vs-ADR gaps:** places where the ref doc accurately describes current code or practice that appears to diverge from an accepted ADR. Distinguish a wrong ref doc from a real gap.

### 2. Audit Against the Codebase and Systems It Describes (Drifts and Important Omissions)

Verify concrete claims and look for high-value gaps using the evidence available:

- the codebase (`source/`, config, schemas, CLI commands, scripts, and tests);
- the `library/` originals the ref doc was extracted from;
- flows that rely on the ref doc, and recent run records under `runs/` (deviations and failures often show drift);
- read-only checks against the source itself, when access exists and the authority rule allows.

Look for:

- **Stale mechanics:** outdated file paths, symbols, commands, flags, system names, URLs, folders, mailboxes, accounts, owners or contacts, access levels (read vs. write), env-var names, or setup steps.
- **Drift from the original:** facts that no longer match the `library/` original, or an original that is itself out of date.
- **Wrong behaviour:** steps, limits, caveats, or edge cases that no longer match how the code or system actually behaves.
- **Important omissions:** facts that genuinely matter for coding, debugging, or running and fixing flows and are missing (for example, key wiring, rate limits, cut-off times, approval paths, failure modes, or a new connector). Skip trivial or self-evident detail so the ref doc stays concise.
- **Sensitive content:** secret values (record credentials by env-var name only), or personal or financial data that should be pointed to rather than copied. Follow the target's data-handling rule when present.
- **Unverifiable claims:** statements about outside systems or runtime state that cannot be checked from here; note them as unverified rather than guessing.

Cite the exact files, symbols, run records, or read-only checks you used as evidence.

### 3. Audit Against Other Manifest Files (Duplications and Conflicts)

Check routing and related manifest files in the same domain (other `reference/*.ref.md`, `rules/`, `adr/`, `flows/`, `skills/`). Look for:

- **Duplications:** facts, rules, canonical terms, or procedure steps copied from another manifest file that already owns them.
- **Conflicts:** statements that disagree with `terms.rule.md`, another reference doc, a rule, a flow, or a skill.

### 4. Audit Placement and Structure (Incorrect Placing)

Check whether every part of the file belongs in this `*.ref.md`:

- **Wrong document type or folder:** content that does not belong in `reference/` at all:

| Non-reference content found | Best manifest home |
| --- | --- |
| Durable architecture, policy, vendor or tool choices, thresholds | `.agents/adr/*.adr.md` (only with explicit user approval) |
| Repo-wide laws (such as authority limits or data handling), conventions, or canonical terms | `.agents/rules/<category>.rule.md` |
| Steps of a repeatable domain procedure (unless explicitly marked as a non-automated or reference routine kept by user choice) | `.agents/flows/<flow>.flow.md` (with the user's agreement) |
| Reusable agent workflows that operate the repo | `.agents/skills/<skill>/SKILL.md` |
| Point-in-time investigation or measurement evidence | `.agents/findings/YYYY-MM-DD-<topic>.md` |
| Future coding ideas, TODOs, or deferred coding work | `.agents/plans/backlog.plan.md`. Open a `plans/<task>/` folder only when the user asks. Flows and operational work do not go in `plans/`. |
| Raw source material (pasted exports, full documents) | `library/`, with the ref doc keeping only what agents need |
| Revision history or changelog blocks | Remove (version control tracks history) |

- **Mixed with irrelevant content:** unrelated topics bundled into this file that hurt narrow context loading.
- **Unnecessary topic split:** one coherent topic split across multiple reference files when keeping it in one file is simpler and clearer.

Prefer removing stale or low-value text, or merging into an **existing** manifest file, before proposing a new file.

### 5. Demonstrate Problems and Ask for Direction

Before making any edits, present every finding clearly, grouped by category:

1. **ADR violations**
2. **Codebase and system drifts and important omissions**
3. **Manifest duplications and conflicts**
4. **Placement and structure issues**

For **each** item:

- **Demonstrate the problem:** quote or cite the section in the ref file (or note where the topic is silent for an omission), show the concrete evidence (ADR passage, code path/symbol, `library/` original, run record, read-only check, other manifest file, or placement rule), and explain why it matters.
- **Provide fix options** with one marked **(Recommended)** — for example:
  - Update the ref doc to match verified evidence,
  - Add a missing high-value fact to the ref doc (name the target section),
  - Align with the ADR (or document a code/practice-vs-ADR gap explicitly),
  - Replace duplicated text with a short relative link to the canonical owner,
  - Merge split files into one canonical ref file (name the exact path),
  - Move misplaced content to an existing or new manifest file (give exact path, suffix, and section),
  - Remove stale or low-value text,
  - Keep as-is / skip.

Ask the user to pick an option for each item (or approve all recommended options with any overrides). If a category has no issues, say so plainly.

### 6. Apply Approved Changes (Manifester Standards)

Apply **only** what the user chose. Follow the [`manifester`](../../personas/manifester.agent.md) persona and [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md):

- **Plain English:** short sentences, common words, no jargon, no fluff. A new reader should understand every line on the first read.
- **One fact, one place:** do not copy moved content. Leave a short relative link only where a reader needs it.
- **Smallest edit:** change only what the user approved; leave sound parts untouched.
- **No revision history:** do not add changelog blocks inside manifest files.
- **Verify written facts:** ensure every updated or moved detail matches the evidence you checked.
- **Respect ADR authority:** never edit or create an ADR unless the user explicitly chose that option.
- **Correct placement and naming:** use the right folder, suffix (`*.ref.md`, `*.adr.md`, `*.rule.md`, `*.flow.md`, etc.), and frontmatter (only when required).
- **Keep discovery in sync:** update `routing.rule.md` for any new, renamed, merged, or removed file, and fix any affected relative links or incoming references. Skills live directly in `.agents/skills/`, so adding, renaming, or removing a skill needs no link rebuild.

### 7. Verify and Summarise

- Review your diff to confirm every change matches the user's choices, no application code (`source/`) or records in `library/`, `runs/`, `inputs/`, or `outputs/` were edited, and no broken links or duplicate facts remain.
- Confirm the ref doc is accurate, focused on one coherent topic, free of secret values, and reads clearly.
- Give a short, plain-English summary covering:
  - Changes applied to the ref file,
  - Content updated, added, merged, moved, removed, or placed in new files (with exact paths),
  - Routing or link updates made,
  - Any items the user chose to keep, defer, or note as follow-up (such as code/practice-vs-ADR gaps or unverified claims).
