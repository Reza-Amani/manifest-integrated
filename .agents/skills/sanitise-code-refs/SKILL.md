---
name: sanitise-code-refs
description: "Systematically audit and fix all coding reference docs (.agents/reference/*.ref.md) one by one in a coding project: repair code-ref mismatches, manifest-wide fact duplications, misplaced facts, logical flaws, and broken links or filenames by fixing the reference files autonomously without modifying application code, ADRs, or flows. Automatically activates the delegator persona so subagents handle codebase reading, search, summarisation, and fact-checking while the main agent compares summaries, detects logical flaws and duplications, and applies reference fixes. Use when asked to sanitise or sanitize code refs, audit all reference docs against the codebase, or invoke /sanitise-code-refs."
argument-hint: "Optional subset of .agents/reference/*.ref.md files or topic filter; omit to audit all reference files"
disable-model-invocation: true
---

# Sanitise Code Refs

Audit every coding reference file in `.agents/reference/` one by one and repair it autonomously in place. Keep every reference aligned with verified code, free of duplicate or misplaced facts, and free of broken links or filenames.

This skill belongs to **coding projects only** (the `code` capability). Fixing always means **fixing the reference files**, never changing application code to match a reference doc. ADRs, flows, skills, plans, findings, and learning records are **out of scope** for editing.

## 1. Scope, Target Repo, and Hard Boundaries

- **Target repo:** Single open repo → that repo. Two open folders (`manifest-integrated` + another repo) → the other repo. Ambiguous multi-root workspace → ask before editing. Never edit a template or hub repo unless explicitly targeted.
- **Coding projects only:** Read target [`AGENTS.md`](../../../AGENTS.md), [`routing.rule.md`](../../rules/routing.rule.md), [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md), and `.agents/rules/template-sync.rule.md` (when present). If `code` is listed under `exempt_capabilities` or the repo has no code, stop and inform the user that `sanitise-code-refs` applies only to coding projects.
- **Edit scope (autonomous):** Edit `.agents/reference/*.ref.md` files (and repair non-conforming reference filenames inside `.agents/reference/`, excluding `README.md`). Update `.agents/rules/routing.rule.md` **only** to fix a broken reference link or filename row caused by renaming or repairing a file in `.agents/reference/`.
- **Strict non-edit boundaries (out of scope):**
  - **Never edit application code** (`source/`, `src/`, `packages/`, tests, configs, schemas, or scripts) to make a reference doc true.
  - **Never edit or create ADRs** (`.agents/adr/`), **flows** (`.agents/flows/`), **rules** (other than broken ref rows in `routing.rule.md`), **skills** (`.agents/skills/`), **personas**, **plans**, **findings**, or **learning** records.
  - **Never edit protected areas:** `library/`, `inputs/`, `outputs/`, `runs/`, or `.claude/skills`.
- **Follow writing standards:** Apply [`manifester.agent.md`](../../personas/manifester.agent.md) style when editing references — plain English, one fact in one place, smallest surgical edit, no hard-wrapped Markdown prose, no revision history, and no secret values or copied personal/financial data (record credential env-var names only).
- **Non-code workflow references:** If `.agents/reference/` contains workflow lifecycle docs (such as `sdd-lifecycle.ref.md` or `flow-lifecycle.ref.md`), verify their links, filenames, duplications, and placement, without flagging them as mismatched against application code.

## 2. Automatic Delegator Persona and Split of Work

Automatically adopt [`delegator.agent.md`](../../personas/delegator.agent.md) by default in the **main agent** (even without `@delegator`). Announce the assumed harness, requested worker model, and task size before delegating, and disclose any override or fallback. Subagents do **not** inherit `delegator`.

Keep the division of work strict:

| Subagents (read-only volume work) | Main agent (judgement, comparison, and fixes) |
| --- | --- |
| Search and read the codebase (`source/` / `src/`, configs, CLI entry points, schemas, scripts, tests) | Drive the ref-by-ref audit loop and maintain the cross-manifest ownership map |
| Fact-check concrete claims in a ref file against source code and return compact evidence (`path:line`, symbol, actual behavior/default/flag) | Compare each ref file directly against subagent summaries and the manifest map |
| Read and summarise other manifest files (`adr/`, `rules/`, `flows/`, `skills/`, other `reference/` docs) into compact topic/claim inventories | Detect logical flaws, subtle contradictions, cross-manifest duplications, wrong-file placement, and code-vs-ADR gaps |
| Check relative links, section anchors, and cited code paths/filenames for existence | Decide and apply surgical autonomous edits inside `.agents/reference/` (and ref filename rows in `routing.rule.md` if renamed) |
| — | Verify the final diff and write the closing report (including out-of-scope flags) |

