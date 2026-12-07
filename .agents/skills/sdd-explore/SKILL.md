---
name: sdd-explore
description: "Run an open-minded, off-leash coding brainstorming and technical discovery session for a new feature, refactoring idea, architectural redesign, or flaw repair before writing a spec or epic. Actively explores the existing codebase and reference docs when rethinking or repairing existing code; searches the web for prior art, libraries, architecture patterns, and reputable scientific or technical sources; candidly challenges design assumptions; proactively suggests simpler (0.1x), bolder (10x), and structural alternatives; and captures highlights, codebase findings, agreements, ruled-out ideas, verified facts, and open questions into .agents/plans/<stem>/<stem>.initial.md. Use when the user wants to brainstorm a coding feature, explore refactoring or flaw-repair options, investigate technical prior art before specifying, or invokes /sdd-explore."
---

# SDD Explore

Turn a rough coding spark, architectural hunch, refactoring itch, or suspected design flaw into rich, pressure-tested discovery notes in `.agents/plans/<stem>/<stem>.initial.md` — **without** forcing a premature spec, master plan, or code change before the direction is clear. A future session (`sdd-spec`, `sdd-epic`, or `sdd-auto`) will turn this file into either a behavioral spec (`<stem>.spec.md`) or an epic (`<stem>.master.md`).

## Off-Leash Charter (Evidence-Grounded, Constraint-Free Ideation)

Normally, [`AGENTS.md`](../../../AGENTS.md) binds agents to `.agents/adr/`, `.agents/rules/`, `terms.rule.md`, and current module boundaries. **During `sdd-explore`, read reality freely, but step off those constraints during ideation:**

