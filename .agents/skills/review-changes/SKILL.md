---
name: review-changes
description: "Review staged, unstaged, and untracked changes for bugs, architecture violations, and newly introduced technical debt. Use for a read-only review of uncommitted changes or a pre-commit review."
---

# Review Changes

Review the current working tree. This is read-only: do not edit files, apply fixes, stage changes, or create commits.

Use the [`reviewer`](../../personas/reviewer.agent.md) persona when present.

## Review procedure

1. Read the repo's root [`AGENTS.md`](../../../AGENTS.md) and [routing rule](../../rules/routing.rule.md). Load the rules (including `.agents/rules/testing.rule.md` when present), ADRs, `reference/*.ref.md` files, specs, plans, and terms relevant to the changed behavior before digging through code alone.
2. Check `git status --short --untracked-files=all`, `git diff --cached` for staged changes, and `git diff` for unstaged changes. Read the relevant untracked files directly because normal diffs omit them. When a file has both staged and unstaged edits, check their interaction as well as each diff.
3. Infer the intended behavior from the request, spec, plan or criteria, changed tests, existing interfaces, and nearby code. A successful build alone is not evidence that the behavior is correct.
4. Trace changed behavior through callers, callees, trust and data boundaries, error paths, state transitions, concurrency, and cleanup. Read unchanged code only where it helps prove or disprove an issue introduced by the changes.
5. Review in this order:
   - **Bugs and regressions:** incorrect logic, edge cases, error handling, security failures, races, resource leaks, compatibility breaks, and missing validation.
   - **Architecture flaws:** violated ADRs, broken boundaries or dependency direction, misplaced responsibilities, leaky abstractions, and inconsistent domain models.
   - **New technical debt:** duplication, brittle shortcuts, hidden coupling, avoidable complexity, duplicated sources of truth, stale `reference/*.ref.md` docs that no longer match changed commands, interfaces, or mechanics, verification gaps that violate `.agents/rules/testing.rule.md` (when present) or carry a concrete failure/maintenance cost, and newly added brittle, mock-heavy, or redundant unit tests.
6. Use focused, non-mutating diagnostics when they materially strengthen a finding.

## Evidence standard

Report an issue only if the uncommitted changes introduced or materially worsened it, you can explain a concrete failure mode or maintenance cost, you can identify its file and line or symbol, and you can suggest a specific fix. Consolidate findings with the same root cause. Omit style preferences, speculation, praise, and unrelated problems.

## Report format

List findings from highest to lowest severity:

```markdown
## Findings

### [P1] Short actionable title
- Location: `path/to/file.ext:line` (`symbol`)
- Category: Bug | Architecture | Technical debt
- Evidence: What the changed code does and the concrete scenario that exposes the issue.
- Impact: Why it matters.
- Suggested fix: The smallest sound change; do not apply it.
```

- **P0 — Critical:** immediate data loss, security compromise, or system-wide outage.
- **P1 — High:** likely production failure, major regression, or serious architecture violation.
- **P2 — Medium:** real bug in a narrower case or technical debt with a concrete near-term cost.
- **P3 — Low:** local, non-urgent issue still worth fixing before commit.

If there are no qualifying findings, write: `No actionable issues found in the uncommitted changes.`

End a report containing findings with: `I have not changed any files. Which findings would you like me to fix?` Wait for explicit instructions before applying a fix.
