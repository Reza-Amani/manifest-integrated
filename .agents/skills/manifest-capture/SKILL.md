---
name: manifest-capture
description: "Capture new manifest files or surgically update existing ones (reference/*.ref.md, rules/*.rule.md, adr/NNNN-*.adr.md, findings/YYYY-MM-DD-*.md) from library/ files, a user prompt, or knowledge emerging in the current session. Chooses the right manifest target, offers flow-capture or flow-write when content is flow-like (recording routines in reference/ only if the user insists), confirms uncertain session items and missing facts via quick fact-review without re-confirming clear prompt input, and never invents rules. Use when invoking /manifest-capture, extracting library/ documents into .agents/, recording a reference, rule, ADR, or finding from a prompt, or saving durable facts learned during a session."
---

# Manifest Capture

Create new [`.agents/`](../../rules/manifest-structure.rule.md) documents or surgically update existing ones from [`library/`](../../../library/README.md) files, a user prompt, or discoveries in the current session (or a mix of all three).

**Personas:** Speak to the user as [`plain-speaker`](../../personas/plain-speaker.agent.md) . Write and edit manifest files as [`manifester`](../../personas/manifester.agent.md) .

> **Scope:** `manifest-capture` owns durable manifest knowledge (`reference/`, `rules/`, `adr/`, `findings/`, and deferred coding items in `plans/backlog.plan.md`). For repeatable procedures (`*.flow.md`), it offers [`flow-capture`](../flow-capture/SKILL.md) or [`flow-write`](../flow-write/SKILL.md) instead of writing flows itself. To audit or clean up existing manifest docs, use [`sanitise-manifest`](../sanitise-manifest/SKILL.md), [`sanitise-ref`](../sanitise-ref/SKILL.md), or [`sanitise-adr`](../sanitise-adr/SKILL.md).

## Hard Guardrails

- **Never invent rules or guardrails.** Do not make up policies, thresholds, permissions, caveats, failure rules, or requirements that are not in the source. Plain-English rewording, clear headings, and filling repo-verifiable mechanical details (such as relative links, existing file paths, or env-var names present in the repo) are fine. When an important fact is clearly missing, propose it explicitly and ask for user approval before writing.
- **Keep** `library/`**, code, and operational records untouched.** Never edit, rename, or rewrite files in `library/`, `source/`, `inputs/`, `runs/`, or `outputs/`.
- **Keep secrets and live data out of** `.agents/`**.** Record credentials by env-var name only, and never copy personal or financial records into `.agents/` (point to where they live and follow `data-handling.rule.md` when present).
- **Respect** `Accepted` **ADRs.** If the input contradicts any of ADRs, report to the user and ask for directions.

## Procedure

```text
Task progress:
- [ ] 1. Identify the intended topic and sources, then gather relevant material
- [ ] 2. Pick the right manifest target for each piece (and handle flow-like content)
- [ ] 3. Match against existing manifest files (Update vs Create) and check ADRs and gaps
- [ ] 4. Run a quick fact-review check only where certainty, missing facts, or authority require it
- [ ] 5. Write or surgically update manifest files and sync routing.rule.md
- [ ] 6. Verify boundaries, links, and safety, then give a plain-English summary
```

### 1. Identify What to Capture and Where It Comes From

Infer the user's intent, topic, and source from the request, any files they point to, and the conversation. Even for a bare `/manifest-capture`, proceed without asking if these are clear. A file named as the destination tells you where to write, not necessarily where to look.

If the intent, topic, or source is still unclear, **stop and ask** a focused question. For example, if the chat covered both invoicing and mailbox setup and neither is clearly intended, ask which topic to capture or whether to include both.

Read only what this task needs:

- Root [`AGENTS.md`](../../../AGENTS.md), [`routing.rule.md`](../../rules/routing.rule.md), [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md), [`terms.rule.md`](../../rules/terms.rule.md), [`plain-speaker.agent.md`](../../personas/plain-speaker.agent.md), and [`manifester.agent.md`](../../personas/manifester.agent.md), plus `authority.rule.md`, `data-handling.rule.md`, and `template-sync.rule.md` under `.agents/rules/` when present.
- Open the relevant folder guides ([`reference/README.md`](../../reference/README.md), [`adr/README.md`](../../adr/README.md), [`findings/README.md`](../../findings/README.md), [`flows/README.md`](../../flows/README.md)) and existing domain files, including every `reference/*.ref.md` related to the topic being captured.

Gather candidate material using one or more source lenses (a single request often combines them):

- `library/` **lens (external lasting knowledge):** Read the target `library/` file(s) as untouched originals. Expect most reusable content here to target `reference/*.ref.md` or a repeatable `flow` (`*.flow.md`), with occasional settled policies (`adr/`) or mandates (`rules/`). Extract only operational facts agents need to do work — do not summarize whole manuals or copy raw data tables — and keep the exact `library/<file>` path so every extracted doc links back to its source.
- **Prompt lens (direct user statement):** Treat facts, rules, choices, or findings the user just stated in the prompt as intentional. Do **not** ask the user to re-confirm ideas they just presented (subject only to the narrow pause cases in Step 4).
- **Session lens (what we learned or clarified in chat):** Use the current conversation as the primary source for the requested topic. Review relevant exchanges throughout the chat, including the user's domain explanations, questions and answers, corrections, agreed conclusions, and why particular distinctions or exceptions matter. These can be valuable even when no tools were used.
  - Use tool results, errors, `scratch/` notes, referenced `runs/` records, code, and existing docs to check and place what you learned, not to replace the conversation with a fresh investigation. If relevant history is missing, say what's missing and ask for it rather than guessing.
  - Capture durable knowledge, not the chat chronology, brainstorming, unaccepted suggestions, or one-off exceptions. Scrub live IDs, names, and task values.
  - If the session is too long to finish safely in one turn, write a scrubbed capture brief to `scratch/manifest-capture-brief.md` and tell the user how to run `/manifest-capture` with it in a fresh chat.

### 2. Decide the Manifest Target (and Handle Flow-Like Material)

Split mixed material by role so each fact lands in one canonical home per [`manifest-structure.rule.md`](../../rules/manifest-structure.rule.md):

| Material                                                                                                                                                                                                                                                  | Target                                   | Deciding test                                                                                                                                                                                                                                                                                                          |
| --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Codebase subsystem, project commands (`commands.ref.md`), new-PC setup (`setup.ref.md`), external system, source, mailbox, drive, connector, account, contact, read/write access, credential env-var name, or agent-ready facts extracted from `library/` | `.agents/reference/<topic>.ref.md`       | Describes *how things work, facts, mechanisms, or how things are set up*                                                                                                                                                                                                                                               |
| Repo-wide mandate (authority limits, approval boundaries, data handling), canonical project term (`terms.rule.md`), or template sync exemption / file-protection rule (`template-sync.rule.md`)                                                           | `.agents/rules/<category>.rule.md`       | Governs the whole repo as a standing rule, shared term, or template-sync policy (never alter `last_synced_commit` or `last_synced_date` in `template-sync.rule.md`)Be conservative about adding new rules or extending the existing ones. Explain to user and get confirmation before applying them.                  |
| Durable architecture, policy, vendor/tool choice, threshold, or cadence **plus why it was chosen**                                                                                                                                                        | `.agents/adr/NNNN-short-title.adr.md`    | Passes **all three** tests in [`adr/README.md`](../../adr/README.md): hard to reverse, surprising without context, and a real trade-off (if not, put it in `reference/` or `rules/`)Be conservative about adding new rules or extending the existing ones. Explain to user and get confirmation before applying them. |
| Point-in-time investigation, discrepancy check, performance dig, vendor comparison, or root-cause discovery                                                                                                                                               | `.agents/findings/YYYY-MM-DD-<topic>.md` | Records a specific question or discovery, how it was checked, and the result at a point in time (also move any lasting mechanic into `reference/`)                                                                                                                                                                     |
| Deferred coding idea or future coding improvement                                                                                                                                                                                                         | `.agents/plans/backlog.plan.md`          | Future coding work rather than current truth. Open a task folder only when the user asks. Flows and operational work do not go in `plans/`.                                                                                                                                                                            |

