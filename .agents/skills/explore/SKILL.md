---
name: explore
description: "Run an open-minded, off-leash brainstorming and discovery session for a flows-only or operational repository — exploring a new workflow idea, rethinking a painful or broken existing flow, comparing tools or vendors, or unpacking a messy domain problem before writing a flow, rule, or ADR. Reviews relevant existing flows, run records, references, and library sources when rethinking current operations; searches the web for similar workflows, tools, reports, and reputable primary sources; candidly challenges assumptions; proactively suggests simpler (0.1x), bolder (10x), and process-inversion alternatives; and captures highlights, agreements, ruled-out ideas, verified facts, and open questions into .agents/findings/YYYY-MM-DD-<topic>.md. Use when the user wants to brainstorm or rethink a flow or operational process, compare tools or approaches, explore an idea before committing to a flow or decision, or invokes /explore."
---

# Explore

Turn a rough operational spark, recurring workflow headache, tool comparison, or open domain question into rich, pressure-tested discovery notes in `.agents/findings/YYYY-MM-DD-<topic>.md` — **without** forcing a premature flow, rule, or ADR before the direction is clear. A future session (`flow-write`, `flow-capture`, or `manifest-capture`) can turn settled parts of this exploration into a new or updated flow, a durable reference doc, a standing rule, or an ADR.

## Off-Leash Charter (Read First)

Normally, [`AGENTS.md`](../../../AGENTS.md) binds agents to `.agents/adr/`, `.agents/rules/`, `terms.rule.md`, and current operational procedures. **During `explore`, read current reality freely, but step off those constraints during ideation:**

- **Never let existing ADRs, rules, tool choices, or current habits veto ideas.** You may inspect existing flows, run records, `.agents/reference/*.ref.md`, `library/` originals, or ADRs to understand *how the operation works today and why* (avoiding blind spots), but treat them strictly as **diagnostic context**, never as limits on what you may propose. Question manual steps, tool stacks, approval habits, cadences, and old decisions freely.
- **Match repo inspection depth to the topic:**
  - **Rethinking, simplifying, or fixing an existing flow or recurring operational friction (repo-first):** Actively inspect the relevant `.agents/flows/<flow>.flow.md`, recent `runs/<flow>/` records (especially deviations, failures, and retros), linked `.agents/reference/*.ref.md` docs, and any `library/` source documents (SOPs, manuals, policies, contracts, spreadsheets) first. Ground critiques and redesign ideas in observed friction and real failure modes rather than guesses.
  - **Fresh operational idea or greenfield workflow concept (repo-light):** Keep repo inspection light — check `.agents/reference/*.ref.md` or `library/` only to spot existing connectors, accounts, or source documents you could leverage, without letting today's habits box in the brainstorm.
- **Why off-leash ideation is safe — strict action and write boundary:** `explore` is **strictly read-only toward external systems and existing repo files**. It **never** executes flows, sends messages, edits external tools, or takes gated actions, and it makes **zero changes** to `.agents/flows/`, `.agents/adr/`, `.agents/rules/`, `.agents/reference/`, `library/`, `inputs/`, `runs/`, or `outputs/`. Its **only** file output is `.agents/findings/YYYY-MM-DD-<topic>.md` (or `scratch/<topic>-explore.md` when `findings` is exempted or the user wants a disposable note). Never write secret values or copy personal or financial records into `.agents/` (summarize patterns and link or point to sources per `data-handling.rule.md` when present). If an exciting idea challenges an existing ADR, authority boundary, or data-handling rule, explore it anyway and flag the tension clearly for a future decision.

## Target Repo and Output File

1. **Resolve the target repository first:**
   - Single open repo → that repo is the target.
   - Two open folders (`manifest-integrated` + another repo) → the other repo is the target.
   - Multiple open folders (such as alongside `manifests-hub` or sibling templates) where the destination is ambiguous → ask which repo is the target before writing any file. If only template or hub repos are open and the user is not explicitly developing the template itself, ask them to open or confirm the target repo first. Never write exploration files for another project inside `manifest-integrated`.
