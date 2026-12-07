---
name: sdd-wrapup
description: "Close out a completed coding task, named epic phase, or finished epic in .agents/plans/: proactively update or create .agents/reference/*.ref.md docs, fix affected .agents/flows/*.flow.md procedures, tick plan/criteria/master/backlog checkboxes truthfully, clean scratch/<stem>/, and archive finished folders to .agents/plans/archive/ without running tests or flows. Use when wrapping up finished coding work, archiving a completed task or epic, or invoking /sdd-wrapup."
---

# SDD Wrap-Up

Close out completed coding work: sync references and affected flows with shipped changes, tick checkboxes truthfully, remove disposable `scratch/<stem>/`, and archive finished folders. Invoking `sdd-wrapup` is user sign-off — **never run tests or flows, and never prompt the user to run them.**

## 1. Resolve Target Repo and Mode

- **Target repo:** Single open repo → that repo. Two open folders (`manifest-integrated` + another repo) → the other repo. Ambiguous multi-root workspace → ask before writing. Never write or archive another project's files inside `manifest-integrated` or a hub/template repo.
- **Mode (one per invocation):**
  - **Task:** One active folder `.agents/plans/<task>/` (holds any subset of `.initial.md`, `.spec.md`, `.planning.md`, `.criteria.md`, `.auto.md`).
  - **Epic phase:** One named phase `<01-phase-slug>` inside `.agents/plans/<epic>/`. Under `sdd-auto`, always use **Epic phase** for a phase run (even on the last phase), leaving `<epic>.master.md` and `<epic>.initial.md` active.
  - **Epic:** One finished folder `.agents/plans/<epic>/` once every phase in `<epic>.master.md` is complete (otherwise stop and report remaining phases).
- Reject `backlog.plan.md` or paths outside `.agents/plans/`. If the target task or phase is ambiguous, list plausible active candidates and ask.

## 2. Update References and Manifest

1. Read target `AGENTS.md`, `.agents/rules/routing.rule.md`, the task's planning files, and the actual shipped changes (git diff, changed files, or `sdd-auto`'s design summary of changed interfaces, commands, and behavior).
2. Compare shipped changes against existing `.agents/reference/*.ref.md` docs — even if the spec or plan did not flag them — and choose one action per affected topic:
   - **Update** an existing `*.ref.md` (preferred over splitting a topic) whenever subsystem mechanics, interfaces, wiring, caveats, `commands.ref.md`, or `setup.ref.md` changed.
   - **Create** `.agents/reference/<topic>.ref.md` and add a `Task → Reference` row in `.agents/rules/routing.rule.md` whenever the task introduced a lasting new subsystem, integration, or command surface with no existing owner.
   - **Skip** only when changes are trivial internal edits that leave documented mechanics unchanged and add no lasting value for future sessions.
3. Write references so a future agent or developer grasps the mechanics without reading the codebase or archived plan (purpose, components, flow, invariants, config/commands, caveats). Never dump a plan into a reference, never depend on active `.agents/plans/` paths, never store secrets or sensitive data, and spot-check edits against shipped code for drift.
4. Apply remaining in-scope manifest updates (`terms.rule.md`, `routing.rule.md`) noted in spec, plan, or criteria. Never create or edit ADRs in `.agents/adr/` on your own — report ADR candidates and ask the user first.

## 3. Fix Affected Flows

If `.agents/flows/` contains flows, search `*.flow.md` (and any companion folders) against the actual code, CLI, interface, or behavior changes made in the task — even if the spec or plan did not flag them. Update affected flow steps, preconditions, inputs/outputs, or checks to match shipped behavior. **Never run or test any flow.**

## 4. Tick Checkboxes and Clean Scratch

1. Mark completed YAML `todos` (`status: completed`) and Markdown checkboxes in `<stem>.planning.md`, satisfied items in `<stem>.criteria.md`, the matching phase (YAML todo and body checkbox) in `<epic>.master.md`, and any matching entry in `.agents/plans/backlog.plan.md`.
2. **Stay truthful:** Never rewrite, weaken, or delete a criterion to make it pass. Leave intentionally skipped, unmet, pending-human, or recorded-exception items unchecked and concisely annotated (linking `<stem>.auto.md` when present). Do not fix minor review findings during wrap-up; preserve recorded notes as-is.
3. Remove disposable `scratch/<stem>/` (unless retention was requested). Never remove `scratch/README.md` or other tasks' scratch folders.

## 5. Archive, Repair Links, and Report

- **Task:** Move `.agents/plans/<task>/` as a whole into `.agents/plans/archive/<task>/` (create `archive/` on demand).
- **Epic phase:** Keep phase files in `.agents/plans/<epic>/` while other phases remain. Move a single phase's files (`<01-phase-slug>.*`) into `.agents/plans/archive/<epic>/` only if the user explicitly asks to archive that phase early; never move `<epic>.master.md`, `<epic>.initial.md`, or other phases.
- **Epic:** Move `.agents/plans/<epic>/` as a whole into `.agents/plans/archive/<epic>/` (honoring any previously archived phases and recorded exceptions without converting them to passing evidence).
- Never overwrite existing archive destinations, and never move `backlog.plan.md`, unrelated plans, code, tests, or other manifest docs.
- Repair any broken relative links caused by the move (in moved files, `<epic>.master.md`, or active docs) and verify no active plan still points to archived source paths.

Report concisely:
- Reference docs updated/created (or why skipped) plus any `routing.rule.md`, `terms.rule.md`, or ADR candidate notes;
- Updated `.agents/flows/` files and what changed (or `None`);
- Checkboxes updated plus any retained pending-human checks, exceptions, or minor review notes (never report them as passed or fixed);
- Scratch cleanup, moved/retained paths, and link repairs.

Under `sdd-auto`, return this compact report so the main agent includes all reference and flow updates in its final message.

## Guardrails

- **Strict boundary:** Owns `.agents/reference/*.ref.md`, in-scope manifest updates (`routing.rule.md`, `terms.rule.md`), affected `.agents/flows/`, checkbox closeout, `scratch/<stem>/` cleanup, and archive moves under `.agents/plans/archive/`. Never edit production code, tests, or ADRs (without user approval).
- **No execution:** Never run test suites, build/lint commands, or flows, and never ask the user to run them.
- **Formatting:** Keep Markdown prose unwrapped (one line per paragraph) and never write secrets or sensitive data into `.agents/`.
