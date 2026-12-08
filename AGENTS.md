# [AGENTS.md](http://AGENTS.md)

Entry point for all AI agents and contributors working in this repository.

> _Target repos: replace this line with one sentence describing what this repo does._

The workspace has three areas:

- **Code and scripts** (`source/`, `scripts/`) — the code this repo builds, plus repo and manifest helper scripts.
- **Work areas** (`library/`, `inputs/`, `outputs/`, `runs/`, `scratch/`) — files people bring in, take away, review, or inspect, plus local temporary work.
- `.agents/` — the agent manifest: rules, ADRs, references, flows, skills, personas, plans, findings, and learning records. This is the shared space for the user and the agents to store the knowledge, rules, plans and procedures. 

**Before acting, read** [`.agents/rules/routing.rule.md`](.agents/rules/routing.rule.md) **and follow its routing.** Open the files relevant to the current task — especially matching ADRs and `reference/*.ref.md` docs — without bulk-reading unrelated parts of `.agents/`. 

## Generic rules

- **Read the ADRs first.** [`.agents/adr/`](.agents/adr/) holds the durable choices of this repo and overrides generic conventions.
- **Use relevant reference docs first.** Check `Task → Reference` in [`.agents/rules/routing.rule.md`](.agents/rules/routing.rule.md) and read every [`.agents/reference/`](.agents/reference/) (`*.ref.md`) file related to the session's topic before digging through code alone. Use references for design notes, current commands, subsystem wiring, interfaces, and caveats, and verify against code when editing or checking for drift. They are kept up-to-date by the user and the agents. You may be able to get your required information from the references, without digging through the code.
- **Keep docs in sync.** Proactively update relevant [`.agents/reference/`](.agents/reference/) (`*.ref.md`) files whenever your change alters commands, subsystems, interfaces, or behavior, or whenever you notice stale or missing mechanics — and if your change makes a flow or rule wrong, fix it in the same change and tell the user. See [`.agents/rules/manifest-structure.rule.md`](.agents/rules/manifest-structure.rule.md).
- **Do not hard-wrap Markdown prose.** Write each paragraph (or each sentence) on one line, and never reflow existing text you didn't change.
- **Domain terms and vocabulary.** Follow [`.agents/rules/terms.rule.md`](.agents/rules/terms.rule.md). Use the terms and vocabulary defined in the terms file.
- **Plans** are for coding only (not flows). Create a plan subdirectory only when the user asks.
- **Respect authority limits.** Never take irreversible or outside actions without following the repo's authority rules and approval gates.