- **Model sizing:** Follow [`delegator.agent.md`](../../personas/delegator.agent.md) — use a **small** worker for path/link checks, manifest summarisation, and narrow code lookups; use a **midsize** worker when tracing multi-file code paths or summarising a complex subsystem.
- **Fresh-worker brief contract:** Pass the absolute target repo path, the exact ref file or manifest slice to inspect, the exact claims or questions to verify, and a compact return shape (`verified`, `mismatches` with `path:line` and observed fact, `broken_links_or_paths`, `unverifiable_claims`, and `key_owned_facts`). Never ask workers to dump raw files or edit anything.
- **Parallelism and fallback:** Run independent read-only subagents in parallel (for example, codebase fact-check + link check for the current ref file). If subagent delegation is unavailable in the current harness, disclose the fallback clearly and execute the same read-and-verify steps directly in the main agent.

## 3. Procedure

Copy this checklist into working notes and track progress:

```text
Task progress:
- [ ] 1. Resolve target repo, confirm coding project, and inventory `.agents/reference/`
- [ ] 2. Delegate manifest-wide fact/ownership summarisation to read-only subagents
- [ ] 3. Audit and fix each reference file one by one
- [ ] 4. Run cross-reference consistency check and verify final diff
- [ ] 5. Report applied fixes and out-of-scope findings
```

### Step 1 — Inventory References and Manifest Files

1. List all files in `.agents/reference/` (excluding `README.md`). Flag any file missing the `.ref.md` suffix or missing a row in `.agents/rules/routing.rule.md`. If the user supplied specific ref files or a filter, narrow the audit loop to those files while still loading the full manifest ownership map in Step 2.
2. Check `git status --short` so you recognize and preserve any pre-existing user work.

### Step 2 — Build a Compact Manifest Ownership Map (Delegated)

Delegate read-only subagents to read and summarise the rest of the manifest in small batches — `.agents/adr/*.adr.md`, `.agents/rules/*.rule.md`, `.agents/flows/*.flow.md`, `.agents/skills/*/SKILL.md`, and the topic/heading outlines of all `.agents/reference/*.ref.md` files.

Ask each subagent for a compact map per file: **file path**, **canonical topic owned**, and **distinctive rules, decisions, terms, commands, or facts it defines**. The main agent keeps this map in context to spot duplications, contradictions, and wrong-file placements without reading every manifest file in full.

### Step 3 — Audit and Fix Reference Files One by One

Process each file in `.agents/reference/` sequentially so the main agent updates its ownership map as fixes land and never creates conflicting edits:

1. **Read the ref file** in the main agent and extract its concrete claims (paths, filenames, symbols, CLI/build/test commands, flags, config keys, env-var names, wiring, behavior, caveats, links, and section structure).
2. **Delegate verification** for this ref file to read-only subagent(s):
   - **Codebase fact-check & summarisation:** search and read the referenced code modules, configs, scripts, and tests; return a concise summary of how the code actually works today plus claim-by-claim verification with `path:line` evidence (skip application-code checks for pure template workflow refs like `sdd-lifecycle.ref.md`).
   - **Link & filename check:** verify every relative link, section anchor, and cited code/manifest filename or path resolves on disk.
3. **Compare and diagnose (main agent):** Compare the ref file against the subagent code summaries and the Step 2 manifest ownership map. Check all five defect classes:
   - **Code–ref mismatch:** stale paths, renamed or removed symbols, wrong commands/flags/defaults, outdated wiring or behavior, wrong env-var names, or missing critical caveats revealed by the code summary.
   - **Logical flaws:** internal contradictions within the ref file or across ref files, conflicting defaults or steps, or impossible sequences.
   - **Fact duplications across the manifest:** facts copied from an ADR, rule, flow, skill, or another `*.ref.md` that already owns them.
   - **Facts in wrong manifest files:**
     - Belongs in a **different `*.ref.md`** (mixed unrelated topics, or a setup/command fact sitting inside a subsystem doc when `setup.ref.md` or `commands.ref.md` owns it).
     - **Non-reference content** that belongs in `adr/` (durable choices), `rules/` (repo-wide mandates or terms), `flows/` (repeatable procedures), `skills/`, `plans/backlog.plan.md` (future coding TODOs), `findings/` (dated investigations), `library/` (raw pasted source exports), or pure bloat (inline revision history/changelogs).
   - **Broken links and filenames:** dead relative links, broken anchors, wrong cited filenames/paths, or a reference file in `.agents/reference/` using a wrong suffix/filename.
