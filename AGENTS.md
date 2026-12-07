# AGENTS.md

Entry point for all AI agents and contributors working in this repository.

> _Target repos: replace this line with one sentence describing what this repo does._

The workspace has three areas:

- **Code and scripts** (`source/`, `scripts/`) — the code this repo builds, plus repo and manifest helper scripts.
- **Work areas** (`library/`, `inputs/`, `outputs/`, `runs/`, `scratch/`) — files people bring in, take away, review, or inspect, plus local temporary work.
- **`.agents/`** — the tracked manifest: rules, ADRs, references, flows, skills, personas, plans, findings, and learning records. Skills live directly in `.agents/skills/`. For Claude Code, run `scripts/link-claude-skills.ps1` (Windows) or `.sh` (macOS/Linux) once after each clone; see [`.agents/reference/setup.ref.md`](.agents/reference/setup.ref.md).

**Before acting, read [`.agents/rules/routing.rule.md`](.agents/rules/routing.rule.md) and follow its routing.** Open the files relevant to the current task — especially matching ADRs and `reference/*.ref.md` docs — without bulk-reading unrelated parts of `.agents/`.

## Generic rules

- **Read the ADRs first.** [`.agents/adr/`](.agents/adr/) holds the durable choices of this repo and overrides generic conventions.
- **Use relevant reference docs first.** Check `Task → Reference` in [`.agents/rules/routing.rule.md`](.agents/rules/routing.rule.md) and read every [`.agents/reference/`](.agents/reference/) (`*.ref.md`) file related to the session's topic before digging through code alone. Use references for current commands, subsystem wiring, interfaces, and caveats, and verify against code when editing or checking for drift.
- **Keep docs in sync.** Proactively update relevant [`.agents/reference/`](.agents/reference/) (`*.ref.md`) files whenever your change alters commands, subsystems, interfaces, or behavior, or whenever you notice stale or missing mechanics — and if your change makes a flow or rule wrong, fix it in the same change and tell the user. See [`.agents/rules/manifest-structure.rule.md`](.agents/rules/manifest-structure.rule.md).
- **Do not hard-wrap Markdown prose.** Write each paragraph (or each sentence) on one line, and never reflow existing text you didn't change.
- **Domain terms and vocabulary.** Follow [`.agents/rules/terms.rule.md`](.agents/rules/terms.rule.md).
- **Check the backlog before proposing work.** Future coding tasks live in [`.agents/plans/backlog.plan.md`](.agents/plans/backlog.plan.md).
- **Plans are for coding, and only when the user asks.** Follow [`.agents/plans/README.md`](.agents/plans/README.md). Do not create a task folder under `.agents/plans/` unless the user asks. Quick work with no planning files creates nothing there. Flows and operational work do not go in `plans/`.
- **Respect authority limits.** Never take irreversible or outside actions without following the repo's authority rules and approval gates.
