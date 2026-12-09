# Project Terms

Canonical vocabulary for this template and for target repos built from it. Use one name for one concept across code, rules, ADRs, references, flows, skills, and agent output.

> **How to use this file:** Keep each definition to a line or two. Target repos keep the template terms that apply and add their own domain terms below. Prefer fewer, high-value entries over an exhaustive glossary.

## Template and repository roles

- **integrated template** (or **integrated**) — this template repository (`manifest-integrated`), providing the scaffolding and common manifest files for solo repos that do both coding and flows.
- **coding template** (or **coding**) — the sibling template (`manifest-template`) for software repositories.
- **workbench template** (or **workbench**) — the sibling template (`manifest-template-workbench`) for operational, non-coding repositories.
- **target repo** — any repository that applies the integrated template for its own real work and domain rules.
- **legacy repo** — an older codebase opened read-only in the same workspace as a target repo so agents can learn its behaviour. Findings about it go in `.agents/reference/legacy-docs/<legacy-repo>/` through `study-legacy`.

## Manifest layout

- **manifest** — the tracked files under `.agents/`. They give agents a common understanding of the project and the context they work in.
- **Claude skills link** — the gitignored `.claude/skills` link to `.agents/skills/`, created once per clone by `scripts/link-claude-skills.ps1` / `.sh`. It is one link, not one per skill.
- **ADR** — an architecture or policy decision record in `.agents/adr/`. Use "ADR" for these files; "decision" alone means the choice itself.
- **library** — the top-level `library/` folder: original files people bring in that carry lasting knowledge, not yet absorbed into the manifest. Use the word only for this folder.
- **raw inputs** or **inputs folder** — the top-level `inputs/` folder: short-lived data to process for a current or upcoming task. Its contents are gitignored, and when the task is done they are cleared, archived, or kept as the user chooses.

## Work concepts

- **task** — a one-time piece of coding work, small or midsize. A quick task with no spec, plan, or criteria file creates nothing under `.agents/plans/`. A planned task keeps those files in its own folder there. Only the user asks an agent to create that folder.
- **epic** — a large, multi-day coding task broken into independently plannable phases, with an initial idea and a master plan in its own folder under `.agents/plans/`. The user asks for it. An agent does not open the folder on its own.
- **flow** — a repeatable step-by-step domain procedure stored at `.agents/flows/<flow>.flow.md` that an agent runs through `flow-run`.
- **run** — one execution of a flow, recorded under `runs/<flow>/` along with any carry-over state for that flow.
- **gate** — a named confirmation stop before an outside or irreversible action, answered in chat.
- **trigger** — what starts a flow: a schedule, an event, or on demand.
- **status** — a flow's lifecycle stage (`draft`, `trial`, `production`, or `retired`), which sets how `flow-run` confirms actions and whether autonomous execution is allowed. See [`flows/README.md`](../flows/README.md#lifecycle).

---

_Target repos: add domain-specific terms below._