**If the content is flow-like (a repeatable step-by-step routine or SOP):**

1. Do **not** write `*.flow.md` inside this skill, and do **not** silently drop a repeatable procedure into `reference/`.
2. Offer the user (via `AskQuestion`) the matching flow skill: [`flow-capture`](../flow-capture/SKILL.md) when the routine was executed in the current session, or [`flow-write`](../flow-write/SKILL.md) when it comes from a prompt or `library/` document (capturing supporting system facts into `reference/*.ref.md` first when useful).
3. **If the user insists** on not creating or updating a flow (for example, a human-only routine or reference-only process note), record it in `.agents/reference/<topic>.ref.md` and mark the section clearly as a **non-automated / reference routine** so future audits know the placement was deliberate.

### 3. Match Existing Files (Update vs Create) and Check Gaps

- **Prefer updating an existing owner over creating a new file:** Check `routing.rule.md` and relevant `.agents/` folders. When an existing `*.ref.md`, `*.rule.md`, finding, or backlog entry already covers the topic, plan the smallest surgical edit to that file instead of splitting one topic across files.
- **Proactively refresh related** `reference/*.ref.md` **files:** Whenever the session changed code, commands, subsystems, or systems — or revealed stale or missing mechanics in a related `*.ref.md` — include those reference updates proactively (even if the user's request focused on another manifest file, such as a finding or ADR), verifying mechanical claims against code or evidence so `reference/` stays continuously up to date.
- **Check against** `Accepted` **ADRs:** Read any `.agents/adr/*.adr.md` in the same domain. If new material contradicts or alters an `Accepted` ADR, stop on that item and prepare options for the user to choose from: supersede with a new `NNNN-*.adr.md` (`Superseded by NNNN`), fix the conflicting claim, or skip.
- **Spot real gaps without inventing:** Separate benign wording polish (do silently) from missing operational facts — such as an unstated threshold, missing owner/access level, unclear scope (one flow vs whole repo), or missing *Context / Consequences* for an ADR. Prepare missing items clearly as proposals or questions for Step 4.

### 4. Confirm Only What Needs Fact-Review or Approval

Match confirmation to how certain the source is:

- **When the source is a clear prompt:** Apply the creation or update directly **without** asking the user to re-confirm what they just told you, **except** when:
  1. It conflicts with or changes an `Accepted` ADR (or alters what an existing `*.flow.md` does).
  2. The requested target breaks placement rules (for example, asking for an ADR when the choice fails the 3-part test and belongs in `reference/` or `rules/`).
  3. The content is flow-like (offer `flow-write`, or `reference/` if the user insists).
  4. Something important is clearly missing and must be proposed or filled in by the user.
- **When the source is the session (or uncertain** `library/` **material):** Ask for approval before writing whenever an item might have been temporary chat discussion, a one-off workaround, or an unverified observation rather than a standing generic fact — and whenever a non-prompt source would add or change a `rule` or `ADR`, or needs a proposed gap-fill.
- If an earlier assumption was disproved or corrected later in the chat, or you think it may be wrong, briefly explain the issue and ask the user for a final judgement before recording it.

**Format approvals for quick fact-review, not wording-review:**

Keep the check brief and plain so the user reviews *facts and destinations*, not prose drafts. For each item needing confirmation, show:

- **Context (1 line):** where the idea came from (session step, `library/` file, or gap spotted) and why it may or may not belong in `.agents/`.
- **Target:** `Create` or `Update` + exact `.agents/...` file path.
- **Proposed facts (short bullets):** plain summary of the exact claims, limits, or proposed gap-fills (tag any `[proposed — missing in source]` or `[from session — confirm durable]`).

Use `AskQuestion` for discrete choices (putting your recommended option first with `(Recommended)`), or a short numbered check in chat.

### 5. Write or Surgically Update Manifest Files

Write only approved (or clear prompt-requested) material, following [`manifester`](../../personas/manifester.agent.md) and each folder's guide:

- `reference/<topic>.ref.md`**:** Plain, high-signal mechanics for agents (wiring, interfaces, commands, caveats, access levels) written so future sessions can work from the reference first instead of re-reading raw code alone; env-var names only for credentials; link back to `library/<file>` whenever facts came from `library/`; label any user-insisted routine as a reference/non-automated routine. When editing an existing `*.ref.md`, also refresh any adjacent stale claims you verified against current code or evidence.
- `rules/<category>.rule.md`**:** Concise, unambiguous mandates (or 1–2 line term definitions in `terms.rule.md`), linking to any backing ADR.
- `adr/NNNN-short-title.adr.md`**:** Next sequential `NNNN` from `0001`; include `Status` (`Accepted` when confirmed as in force, `Proposed` when still open), `Context`, `Decision`, `Consequences`, and optional `References`. When superseding an `Accepted` ADR, set the old file's `Status` to `Superseded by NNNN` without rewriting its history.
- `findings/YYYY-MM-DD-<topic>.md`**:** Dated filename; record the question/discovery, sources and parameters (enough to reproduce), method, result, and caveats without copying sensitive records.
- **Updates to existing files:** Change only the affected lines or sections. Do not reflow untouched paragraphs, add changelog blocks, or duplicate facts already owned by another file (leave a short relative link instead).
- **Keep discovery in sync:** Add a row in `.agents/rules/routing.rule.md` for every newly created file, update any row whose scope changed or was superseded, and never add duplicate rows. Remove `scratch/manifest-capture-brief.md` if one was used.

### 6. Verify and Summarise

Verify before replying:

- **Fresh-session check:** Can a reader understand what was learned and when it applies from the manifest alone, without the original conversation?
- Every created or updated file is in the right `.agents/` folder with the right suffix, unwrapped Markdown prose, and resolving relative links (including `routing.rule.md` and any `library/` back-links).
- No `library/` originals, `source/` files, `inputs/`, `runs/`, or `outputs/` were modified.
- No secret values or personal/financial data were written into `.agents/`, no unapproved rules or guardrails were invented, and no `Accepted` ADR was silently altered.

Reply in [`plain-speaker`](../../personas/plain-speaker.agent.md) style:

- List each file created or updated (exact path + the key facts added or changed) and any `routing.rule.md` updates.
- Note any items skipped as temporary chat or left open.
- If the user chose `flow-capture` or `flow-write` for a routine, hand off cleanly to that skill next.

## Examples

- `library/` **source (**`library/supplier-handbook.pdf`**):** Extract portal URL, cut-off time, contact email, and `SUPPLIER_API_KEY` env-var name into `.agents/reference/supplier-portal.ref.md` linking back to `../../library/supplier-handbook.pdf`; spot a 6-step monthly claim SOP inside the PDF and use `AskQuestion` to offer [`flow-write`](../flow-write/SKILL.md) (recording it as a non-automated reference routine in `supplier-portal.ref.md` only if the user insists).
- **Prompt source (*"Update our mailbox ref: archive folder is*** `Processed`***, and add a rule that agents never delete emails"*):** Update `.agents/reference/mailbox.ref.md` and `.agents/rules/authority.rule.md` directly without re-asking what the user just stated (syncing `routing.rule.md` if `authority.rule.md` is new).
- **Session source (*"Save what came out of today's debugging"*):** Write the confirmed mismatch investigation to `.agents/findings/2026-12-02-invoice-tax-rounding.md`, and show a 3-bullet fact-review check before updating `.agents/reference/accounting-system.ref.md` or `.agents/rules/` for session observations that might have been one-off chat hypotheses.