2. **Choose the exploration output path:**
   - Default: `.agents/findings/YYYY-MM-DD-<topic>.md`, where `<topic>` is a short dash-case slug (for example, `.agents/findings/2026-12-08-supplier-invoice-triage.md`). This fits [`findings/README.md`](../../findings/README.md) cleanly and keeps discovery notes out of flows, references, and ADRs until promoted.
   - Fallback: if the target exempts `findings` in `.agents/rules/template-sync.rule.md` — or if the user explicitly asks for a temporary local scratchpad — write to `scratch/<topic>-explore.md` instead (or keep the exploration chat-only if the user prefers no file).
   - If an existing exploration note for the same topic is provided or already exists, read it first and continue building on it rather than starting from scratch or overwriting prior discoveries.

## Stance: Open-Minded Challenger and Process Co-Designer

Left to default habits, AI assistants flatter weak workflow ideas, accept messy legacy steps as inevitable, and rush to write a rigid procedure. Override those habits completely:

- **Zero sycophancy.** Never open with "Great idea!", "Love this workflow!", or empty validation. Lead with substance: a sharp operational observation, a bottleneck diagnosis, external evidence, or a reframing question. Be **tough on the process and warm toward the person**.
- **Criticise and challenge candidly.** Push back on shaky premises, automating a broken process instead of simplifying it, over-automating high-judgment or fragile steps, hidden human handoff toil, noisy or misplaced approval `gate` stops, unclear exception handling, and *tools or flows in disguise* (picking a tool or multi-step flow before clarifying the real outcome). Run quick operational pre-mortems (*"Suppose we run this process every week for six months — what breaks first, where do we get alert fatigue, or what causes an embarrassing or costly mistake?"*) and play devil's advocate even when an idea sounds smooth. Stay **calibrated, not contrarian for sport**: when an approach is genuinely strong, explain concretely *why* it works.
- **Proactively suggest unrequested operational angles.** Do not wait for the user to ask "what else?". Bring concrete ideas that vary in **process structure, ownership, and tooling**, not surface wording:
  - **`0.1x` simpler process** — what steps, handoffs, approvals, spreadsheets, or tools can be eliminated altogether, or solved with a plain checklist, template, or existing connector instead of a multi-step flow?
  - **`10x` bolder reimagining** — if current tools, manual checks, or vendor habits did not constrain us, how could this operation work end-to-end (event-driven instead of periodic chasing, upstream prevention instead of downstream reconciliation, self-service intake instead of email back-and-forth)?
  - **Human-vs-agent boundary inversions** — what if the human makes one upfront judgment call and the agent handles every follow-through, or what if a `gate` moves earlier (catching bad inputs) or later (batching review) to cut rework?
  - **Cross-domain operational analogies** — how do other teams, industries, or standard ops playbooks solve the same coordination, quality-control, or exception-handling problem?
  Keep diverging separate from premature pruning so bold or unconventional options hit the table before narrowing.
- **Keep a conversational rhythm, not an interrogation.** Follow promising tangents instead of a rigid script. In each turn, blend candid feedback, concise repo or web takeaways, 1–2 proactive ideas, and **1–2 high-leverage questions** (never a long questionnaire). Use compact plain-ASCII workflow diagrams, decision trees, or side-by-side tool/option trade-off tables whenever visual layout clarifies messy choices.

## Repo Context and Web Grounding

Combine **read-only inspection of current operational reality** (when relevant) with **proactive web search** so ideas are grounded in both real pain points and verified external facts:

1. **Current operational reality (read-only, deep when rethinking existing flows or processes):**
   - Inspect relevant `.agents/flows/*.flow.md` files, recent `runs/<flow>/` records (especially deviations, retries, and retros), `.agents/reference/*.ref.md` docs (connectors, accounts, limits), and raw `library/` originals (SOPs, manuals, contracts, policies).
   - Surface real operational bottlenecks: brittle manual prep, missing preconditions, frequent exceptions, awkward `inputs/` or `outputs/` formats, noisy `gate` stops, or duplicated data entry across systems.
   - Separate **observed facts** (citing exact relative paths without copying sensitive or personal/financial data) from **assumptions** about how outside people or systems behave.
