---
name: pr-ready
description: "Checks whether the current branch is ready for a pull request against a named target branch: deterministic project checks (format, lint, typecheck, build, tests, and any repo-specific gates) plus a review of naming, coding standards, ADRs, references, and architecture. Reports every finding as a brief warning with clickable file links and never edits files. Use when the user asks for pr-ready, PR readiness, or a pre-PR check."
argument-hint: "Target branch name, for example main"
disable-model-invocation: true
---

# PR Ready

Read-only readiness check of the branch diff against a target branch. Every finding is a **warning**: the user may proceed to `pr-create` or fix and rerun this skill. Never edit, stage, commit, or push.

When multiple repositories are open in one workspace, operate on the target repository containing the branch under review — never on a template or coordination hub unless explicitly targeted.

## 1. Scope

1. Require the target branch name. If the user did not give one, ask. Offer the base of an open PR for this branch (`gh pr view --json baseRefName`) or the `github-pr-base-branch` git config as the suggestion; never assume `main`.
2. Run `git fetch origin <target>`, then compare against the merge base: `git diff --name-status -M origin/<target>...HEAD`. The three-dot form matters because branches may be stacked on other feature branches.
3. Note uncommitted changes and unpushed commits as warnings; they are not part of the PR. Review only the committed branch diff.
4. Load the rules, ADRs, and `reference/*.ref.md` docs the changed paths need through [`routing.rule.md`](../../rules/routing.rule.md). Always include [`terms.rule.md`](../../rules/terms.rule.md), `.agents/rules/testing.rule.md` (when present), and any coding-standards rules routed for the touched languages.

## 2. Deterministic checks

Run the repository's real verification commands from `.agents/reference/commands.ref.md` (when present) and any routed verification references or scripts; do not invent commands. Skip a check only when the project does not define it or the diff cannot affect it, and say so.

| Check | What to run | Warn on |
| --- | --- | --- |
| Format / style | project formatter check | any file the diff touched |
| Lint / static analysis | project linter or typechecker | findings in changed lines or files |
| Build | project build for affected targets | errors or new warnings |
| Integration / E2E / HIL | project integration, simulator, scenario, HIL, or end-to-end checks when applicable and runnable | any failure; note whether the scenario or test changed in this diff, and note any HIL/on-device checks pending human execution |
| Unit tests | project unit test suite (when used per `.agents/rules/testing.rule.md`) | any failure |
| Generated / protected paths | any rules governing generated or read-only directories | hand edits that violate project rules |
| Release / config safety | any release-readiness or config check defined by the project | debug-only or unsafe options left enabled |

## 3. Judgement checks

Review only lines the branch changed. Prefer a fresh subagent (adopting `.agents/personas/reviewer.agent.md` when present) that receives just the target, merge-base SHA, changed-file list, and rule/ADR/reference paths, not this chat.

- **Naming and coding standards** from the project's routed coding rules and conventions.
- **Terminology** matches [`terms.rule.md`](../../rules/terms.rule.md).
- **ADRs and architecture:** layer and module boundaries, ownership, dependency direction, files in the right directory, and conformance with [`adr/`](../../adr/).
- **Single source of truth and duplication** introduced by the diff.
- **Tests:** verification that misses the proof tier required by `.agents/rules/testing.rule.md` (when present), or newly added brittle, mock-heavy, or redundant unit tests. Do not warn on intentionally omitted unit tests when higher-level, HIL/on-device, or static/smoke proof satisfies `testing.rule.md`.
- **Docs in sync (check only — do not apply fixes):** verify whether the diff drifted from `.agents/reference/*.ref.md` (including `.agents/reference/commands.ref.md` for changed commands, flags, config, or defaults, and subsystem references for changed mechanics or interfaces), affected `.agents/flows/*.flow.md` procedures (when flows exist), accepted ADRs in [`adr/`](../../adr/) (flag contradictions without editing), `.agents/plans/backlog.plan.md` (completed backlog items still unchecked), or introduced broken relative links in `.agents/`.

High-signal filter: drop pre-existing issues, linter-catchable issues (the lint row covers them), style preferences, and anything you cannot point to in the code. Before reporting, re-read the code for each candidate and drop any that do not hold up. Quote the rule or ADR line for every standards or architecture warning.

## 4. Report

Keep each warning to one line. Link with workspace-relative paths so they open in the editor.

```markdown
## PR readiness against `<target>`: <n> warnings

Format pass · Lint 1 · Build pass · Unit tests pass · Integration pass

- ⚠️ Lint — [service.ts:42](source/service.ts#L42): unused error variable on fallback path.
- ⚠️ Architecture — [handler.ts:118](source/transport/handler.ts#L118): transport layer queries storage directly; `0001-layered-architecture.adr.md` says "…".
- ⚠️ Not in PR — 2 uncommitted files.
```

If there are no warnings, write `Ready for a PR against <target>: no warnings.` Always end with: `These are warnings only. Run pr-create new <target> to open the PR, or fix and rerun pr-ready <target>.`
