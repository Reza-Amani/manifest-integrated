---
name: flow-review
description: "Read-only review of written flows (*.flow.md) and their companion helpers — either uncommitted flow changes or a specific flow — for safety, gates, duplicate-action recovery, authority and ADR compliance, leaked live data or secrets, and fresh-session executability. Use for a pre-commit review of flow edits, a pre-promotion check, or an independent audit of a written flow (not a review of a run)."
---

# Flow Review

Review written flows and their companion helpers. This is read-only: do not edit files, apply fixes, run the flow, write to outside systems, stage changes, or create commits.

**Persona:** Speak to the user as [`plain-speaker`](../../personas/plain-speaker.agent.md) — short replies, main point first, common words, and defined terms from [`terms.rule.md`](../../rules/terms.rule.md).

> **Scope:** `flow-review` audits written flow definitions (`.agents/flows/<flow>.flow.md` and companion files in `.agents/flows/<flow>/`). It does **not** review or grade individual runs in `runs/<flow>/`. To run a flow, use [`flow-run`](../flow-run/SKILL.md); to create or change a flow, use [`flow-write`](../flow-write/SKILL.md) or [`flow-capture`](../flow-capture/SKILL.md).

## Review procedure

1. **Read narrow context:** Read root [`AGENTS.md`](../../../AGENTS.md), [`routing.rule.md`](../../rules/routing.rule.md), [`flows/README.md`](../../flows/README.md), [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md), [`terms.rule.md`](../../rules/terms.rule.md), and [`plain-speaker.agent.md`](../../personas/plain-speaker.agent.md). Also read `.agents/rules/authority.rule.md` and `.agents/rules/data-handling.rule.md` when present, plus only the `.agents/adr/*.adr.md` and `.agents/reference/*.ref.md` files relevant to the target flow(s). Do not bulk-read unrelated folders.
2. **Choose the mode and load the target:**
   - **Diff mode (uncommitted flow changes):** Use when the user asks to review uncommitted flow changes, or invokes `/flow-review` without naming a flow while uncommitted changes exist under `.agents/flows/` (or `.agents/skills/` if a flow was placed there by mistake). Run `git status --short --untracked-files=all`, `git diff --cached`, and `git diff` scoped to `.agents/flows/` and related manifest files (`routing.rule.md`, linked `reference/*.ref.md`). Read untracked flow files and companion helpers directly because normal diffs omit them, and check how staged and unstaged edits interact when both touch the same file. Read the full modified `<flow>.flow.md` so you judge the diff in full context.
   - **Full-flow mode (named or selected flow):** Use when the user names or `@`-mentions a `.agents/flows/<flow>.flow.md` (for example after `/flow-write` or `/flow-capture`, or before promoting `draft` → `trial` → `production`), or when no uncommitted flow changes exist. If no flow was named and no uncommitted flow changes exist, scan `.agents/flows/*.flow.md`: if none exist yet, say so plainly; otherwise present available flows with their `[status]` and `description` via `AskQuestion` (or a numbered list in tools without `AskQuestion`). Read the full `<flow>.flow.md`, every file in `.agents/flows/<flow>/` (when present), and its linked `reference/` and `adr/` docs.
   - **Fresh-eyes discipline:** Treat the written flow and its linked `.agents/` docs as the only context an executing session has. Do not fill in missing details from chat memory. When reviewing a complex flow right after authoring it and subagents are available, prefer running the review in a read-only subagent given only the flow, its helpers, and linked `.agents/` files.