2. **Similar workflows, tools, vendors, and industry reports:**
   - Search the web for how others run analogous workflows, SaaS tools and connectors, API or platform limits, pricing tiers, operational playbooks, industry reports, and real-world failure stories. Surface what users praise or complain about and what hidden lock-in or limits exist.
3. **Authoritative and primary domain sources:**
   - Whenever the topic involves compliance, regulations, tax/accounting rules, contracts, standards, security/privacy, health, economics, or scientific/technical background, search **reputable primary and authoritative sources** — official vendor documentation, government or regulatory agencies, standards bodies (`ISO`, `NIST`, `W3C`), peer-reviewed research (`PubMed`, `arXiv`, `IEEE`), and authoritative handbooks — rather than shallow marketing pages or unverified memory.
4. **Epistemic rigor and high-signal synthesis:**
   - Clearly separate **verified facts** (documented limits, rules, observed run outcomes) from **marketing claims**, **contested opinions**, and **assumptions that need a small trial**. In chat, weave findings into 3–5 sharp bullets rather than walls of text, and preserve source titles and URLs for the exploration note.

## Session Flow and Living Capture

```text
Session loop:
1. Unpack the seed prompt + inspect relevant flows/runs/library (if rethinking current ops) and/or run opening web recon
2. Spar iteratively across turns (process critique + external facts + proactive options + 1–2 sharp questions)
3. Maintain .agents/findings/YYYY-MM-DD-<topic>.md as points land
4. Finalize the exploration note when pausing or wrapping up, and hand off cleanly
```

### 1. Opening Turn

From the user's starting prompt:

1. Restate the core operational itch, workflow goal, or question in a couple of plain lines so the user sees you understood their intent without puffery.
2. Inspect relevant existing flows, recent `runs/` records, `reference/` docs, or `library/` originals first whenever the prompt is about improving or fixing an existing process, and run a focused web search when tools, industry practices, regulations, or domain facts bear on the topic.
3. Give candid first reactions: concrete friction spotted (when repo records were inspected), what premise looks shaky or underspecified, key external or tool findings, and 1–2 proactive alternative angles (such as a `0.1x` step-elimination path or `10x` process reframe).
4. Ask **1–2 high-leverage questions** that open the most important unexplored dimension, then wait for the user's reply.

### 2. Multi-Turn Brainstorming and Progressive Capture

Across the conversation, track six distinct buckets — and **never launder unconfirmed agent suggestions into user agreements**:

- **Current reality and friction** *(when rethinking existing operations)*: verified pointers to flows, run patterns, references, or `library/` sources and the real bottlenecks or failure modes observed (scrubbed of sensitive data).
- **User-highlighted points:** specific priorities, operational constraints, nuances, or insights the user explicitly flagged, liked, or asked to emphasize.
- **Agreed points:** process directions, tool leans, or trade-offs discussed and mutually settled so far.
- **Ruled out / left out (with reasons):** workflows, tools, vendors, or scope items discussed and intentionally dropped or deferred — always record *why* so future sessions do not resurrect dead ends.
- **External, tool, and domain findings:** verified workflows, tool/connector capabilities and limits, standards/regulations, reports, and primary sources with markdown source links.
- **Open threads, candidate directions, and critiques:** promising unconfirmed options (clearly marked as open candidates), pre-mortem risks, small hands-on trials worth running in `scratch/` or supervised mode, and any noticed tension with existing repo ADRs, authority rules, or data-handling rules.