4. **Fix autonomously inside `.agents/reference/` (main agent):**
   - **Code–ref mismatches & logical flaws:** rewrite the affected lines in the ref file to match verified code evidence. Spot-check any surprising or high-impact subagent claim directly before editing. If verified code appears to contradict an accepted ADR, do **not** edit the ADR or code — record accurate current behavior in the ref file (noting the discrepancy briefly if helpful) and add the code-vs-ADR gap to the closing report.
   - **Duplications:** if another manifest file (ADR, rule, flow, skill, or better-owning `*.ref.md`) already owns the fact, remove the duplicate copy from this ref file and replace it with a short relative link only where a reader needs discovery. If two `*.ref.md` files duplicate a fact, keep the single canonical copy in the proper `*.ref.md` owner and link from the other. Never edit ADRs, flows, rules, or skills to remove copies on their side — flag those in the closing report.
   - **Wrong manifest file:**
     - If a fact belongs in **another existing `*.ref.md`**, move it there (without duplicating) and link only if needed.
     - Remove pure non-reference bloat (such as inline changelogs/revision history).
     - If a ref file holds **substantive unrecorded non-reference content** (an unrecorded decision for `adr/`, a repo mandate for `rules/`, a repeatable procedure for `flows/`, or a coding TODO for `plans/backlog.plan.md`) that is **not** already captured in its proper home: do **not** edit those out-of-scope folders and do **not** silently discard unrecorded decisions — leave a brief flag for the user in the closing report with exact file/section and recommended home.
   - **Broken links and filenames:** fix broken relative links, anchors, and cited code paths inside the ref file. If a reference file itself has a non-conforming filename (missing `.ref.md`), rename it cleanly (prefer `git mv` when tracked) and update any affected reference links and its row in `.agents/rules/routing.rule.md`. If a broken link lives in an out-of-scope file (such as an ADR or flow), report it rather than editing that file.
   - Update the main agent's working ownership map with any facts moved, removed, or renamed before advancing to the next ref file.

### Step 4 — Cross-Ref Consistency Check and Verification

1. After all reference files are processed, review your working map for any cross-ref inconsistencies or newly exposed broken links between edited `*.ref.md` files and fix them cleanly.
2. Run `git status --short` and review `git diff` to verify:
   - Only `.agents/reference/` files (plus `routing.rule.md` reference rows if a ref filename was repaired) were modified.
   - Zero edits touched application code, `.agents/adr/`, `.agents/flows/`, `.agents/skills/`, `.agents/plans/`, `.agents/findings/`, `.agents/learning/`, `library/`, `inputs/`, `runs/`, or `outputs/`.
   - All edited reference files have working relative links, valid `.ref.md` filenames, unwrapped Markdown prose, plain English, and no secret values or sensitive data.
   - If the repo defines a read-only documentation or link check command in `commands.ref.md`, run it (or delegate running it) and note the result.

### Step 5 — Report Summary

Keep the closing report concise and actionable:

- **Audited reference files:** count and list of `*.ref.md` files checked (plus any skipped or filtered).
- **Fixes applied per file:** grouped briefly by code–ref mismatches fixed, logical flaws resolved, duplications removed/linked, ref-to-ref moves, and broken links/filenames repaired.
- **Delegation & verification:** harness, models used, and diff/link verification results (note any unverifiable runtime claims).
- **Out-of-scope items flagged for follow-up (not edited):**
  - Any code-vs-ADR contradictions observed (exact ref, code path, and ADR).
  - Substantive non-reference content sitting in a ref file that belongs in `adr/`, `rules/`, `flows/`, `skills/`, `plans/backlog.plan.md`, `findings/`, or `library/` (suggest `sanitise-manifest`, `sanitise-adr`, or `manifest-capture` as appropriate).
  - Duplications or broken links spotted inside ADRs, flows, rules, or other out-of-scope files.