3. **Review in this order:**
   - **Safety, gates, and authority:**
     - Missing, removed, or weakened `gate` stops before outside, state-changing, destructive, or irreversible actions (sending messages or emails, payments, publishing, deleting, writing to external systems) — including `Gate (stop and review)` downgraded to `Gate (quick confirm)` where a person needs time to inspect a draft or payload.
     - Steps, write scope, targets, or thresholds that conflict with `authority.rule.md` or an accepted ADR in `.agents/adr/`, or silently soften an ADR without authority.
     - Unsafe or unexplained `status` or `trigger` changes (especially promoting to `production` — which allows explicit autonomous mode in `flow-run` — while steps, gates, or checks are incomplete or unverified; `schedule` or `event` triggers missing a concrete **Trigger detail** bullet in `## Inputs & Preconditions`; or a flow placed in `.agents/skills/` instead of `.agents/flows/`).
   - **Duplicate-action recovery, failure handling, and carry-over state:**
     - Missing, removed, or weak **Resume** notes on actions that must not happen twice (sending, paying, posting, creating non-idempotent external records): check that each states the safe reference, receipt, or external ID, where to run the read-only destination lookup, and how to tell done, pending/queued, and not done apart (or explicitly states when the destination cannot reliably answer). Flag lookups that treat "no match" from an unreliable check as proof the action did not happen.
     - Missing, removed, or dangerous **On failure** rules on risky or batch steps (`stop the run and report` vs `skip the item, record it in the run log, and continue`), including `skip and continue` where partial failure would corrupt downstream totals, approvals, or carry-over state.
     - Carry-over state defects: frontmatter `state` and `## Carry-over State` out of sync, stateful chunking or cursors not declared, state or pointer files stored outside `runs/<flow>/`, missing read/write field definitions, or steps that advance a cursor or mark items processed before confirming action outcomes.
   - **Secrets, live data, and protected boundaries:**
     - Secret values (API keys, tokens, passwords, connection strings, private keys) written in `<flow>.flow.md` or `.agents/flows/<flow>/` instead of env-var names.
     - Live task, personal, or financial data from a capture or test session (real customer or vendor names, emails, phone numbers, account or invoice IDs, live dates, session filenames, copied payloads) hardcoded in the flow or companion helpers instead of per-run parameters or `inputs/`, or violating `data-handling.rule.md`.
     - Steps that instruct modifying `library/` originals, editing `inputs/` files in place instead of copying to `scratch/`, editing `<flow>.flow.md` or `.agents/` during a `run`, or relying on files in gitignored `scratch/` that will not exist in a fresh session.
   - **Executability, companion helpers, and checks (the fresh-session test):**
     - Steps a lighter model in a brand-new chat could not run via `flow-run` without guessing: vague tool or connector names, missing filters, commands, or flags, parameters or `inputs/` paths used in steps but missing from `## Inputs & Preconditions`, missing pre-flight preconditions, or unclear `outputs/` naming patterns.
     - Companion helper issues in `.agents/flows/<flow>/`: missing or broken helper paths, hardcoded session values, contradictions between flow steps and helper scripts or templates, unsafe script flags or silent error swallowing, or orphaned unused files.
     - Missing, dropped, or non-verifiable `## Checks` ("confirm it looks good") that do not actually verify expected outputs, counts or totals, or absence of duplicate actions.
   - **Manifest hygiene, links, and reference drift:**
     - Frontmatter or template errors: `name` missing, not lowercase-hyphenated, or not matching `<flow>` in `<flow>.flow.md`; missing `description`, `status`, or `trigger`; missing required sections from [`flows/README.md`](../../flows/README.md); or a missing, duplicate, or stale row in [`routing.rule.md`](../../rules/routing.rule.md).
     - Broken relative links in the flow or helpers, links to raw `library/` originals when processed `.agents/reference/*.ref.md` docs exist, or long system setup prose copied inline instead of linked to `reference/*.ref.md`.
     - Contradictions between the flow and linked `reference/*.ref.md` files (endpoints, folders, accounts, env-var names, access levels, limits), embedded changelog or revision-history blocks, or misuse of terms from [`terms.rule.md`](../../rules/terms.rule.md).
4. **Check for an active run (safety check only):** If findings exist, check `runs/<flow>/` (when present) only for any `*.run.md` with `status: in-progress` or `status: paused`. Do not audit the run; only warn in your closing line because a flow must not be edited while a run of it is in progress.

## Evidence standard

Report an issue only if you can cite its file and line or section (and the diff change in Diff mode), explain a concrete failure mode or safety or maintenance risk during `flow-run`, and suggest the smallest specific fix. In Diff mode, focus on issues introduced or materially worsened by the uncommitted changes; if you spot a pre-existing `P0` or `P1` safety hazard in a modified flow, include it tagged `(pre-existing)`. Consolidate findings with the same root cause. Omit style preferences, speculation, praise, and unrelated files.

## Report format

List findings from highest to lowest severity:

```markdown
## Findings

### [P1] Short actionable title
- Location: `.agents/flows/<flow>.flow.md:line` (`## Section` or step)
- Category: Safety & authority | Recovery & state | Data & secrets | Executability | Manifest hygiene
- Evidence: What the flow or diff specifies and the concrete `flow-run` scenario that exposes the issue.
- Impact: Why it matters.
- Suggested fix: The smallest sound change; do not apply it.
```

- **P0 — Critical:** secret or live sensitive data leaked into `.agents/`, missing or removed `gate` on an irreversible or high-risk outside action, direct violation of `authority.rule.md` or `data-handling.rule.md`, or a flow placed in `.agents/skills/` bypassing `flow-run`.
- **P1 — High:** duplicate-action risk (missing, removed, or broken **Resume** note), missing or unsafe **On failure** rule on a risky or batch step, unsafe or unexplained `status` promotion, broken carry-over state update, accepted ADR violation, or a step or helper defect that breaks a real `run`.
- **P2 — Medium:** fresh-session ambiguity a lighter model would have to guess, weak or dropped `## Checks`, `scratch/` dependency, conflicting or stale linked `reference/*.ref.md`, or missing `routing.rule.md` row.
- **P3 — Low:** minor frontmatter or section mismatch, duplicated reference prose, raw `library/` link when a processed reference exists, or terminology drift.

If there are no qualifying findings, write:

- Diff mode: `No actionable issues found in the uncommitted flow changes.`
- Full-flow mode: `No actionable issues found in <flow>.flow.md.`

End a report containing findings with: `I have not changed any files. Which findings would you like me to fix?` If an `in-progress` or `paused` run exists in `runs/<flow>/`, add a short warning to finish or close that run before editing `<flow>.flow.md`. Wait for explicit instructions before applying any fix.