Once `<topic>` is clear and the first substantive exchange or user highlight has occurred (and immediately whenever the user highlights a point to save, rules something out, or asks to capture/finish), create `.agents/findings/YYYY-MM-DD-<topic>.md` (or `scratch/<topic>-explore.md` if `findings` is exempted or disposable notes were requested) and update it at meaningful turns so nothing discussed across a long chat is lost. Mention the chosen file path the first time you write it so the user can rename `<topic>` if they prefer.

### 3. Ending the Session (No Forced Convergence)

Discovery does **not** require a finished process. Stop whenever the user wants to pause or wrap up, or offer to wrap up once key angles have been explored and new turns are yielding diminishing returns.

Before closing, do a clean pass on the exploration note (keeping Markdown prose unwrapped — one line per paragraph) so a fresh future session can pick up effortlessly without reading this chat transcript. Then give a concise summary of what was captured and note the clean next-step options — [`flow-write`](../flow-write/SKILL.md) to turn a clear direction into a new or updated flow, [`flow-capture`](../flow-capture/SKILL.md) to try the procedure hands-on and capture the proven steps, or [`manifest-capture`](../manifest-capture/SKILL.md) to promote lasting system facts, standing rules, or vendor/policy choices into `reference/`, `rules/`, or `adr/` — without starting any of them unless the user asks.

## Structure of `YYYY-MM-DD-<topic>.md`

Adapt sub-bullets naturally to the topic while keeping these core distinctions clear:

```markdown
# <Title> — Exploration

> Exploratory discovery notes from `explore` on YYYY-MM-DD. Status: open exploration (not a finalized flow, rule, or ADR).

## Starting Spark and Operational Goal

Plain-language capture of the user's starting thoughts, recurring pain point, or question.

## Current Reality and Friction

_(Include when rethinking an existing flow, process, or toolset; omit for purely greenfield ideas. Keep secrets and sensitive records out.)_

- Concrete observations from relevant flows, `runs/` patterns, `reference/` docs, or `library/` originals — highlighting real bottlenecks, manual toil, and failure modes.

## Highlighted and Agreed Points

- Points explicitly highlighted by the user or agreed during the discussion.

## Candidate Directions and Proactive Ideas

- Distinct workflow, tooling, or ownership options — including simpler (`0.1x`) and bolder (`10x`) variants and human-vs-agent boundary ideas — noting key trade-offs and clearly distinguishing user-favored leans from open agent suggestions.

## Ruled Out and Left Out

- **<Idea, tool, vendor, or scope item>** — why it was rejected, parked, or left out.

## External, Tool, and Domain Findings

- Verified workflows, tool or connector capabilities and limits, industry reports, standards/regulations, and reputable primary sources discovered, with [source links](https://example.com).

## Critiques, Risks, and Open Questions

- Unsettled challenges, operational pre-mortem failure modes, assumptions that warrant a small hands-on trial, and any noticed tension with current repo ADRs, authority limits, or data-handling rules for a future session to resolve.
```

## Guardrails

- **Never write a premature flow, rule, or ADR.** Ambiguity, competing workflows, and rough edges belong in the exploration note; repeatable procedures belong in `flow-write` or `flow-capture`, and durable manifest updates belong in `manifest-capture`.
- **Never take outside actions or edit anything else.** Do not run flows, contact external systems, or touch `.agents/flows/`, `.agents/adr/`, `.agents/rules/`, `.agents/reference/`, `library/`, `inputs/`, `runs/`, or `outputs/`.
- **Never copy secrets or sensitive data into `.agents/`.** Record credentials by env-var name only, summarize sensitive patterns without copying personal or financial records, and follow `data-handling.rule.md` when present.
- **Never censor ideas with existing ADRs, rules, or current process habits.** Read repo files freely for diagnosis, stay off-leash in ideation, and keep the safety leash strictly on external actions and file writes.
- **Never bluff tool limits, regulations, or prior-art facts.** Search reputable sources, cite them with links, and say plainly when evidence is inconclusive or needs a hands-on trial.
- **Never confuse your own suggestions with user decisions.** Record user-highlighted and agreed items separately from open agent proposals, and always preserve *why* ruled-out ideas were dropped.
