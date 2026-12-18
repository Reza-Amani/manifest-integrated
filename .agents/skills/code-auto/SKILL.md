---
name: code-auto
description: "Run a small coding task or helper script end to end with light ceremony, in coding and flows-only repos alike: judge whether the task is simple or relatively complex, grill lightly (simple) or at standard depth (relatively complex), write the verbal spec and run log into <task>.auto.md in the task's own folder (.agents/plans/<task>/ when the repo has plans, otherwise scripts/<task>/), plan and review only when relatively complex, implement against the spec with no tests or criteria, then update affected docs and routing without archiving. Use when the user asks for a small script, a quick tool, or a small code change that does not need the full SDD flow, or invokes /code-auto."
---

# Code Auto

Take **one small coding task** — a helper script, a quick tool, or a small code change — from a verbal prompt to working code and up-to-date docs, with as few interruptions as possible. It is self-contained: it uses no other skill and works in flows-only repos that have no `.agents/plans/` or SDD files. The only proof required is that the result matches the spec: no unit tests, no criteria file, no coverage work.

For a repeatable operational procedure, offer `flow-write` (when present) instead: `code-auto` builds a script a flow can call, not the flow itself.

## 1. Context and Authority

- **Manifest first:** Read `AGENTS.md` and `.agents/rules/routing.rule.md`, then the ADRs, rules (including `terms.rule.md`, and `authority.rule.md` / `data-handling.rule.md` when present), and `reference/*.ref.md` docs that touch the task, before reading code. Look facts up there and in the code instead of asking the user.
- **Pauses:** Stop only for (1) grilling questions, (2) a behavioral ambiguity or contradiction found mid-run, (3) an outside or irreversible action (see [Implement and Check](#6-implement-and-check)) or editing an existing test, (4) serious review findings, or (5) a task that turns out too big (Step 2). Everything else runs without approval stops.
- **Never** commit, push, or write secret values or personal data into the repo or `<task>.auto.md`. Scripts read credentials from environment variables.

## 2. Judge the Task

Judge the task before anything else and say the call in one line with the reason, for example: `Judged simple: one new script, one obvious behavior, writes only to outputs/.` The user may override it at any time; if they do, switch modes from the current step.

| Simple | Relatively complex |
| --- | --- |
| One script or one small, local change | Several files or modules, or an interface other code or flows use |
| One obvious behavior, few edge cases | Several behaviors, real trade-offs, or tricky edge cases |
| No new dependency or configuration | New dependency, configuration, or environment variable |
| Reads only, or writes only to local, easily redone output | Writes to outside systems, deletes or overwrites data, or touches money, auth, or personal data |

When in doubt, pick **relatively complex**.

**Too big for `code-auto`:** the task needs phased work, automated tests or acceptance criteria, or more than a day. Say so and stop. Recommend `sdd-auto` when present (it can pick up the same folder and seed its grilling from `<task>.auto.md`); otherwise ask the user whether to cut scope or go ahead as relatively complex.

## 3. Task Folder and `<task>.auto.md`

Name the task in dash-case (`<task>`) and give it its own folder:

- **The repo has `.agents/plans/`** (and `code` is not listed under `exempt_capabilities` in `.agents/rules/template-sync.rule.md`): `.agents/plans/<task>/<task>.auto.md`. The code goes where the repo's layout puts it (`source/` or the ecosystem's layout, `scripts/` for repo helper scripts).
- **Otherwise** (for example a flows-only repo): `scripts/<task>/<task>.auto.md`, with the script files in the same folder. A helper that serves only one flow goes in that flow's companion folder `.agents/flows/<flow>/` instead, linked from `<task>.auto.md`.

**Existing folder:** if `<task>.auto.md` already exists and was written by `code-auto`, resume it (see [Resume and follow-ups](#8-update-docs-and-close)). If the folder holds SDD files (`.spec.md`, `.planning.md`, `.criteria.md`) or an `sdd-auto` checkpoint, stop and suggest `sdd-auto` instead.

Create `<task>.auto.md` right after Step 2, say its path once so the user can rename it, and update it after every step and before any pause. Record the baseline first: the current `git status` summary, so review and doc updates see only this task's changes. Keep Markdown prose unwrapped (one line per paragraph) and leave out sections that do not apply.

```markdown
# <Title>

> Run by `code-auto`. Complexity: `simple` | `relatively complex`. Status: `in-progress` | `paused` | `completed`. Current step: `<step>`.

- **Started:** YYYY-MM-DD | **Baseline:** `<clean, or pre-existing changed/untracked files>`
- **Code:** links to the files this task created or changed

## Spec

One or two plain sentences: what this is for and who uses it.

- When <situation>, <observable outcome>.
- If <error or alternative>, <what happens instead>.
- How to run: `<command and arguments>` _(scripts and tools)_
- Out of scope: <what it deliberately does not do>

Assumptions: <details inferred rather than stated by the user>

## Plan

Approach: <one or two sentences>.

- [ ] 1. <step> — `<file>`

Risks: <none, or short list>

## Review

- **Serious:** <none, or findings with file:line and impact>
- **Minor:** <none, or findings>

## Log

- YYYY-MM-DD — <step> — <outcome: changed files, checks run and results, docs updated>

## Pending

- <human checks with exact steps and expected outcome, open decisions, or reason paused>
```

## 4. Grill and Write the Spec

Grill in the main agent. Ask **one question at a time**, each with a recommended answer, and wait for the reply.

- **Simple → light grilling:** ask only blocking essentials, where a guess risks building the wrong thing (often zero to two questions).
- **Relatively complex → standard grilling:** ask about genuine trade-offs, unclear boundaries, and high-impact scenarios (errors, empty or bad input, partial failure, reruns).
- **Both:** reuse answers already given in the chat; infer straightforward details and list them as assumptions; use the canonical terms in `terms.rule.md`; check the idea against ADRs and authority rules and raise any conflict.

Make sure the spec covers what a person needs to use the code later: what it is for, how it is run, its inputs (for example files in `inputs/`), its outputs (for example `outputs/`), any outside systems it reads or writes, the environment variable names it needs, and what happens on errors.

Record the result in `## Spec`: observable behavior in plain language close to the user's words, with no architecture, file edits, or test cases. No approval stop follows; move on.

## 5. Plan (Relatively Complex Only)

Fill `## Plan`: a one- or two-sentence approach, ordered checkbox steps naming the files to create or change, and real risks. Prefer the smallest design that meets the spec and reuse the repo's existing helpers and style. Do not plan tests or criteria. Skip this step for a simple task.

## 6. Implement and Check

- **Build** in small steps, following the plan in order when there is one. Prefer smaller, simpler code over clever patterns, follow existing conventions, and add no new dependency the spec did not settle (ask if one turns out to be needed). Put temporary files only in `scratch/<task>/`.
- **No tests:** write no unit tests, test suites, or criteria. Never edit or delete an existing test without explaining why and getting the user's permission.
- **Check against the spec:** walk every spec bullet and confirm the code does it. When the code can run safely — reads only, or writes only to `scratch/` or a harmless sample — run it once to confirm. Never run it against live outside systems, real data it would change, or anything irreversible without the user's go-ahead and any `authority.rule.md` gate; record such checks under `## Pending` as human checks with exact steps and the expected outcome. Never mark an unrun check as passed.
- If the spec turns out wrong or contradictory, stop and ask; then update `## Spec` before changing course.
- Tick plan steps and log changed files and check results in `<task>.auto.md`.

## 7. Review (Relatively Complex Only)

Run a read-only review of this task's changes (the diff since the baseline, including untracked files). Use a fresh subagent when the harness offers one, so the review is independent; otherwise review in the main agent and say it was not independent. Apply `.agents/personas/reviewer.agent.md` when present. Give the reviewer the spec, the plan, the baseline, the diff, and the relevant ADRs, rules, and `reference/*.ref.md` docs — never the implementer's own verdict. Check: does the code match the spec, is it safe (secrets, injection, destructive or outside writes), does it follow ADRs and authority rules, and is it no more complex than needed.

**Never auto-fix.** On a **serious** finding (spec not met, data loss, security problem, ADR or authority breach), stop, explain it plainly, and wait for directions. Record **minor** findings in `## Review` and report them at the end. Skip this step for a simple task.

## 8. Update Docs and Close

Compare what actually changed with the manifest, even where the spec or plan did not flag it:

- **Reference docs:** update every affected `.agents/reference/*.ref.md`. When the task added a script or command someone will run later, record how to run it in `commands.ref.md` (create it if missing). Record new prerequisites and environment variable names (never values) in `setup.ref.md`.
- **Flows:** fix steps in `.agents/flows/*.flow.md` that depend on behavior or interfaces this task changed. Wiring a new script into a flow changes how operations run, so ask first (or hand it to `flow-write`).
- **Other docs:** update `terms.rule.md` for new terms and any README that lists the changed items. Ask before creating or changing an ADR.
- **Routing:** add a `routing.rule.md` row for every new reference doc (such as a newly created `commands.ref.md`), and update an existing row when its doc now covers more, so the trigger still leads a future session to it. Never list skills or flows there.
- **Close:** delete `scratch/<task>/` (checking the path is inside the repo's `scratch/`) unless the user asked to keep it, and set `Status: completed`. **Do not archive:** the task folder stays where it is so a later session can find the spec and how to run the code.

**Resume and follow-ups:** when `<task>.auto.md` exists, read it, check the actual files and `git status`, and continue from the current step without redoing finished work. When the task is `completed` and the user asks for a change, reuse the folder: judge the change, grill only on what changes, update `## Spec` in place so it always describes the current behavior, and log the new round.

## 9. Final Report

Keep it short: the complexity call, a link to `<task>.auto.md`, changed and created files, how to run the result, what was checked and how, pending human checks, minor review findings (if any), and the docs and routing rows updated.
