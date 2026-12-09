---
name: flow-review
description: "Read-only review of a written flow (*.flow.md) and its companion helpers — resolved from an explicit flow input, a git-modified flow and its diff, or the flow run in the current session — checking logical and business-logic correctness (especially in diffs), safety, gates, duplicate-action recovery, authority and ADR compliance, leaked live data or secrets, fresh-session executability, and human readability without duplication or forced filler. Use for a pre-commit review of flow edits, a pre-promotion check, or an independent audit of a written flow (not a review of a run)."
---

# Flow Review

Review written flows and their companion helpers. This is read-only: do not edit files, apply fixes, run the flow, write to outside systems, stage changes, or create commits.

**Persona:** Speak to the user as [`plain-speaker`](../../personas/plain-speaker.agent.md).

> **Scope:** `flow-review` audits written flow definitions (`.agents/flows/<flow>.flow.md` and companion files in `.agents/flows/<flow>/`). It does **not** review or grade individual runs in `runs/<flow>/`. To run a flow, use [`flow-run`](../flow-run/SKILL.md); to create or change a flow, use [`flow-write`](../flow-write/SKILL.md) or [`flow-capture`](../flow-capture/SKILL.md).

## Review procedure

1. **Read narrow context:** Read root [`AGENTS.md`](../../../AGENTS.md), [`routing.rule.md`](../../rules/routing.rule.md), [`flows/README.md`](../../flows/README.md), [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md), [`terms.rule.md`](../../rules/terms.rule.md), and [`plain-speaker.agent.md`](../../personas/plain-speaker.agent.md). Also read `.agents/rules/authority.rule.md` and `.agents/rules/data-handling.rule.md` when present, plus only the `.agents/adr/*.adr.md` and `.agents/reference/*.ref.md` files relevant to the target flow(s). Do not bulk-read unrelated folders.
2. **Resolve the required target flow and mode:** `flow-review` always requires a target flow. First inspect git state (`git status --short --untracked-files=all`, `git diff --cached`, and `git diff` scoped to `.agents/flows/`, related manifest files such as linked `reference/*.ref.md` and `routing.rule.md`, and `.agents/skills/` in case a flow was placed there by mistake), then resolve the target and mode:
   - **Flow given by the user (named or `@`-mentioned `.agents/flows/<flow>.flow.md`):** Use that flow as the target. If `git status` / `git diff` shows uncommitted changes to that flow or its companion files in `.agents/flows/<flow>/` (and the user did not explicitly request a full-flow audit ignoring the diff), review it in **Diff mode**; otherwise review it in **Full-flow mode**.
   - **No flow given, and git diff shows a modified or untracked flow:** Review that modified flow (or flows) and its diff in **Diff mode**. If a *different* flow was also run earlier in the current session, do not guess — ask the user via `AskQuestion` whether to review the git-modified flow and its diff or the flow from this session.
   - **No flow given, no modified flow in git diff, and the current session already ran a flow:** Review the flow that was run in this session in **Full-flow mode** (still auditing the written `<flow>.flow.md` and companion helpers, not grading the run record in `runs/<flow>/`).
   - **No target flow resolved:** Do not proceed without a flow. Scan `.agents/flows/*.flow.md`: if flows exist, ask the user which flow to review via `AskQuestion` (showing `[status]` and `description`, or a numbered list in tools without `AskQuestion`); if none exist yet, say so plainly and stop.
   - **Loading in Diff mode:** Read the full modified `<flow>.flow.md`, every file in `.agents/flows/<flow>/` (including untracked files, which normal diffs omit), and its linked `reference/` and `adr/` docs so you judge every changed hunk in full context. Inspect both staged (`git diff --cached`) and unstaged (`git diff`) edits and check how they interact when both touch the same file. Pay special attention to the logical correctness of the diff and its business-logic correctness.
   - **Loading in Full-flow mode:** Read the full `<flow>.flow.md`, every file in `.agents/flows/<flow>/` (when present), and its linked `reference/` and `adr/` docs.
   - **Fresh-eyes discipline:** Treat the written flow and its linked `.agents/` docs as the only context an executing session has. Do not fill in missing details or excuse vague steps from chat memory — including when reviewing a flow just authored or run in the current session. When reviewing a complex flow right after authoring or running it and subagents are available, prefer running the review in a read-only subagent given only the flow, its diff (if any), its helpers, and linked `.agents/` files.