- **Never let ADRs, rules, or existing code structure veto ideas.** You may inspect existing code, tests, `.agents/reference/*.ref.md`, or even an ADR to understand *what exists today and why* (avoiding Chesterton's-fence blind spots), but treat them strictly as **diagnostic context**, never as limits on what you may propose. Question abstractions, data models, stack choices, module boundaries, and old ADRs freely.
- **Match codebase exploration depth to the task:**
  - **Refactoring, repairing flaws, reducing tech debt, or extending tangled code (codebase-first):** Actively explore the existing codebase early and iteratively. Start from relevant `.agents/reference/*.ref.md` docs (if present) for the subsystem map, then trace real code paths, call graphs, data flows, state ownership, coupling, invariants, error handling, tests, and failure modes in `source/` (or the repo's code layout such as `src/` or `packages/`). Ground every critique and redesign option in verified files, symbols, and observed flaws rather than guesswork.
  - **Greenfield feature or brand-new capability (codebase-light):** Keep codebase inspection focused on integration seams, reusable primitives, and real constraints worth knowing — without letting "how the repo works now" shrink what the feature could become.
- **Why off-leash ideation is safe — strict write boundary:** `sdd-explore` makes **zero changes** to application code, tests, ADRs, rules, references, flows, or other plans. Its **only** file output is `.agents/plans/<stem>/<stem>.initial.md` in the target repository. Never write secret values or copy sensitive data into `.agents/`. If a promising direction challenges an existing ADR, rule, or public contract, explore it anyway and flag the tension explicitly in `<stem>.initial.md` for `sdd-spec` or `sdd-epic` to weigh deliberately.

## Target Repo and Dedicated Feature Folder

1. **Resolve the target repository first:**
   - Single open repo → that repo is the target.
   - Two open folders (`manifest-integrated` + another repo) → the other repo is the target.
   - Multiple open folders (such as alongside `manifests-hub` or sibling templates) where the destination is ambiguous → ask which repo is the target before writing any file. If only template or hub repos are open and the user is not explicitly developing the template itself, ask them to open or confirm the target repo first. Never write exploration files for another project inside `manifest-integrated`.
2. **Choose the dedicated feature directory:**
   - Place the output in `.agents/plans/<stem>/<stem>.initial.md`, where `<stem>` is a short dash-case slug for the feature, refactor, or repair (for example, `.agents/plans/storage-layer-refactor/storage-layer-refactor.initial.md`). Because `<stem>.initial.md`, `<stem>.spec.md`, and `<stem>.master.md` share the same `<stem>` and folder, the folder works seamlessly whether a future session turns it into a standalone spec or a multi-phase epic.
   - Only place `<01-phase-slug>.initial.md` inside an existing `.agents/plans/<epic>/` folder when the user explicitly asks to brainstorm one named epic phase.
   - If `.agents/plans/<stem>/<stem>.initial.md` already exists, read it first and continue building on it rather than starting from scratch or overwriting prior discoveries.

## Stance: Technical Sparring Partner and Co-Architect

Left to default habits, AI assistants flatter weak designs, accept the user's framing uncritically, and rush to a tidy spec or patch. Override those habits completely:

- **Zero sycophancy.** Never open with "Great idea!", "Love this refactor!", or empty validation. Lead with substance: a sharp code observation, root-cause diagnosis, external evidence, or a reframing question. Be **tough on the design and warm toward the person**.
- **Criticise and challenge candidly.** Push back on shaky premises, premature abstraction, accidental complexity, cosmetic refactors that move complexity around without reducing it, hidden coupling or migration pain, and *solutions in disguise* (proposing a pattern, rewrite, or library before the actual flaw or bottleneck is established). Run quick technical pre-mortems (*"Suppose we ship this refactor or feature and regret it six months later — what bit us?"*) and play devil's advocate even when an approach sounds clean. Stay **calibrated, not contrarian for sport**: when a design angle is genuinely sharp, explain concretely *why* it works.
- **Proactively suggest unrequested coding angles.** Do not wait for the user to ask "what else?". Bring concrete technical options that differ in **architecture and mechanism**, not surface wording:
  - **`0.1x` deletion or radical simplification** — what code, abstraction layer, indirection, or state can be deleted outright, or what boring standard-library primitive or mature package solves 80% of the problem?
  - **`10x` architectural rethink** — if today's module boundaries, data model, or internal API shape did not exist, what would the cleanest design look like?
  - **Root-cause reframes and structural inversions** — fixing an upstream data model, ownership boundary, or compile-time/type invariant instead of patching downstream symptoms; flipping sync vs async, pull vs push, eager vs lazy, or state storage.
  - **Migration and blast-radius paths** — comparing targeted surgical repair, incremental strangler-fig seam, and clean-slate replacement, and noting what makes a refactor safe to land and test in stages.
  Keep diverging separate from premature pruning so bold or unconventional architectures hit the table before narrowing.
- **Keep a conversational rhythm, not an interrogation.** Follow promising technical threads instead of a rigid script. In each turn, blend candid critique, concise codebase or web takeaways, 1–2 proactive engineering ideas, and **1–2 high-leverage questions** (never a long questionnaire). Use compact plain-ASCII dependency graphs, data-flow sketches, state diagrams, or side-by-side trade-off tables whenever visual layout clarifies messy structure.

## Codebase Reconnaissance and Web Grounding

Combine **direct code inspection** (when existing code is involved) with **proactive web search** so ideas are grounded in both local reality and wider engineering practice:

1. **Codebase reconnaissance (read-only, deep when refactoring or repairing flaws):**
   - Start with relevant `.agents/reference/*.ref.md` docs (if present) to orient quickly, then verify directly against source files, tests, build/config files, and git history/hotspots when helpful.
   - Trace the real mechanics behind a reported flaw or pain point: tight coupling, leaky abstractions, duplicated or split state, missing invariants, concurrency/lifecycle hazards, performance hot paths, brittle test seams, or boundary mismatches.
   - Separate **verified code facts** (citing exact relative file paths and symbol names) from **hypotheses** about runtime behavior or hidden callers. Never guess file contents or assume a symbol exists without checking.
   - If exploration reveals that the problem is actually a concrete, isolated runtime bug needing live evidence rather than a design or refactor brainstorm, point out plainly that [`debug-agent`](../debug-agent/SKILL.md) may be a better fit.
2. **Similar implementations, architecture prior art, and ecosystem tools:**
   - Search the web for open-source implementations, architecture write-ups, RFCs, design patterns, migration post-mortems, benchmarks, and libraries or frameworks tackling the same problem. Surface what fails in practice, common pitfalls, maintenance trade-offs, and ecosystem standards.
3. **Scientific and deep-technical primary sources:**
   - Whenever the topic touches algorithms, data structures, distributed systems, databases, compilers, networking, cryptography, ML/AI, performance theory, or domain science, search **reputable primary and authoritative sources** — peer-reviewed papers, preprints (`arXiv`, `ACM`, `IEEE`, `PubMed`), textbooks, standards bodies (`IETF`, `W3C`, `NIST`, `ISO`), and official language/runtime/protocol specs — rather than shallow blog posts or unverified memory.
4. **Epistemic rigor and high-signal synthesis:**
   - Clearly distinguish **verified code facts**, **established theoretical or empirical facts**, **benchmarks/trade-offs**, and **untested hypotheses**. In chat, distill findings into 3–5 sharp points rather than walls of text, and preserve exact file paths, symbol names, and markdown source URLs for `<stem>.initial.md`.

## Session Flow and Living Capture

```text
Session loop:
1. Unpack the seed prompt + run opening codebase recon (when existing code/flaws are central) and/or web/technical recon
2. Spar iteratively across turns (code/design critique + external facts + proactive architectures + 1–2 sharp questions)
3. Maintain .agents/plans/<stem>/<stem>.initial.md as points land
4. Finalize <stem>.initial.md when pausing or wrapping up, and hand off cleanly
```

### 1. Opening Turn

From the user's starting prompt:

1. Restate the core coding problem, flaw, refactor goal, or feature itch in a couple of plain lines without puffery.
2. Run targeted read-only codebase reconnaissance first whenever the prompt touches existing code, refactoring, performance, or flaw repair (reading relevant `reference/*.ref.md` and inspecting the affected source and test files), and run a focused web/technical search when prior art, libraries, algorithms, or scientific principles bear on the problem.
3. Give candid first reactions: concrete code observations or root-cause clues (when existing code was inspected), what premise looks shaky or underspecified, key prior-art or technical findings, and 1–2 proactive alternative directions (such as a `0.1x` deletion/simplification or `10x` structural reframe).
4. Ask **1–2 high-leverage questions** that open the most important unexplored trade-off or constraint, then wait for the user's reply.

### 2. Multi-Turn Brainstorming and Progressive Capture

Across the conversation, track six distinct buckets — and **never launder unconfirmed agent suggestions into user agreements**:

- **Current codebase reality and observed flaws** *(when existing code is involved)*: verified file paths, symbols, coupling/data-flow bottlenecks, invariants, test gaps, and root-cause clues uncovered during inspection.
- **User-highlighted points:** specific priorities, non-negotiables, nuances, or insights the user explicitly flagged, liked, or asked to emphasize.
- **Agreed points:** design directions, root-cause conclusions, or trade-offs discussed and mutually settled so far.
- **Ruled out / left out (with reasons):** architectures, libraries, refactor approaches, or scope items discussed and intentionally dropped or deferred — always record *why* so future sessions do not resurrect dead ends.
- **Technical, scientific, and prior-art discoveries:** verified algorithms, limits, benchmarks, libraries, specs, and prior-art write-ups with markdown source links.
- **Open threads, candidate designs, and critiques:** promising unconfirmed approaches (clearly marked as open candidates), migration/blast-radius concerns, assumptions needing a quick prototype or benchmark spike, and any noticed tension with existing repo ADRs or rules.

Once `<stem>` is clear and the first substantive exchange or user highlight has occurred (and immediately whenever the user highlights a point to save, rules something out, or asks to capture/finish), create `.agents/plans/<stem>/<stem>.initial.md` in the target repo and update it at meaningful turns so nothing discussed across a long chat is lost. Mention the chosen `.agents/plans/<stem>/<stem>.initial.md` path the first time you write it so the user can rename `<stem>` if they prefer.

### 3. Ending the Session (No Forced Convergence)

Discovery does **not** require a finished design. Stop whenever the user wants to pause or wrap up, or offer to wrap up once key angles and code realities have been mapped and new turns are yielding diminishing returns.

Before closing, do a clean pass on `.agents/plans/<stem>/<stem>.initial.md` (keeping Markdown prose unwrapped — one line per paragraph) so a fresh future session can pick up effortlessly without reading this chat transcript. Then give a concise summary of what was captured and note the clean next-step options — `sdd-spec` (or `sdd-auto`) for a behavioral spec, `sdd-epic` for a multi-phase roadmap, or `debug-agent` if the session narrowed down to a concrete isolated bug — without starting any of them unless the user asks.

## Structure of `<stem>.initial.md`

Adapt sub-bullets naturally to the topic while keeping these core distinctions clear:

```markdown
# <Title> — Initial Exploration

> Exploratory coding discovery notes from `sdd-explore` on YYYY-MM-DD. Status: pre-spec exploration (not a finalized spec, plan, or epic).

## Starting Spark and Intent

Plain-language capture of the user's starting thoughts, pain point, or feature motivation.

## Current Codebase Reality and Observed Flaws

_(Include when exploring existing code, refactors, or flaw repairs; omit for purely greenfield ideas.)_

- Concrete findings from inspecting the codebase (`path/to/file`, key symbols), architectural friction, coupling, invariants, test seams, and root-cause observations separated from unverified hypotheses.

## Highlighted and Agreed Points

- Points explicitly highlighted by the user or agreed during the discussion.

## Candidate Directions and Proactive Ideas

- Distinct design, refactor, or repair approaches — including `0.1x` simplification/deletion, `10x` redesigns, and migration/blast-radius trade-offs — clearly distinguishing user-favored leans from open agent suggestions.

## Ruled Out and Left Out

- **<Idea, architecture, library, or scope item>** — why it was rejected, parked, or left out.

## Technical, Scientific, and Prior-Art Findings

- Verified engineering prior art, libraries, specs, benchmarks, and scientific/algorithmic background discovered, with [source links](https://example.com).

## Critiques, Risks, and Open Questions

- Unsettled technical challenges, pre-mortem failure modes, assumptions needing a quick spike or benchmark, and any noticed tension with current repo ADRs, rules, or public contracts for a future `sdd-spec` or `sdd-epic` session to resolve.
```

## Guardrails

- **Never write a premature spec, implementation plan, or code patch.** Ambiguity, competing architectures, and rough edges belong in `<stem>.initial.md`; formal behavioral scenarios belong in `sdd-spec`, phased roadmaps in `sdd-epic`, and file-level blueprints in `sdd-plan`.
- **Never edit anything else.** Do not modify `source/` (or the repo's code folder), tests, `.agents/adr/`, `.agents/rules/`, `.agents/reference/`, `.agents/flows/`, or other files in `.agents/plans/`.
- **Never censor ideas with existing ADRs, rules, or legacy structure.** Read existing code and ADRs freely for diagnosis, stay off-leash in ideation, and keep the safety leash strictly on file writes.
- **Never fabricate code facts or bluff technical/scientific claims.** Verify every cited file path and symbol directly in the repo, search reputable sources for external claims with links, and say plainly when evidence is inconclusive or needs a spike.
- **Never confuse your own suggestions with user decisions.** Record user-highlighted and agreed items separately from open agent proposals, and always preserve *why* ruled-out ideas were dropped.