3. **Review in this order:**
   - **Safety, gates, and authority:**
     - Missing, removed, or weakened `gate` stops before outside, state-changing, destructive, or irreversible actions (sending messages or emails, payments, publishing, deleting, writing to external systems) — including `Gate (stop and review)` downgraded to `Gate (quick confirm)` where a person needs time to inspect a draft or payload.
     - Steps, write scope, targets, or thresholds that conflict with `authority.rule.md` or an accepted ADR in `.agents/adr/`, or silently soften an ADR without authority.
     - Unsafe or unexplained `status` or `trigger` changes (especially promoting to `production` — which runs autonomously by default in `flow-run` — while steps, gates, or checks are incomplete or unverified; `schedule` or `event` triggers missing a concrete **Trigger detail** bullet in `## Inputs & Preconditions`; or a flow placed in `.agents/skills/` instead of `.agents/flows/`).
   - **Logical and business-logic correctness (primary focus in Diff mode):**
     - **Step logic, ordering, and data flow:** Check every step (and every changed hunk in Diff mode) for broken execution order, missing or out-of-order data dependencies, inverted or overlapping conditions, wrong filters, off-by-one or boundary errors, double-counting, or silently dropped items. Verify that edits in one step do not break downstream assumptions, output formats, helper inputs, or `## Checks`.
     - **Business-logic compliance and domain outcomes:** Verify the flow and its diff genuinely achieve `## Purpose & Manifest Sources` and comply with domain rules, accepted ADRs in `.agents/adr/`, `authority.rule.md`, and linked `reference/*.ref.md` business mechanics (thresholds, calculations, reconciliations, eligibility/routing rules, approval boundaries, cutoff dates, currencies/timezones, and status transitions). Flag logic that would execute cleanly yet produce the wrong real-world business outcome (wrong recipient, wrong amount, wrong record updated, missing required items, or false-positive checks).
     - **Diff integrity and business edge cases:** In Diff mode, inspect staged, unstaged, and untracked changes together for half-applied edits, unintended regressions, removed guards, or contradictions across `## Inputs & Preconditions`, `## Steps & Gates`, `## Outputs`, `## Checks`, `## Carry-over State`, and companion helpers in `.agents/flows/<flow>/`. Check real-world business edge cases affected by the logic (empty batches, partial failures or partial payments, duplicates, cancellations/refunds, backdated items, and period cutoffs).
   - **Duplicate-action recovery, failure handling, and carry-over state:**
     - Missing, removed, or weak **Resume** notes on actions that must not happen twice (sending, paying, posting, creating non-idempotent external records): check that each states the safe reference, receipt, or external ID, where to run the read-only destination lookup, and how to tell done, pending/queued, and not done apart (or explicitly states when the destination cannot reliably answer). Flag lookups that treat "no match" from an unreliable check as proof the action did not happen.
     - Missing, removed, or dangerous **On failure** rules on batch or risky steps where `flow-run`'s built-in default ("stop and report") is not enough, or where `skip and continue` would corrupt downstream totals, approvals, or carry-over state. Do not flag ordinary steps for omitting redundant `On failure: stop and report` lines.
     - Carry-over state defects: frontmatter `state` set while `## Carry-over State` is blank (or non-empty `## Carry-over State` without frontmatter `state`), stateful chunking or cursors not declared, state or pointer files stored outside `runs/<flow>/`, missing read/write field definitions, or steps that advance a cursor or mark items processed before confirming action outcomes. A blank `## Carry-over State` with no frontmatter `state` is valid for a stateless flow.
   - **Secrets, live data, and protected boundaries:**
     - Secret values (API keys, tokens, passwords, connection strings, private keys) written in `<flow>.flow.md` or `.agents/flows/<flow>/` instead of env-var names.
     - Live task, personal, or financial data from a capture or test session (real customer or vendor names, emails, phone numbers, account or invoice IDs, live dates, session filenames, copied payloads) hardcoded in the flow or companion helpers instead of per-run parameters or `inputs/`, or violating `data-handling.rule.md`.
     - Steps that instruct modifying `library/` originals, editing `inputs/` files in place instead of copying to `scratch/`, editing `<flow>.flow.md` or `.agents/` during a `run`, or relying on files in gitignored `scratch/` that will not exist in a fresh session.
   - **Executability, companion helpers, and checks (the fresh-session test):**
     - Steps a lighter model in a brand-new chat could not run via `flow-run` without guessing: vague tool or connector names, missing filters, commands, or flags, parameters or `inputs/` paths used in steps but missing from `## Inputs & Preconditions`, missing flow-specific preconditions, or unclear `outputs/` naming patterns.
     - Companion helper issues in `.agents/flows/<flow>/`: missing or broken helper paths, hardcoded session values, contradictions between flow steps and helper scripts or templates, unsafe script flags or silent error swallowing, or orphaned unused files.
     - Weak, dropped, or non-verifiable `## Checks` ("confirm it looks good") when the flow produces outputs, updates external records, or handles counts/totals that genuinely need verification. Do not flag a blank `## Checks` section if no post-run check is genuinely needed.
   - **Readability, no duplication, and manifest hygiene:**
     - **Human readability:** dense paragraphs, long sentences, or unnecessary jargon where short, plain-English bullet points would be much easier for a human to scan and review.
     - **No repeated rules or setup:** repo-wide rules (`authority.rule.md`, `data-handling.rule.md`, ADRs), `flow-run` runtime mechanics (status modes, saving intents, default "stop and report" on failure, not editing flows during a run), or system setup already in `reference/*.ref.md` copied into the flow instead of omitted or linked.
     - **Empty-section discipline:** do **not** flag any of the six standard `##` sections from [`flows/README.md`](../../flows/README.md#template) for being blank when it is genuinely not needed. Flag forced filler or fluff added just to fill an unneeded section, or a section left blank when steps actually rely on it (undeclared inputs, outputs, or cross-run state).
     - **Frontmatter, links, and reference drift:** `name` missing, not lowercase-hyphenated, or not matching `<flow>`; missing `description`, `status`, or `trigger`; missing standard `##` headings from [`flows/README.md`](../../flows/README.md#template); an individual flow mistakenly listed in [`routing.rule.md`](../../rules/routing.rule.md); missing, duplicate, or stale row in `routing.rule.md` for a new or linked `reference/*.ref.md` or `adr/*.adr.md` doc; broken relative links; links to raw `library/` originals when processed `reference/*.ref.md` docs exist; contradictions with linked `reference/*.ref.md` files; embedded changelog blocks; or misuse of terms from [`terms.rule.md`](../../rules/terms.rule.md).
4. **Check for an active run (safety check only):** If findings exist, check `runs/<flow>/` (when present) only for any `*.run.md` with `status: in-progress` or `status: paused`. Do not audit the run; only warn in your closing line because a flow must not be edited while a run of it is in progress.

## Evidence standard

Report an issue only if you can cite its file and line or section (and the diff hunk in Diff mode), explain a concrete failure mode, logical or business-logic flaw, or safety/maintenance risk during `flow-run`, and suggest the smallest specific fix. In Diff mode, verify every changed hunk for logical soundness and business-logic compliance against the full flow, its helpers, and linked ADRs/references, focusing on issues introduced or materially worsened by the uncommitted changes; if you spot a pre-existing `P0` or `P1` safety or business-logic hazard in a modified flow, include it tagged `(pre-existing)`. Consolidate findings with the same root cause. Omit personal style preferences, speculation, praise, and unrelated files.

## Report format

List findings from highest to lowest severity:

```markdown
## Findings

### [P1] Short actionable title
- Location: `.agents/flows/<flow>.flow.md:line` (`## Section` or step)
- Category: Safety & authority | Logic & business | Recovery & state | Data & secrets | Executability | Readability & hygiene
- Evidence: What the flow or diff specifies and the concrete `flow-run` or business scenario that exposes the issue.
- Impact: Why it matters.
- Suggested fix: The smallest sound change; do not apply it.
```

- **P0 — Critical:** secret or live sensitive data leaked into `.agents/`, missing or removed `gate` on an irreversible or high-risk outside action, direct violation of `authority.rule.md` or `data-handling.rule.md`, a logic or business-rule error that causes irreversible real-world harm (such as paying the wrong amount or recipient, or corrupting external records), or a flow placed in `.agents/skills/` bypassing `flow-run`.
- **P1 — High:** logical defect or business-logic error in the flow or diff (broken step order or data dependency, wrong condition or filter, flawed calculation or domain rule, regression introduced by the diff, mismatch between edited steps and helpers/checks/outputs) that produces wrong outcomes or breaks a real `run`; duplicate-action risk (missing, removed, or broken **Resume** note); missing or unsafe **On failure** rule on a risky or batch step; unsafe or unexplained `status` promotion; broken carry-over state update; or accepted ADR violation.
- **P2 — Medium:** unhandled business or operational edge case (such as empty batches, cutoff boundaries, or partial updates), fresh-session ambiguity a lighter model would have to guess, a section left blank while steps actually use it (undeclared inputs, outputs, or state), weak or dropped `## Checks` when verification is needed, `scratch/` dependency, conflicting or stale linked `reference/*.ref.md`, or missing `routing.rule.md` row for a new/linked reference doc.
- **P3 — Low:** forced filler in unneeded sections, repeated repo rules / `flow-run` mechanics / reference setup, dense prose or jargon that hurts human review, minor frontmatter or heading mismatch, raw `library/` link when a processed reference exists, or terminology drift.

If there are no qualifying findings, write:

- Diff mode: `No actionable issues found in the uncommitted changes to <flow>.flow.md.` (or list each modified flow when multiple were reviewed)
- Full-flow mode: `No actionable issues found in <flow>.flow.md.`

End a report containing findings with: `I have not changed any files. Which findings would you like me to fix?` If an `in-progress` or `paused` run exists in `runs/<flow>/`, add a short warning to finish or close that run before editing `<flow>.flow.md`. Wait for explicit instructions before applying any fix.
