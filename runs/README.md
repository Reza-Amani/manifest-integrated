# Runs

**Records of flow runs**, and the **state each flow carries** from one run to the next. A run is one execution of a flow.

You read this folder to see what happened. Agents read it to pick up where the last run stopped.

## Layout

One folder per flow, named after the flow file in [`.agents/flows/`](../.agents/flows/):

```text
runs/
└── <flow>/
    ├── YYYY-MM-DD-HHmm.run.md   # one per run (created at start; doubles as live checkpoint)
    └── <state>                  # carry-over state, or a pointer to it
```

## What a run record holds

`flow-run` creates `YYYY-MM-DD-HHmm.run.md` when a run starts (`status: in-progress`) and updates it as the run progresses. It records:

- the inputs used, by name or source (not copied, since [`inputs/`](../inputs/) is short-lived task data),
- the steps ticked off,
- intents and outcomes for actions that must not happen twice,
- the check results,
- any deviations from the flow,
- a short retro: what went well and what should change.

During a run, the agent does not change the flow. It logs deviations here and proposes changes afterwards.

For an action that must not happen twice, save its intent under the step before acting. Add the receipt, external ID, or verified result to that entry when known. Record each action separately if a step handles a batch.

```markdown
- [ ] 2. Send weekly status report
  - Intent: Send once via the configured mail account; reference: weekly-report-2026-W49.
  - Result: pending
```

An unchecked step can already have changed the destination. Follow the [`flow-run` recovery procedure](../.agents/skills/flow-run/SKILL.md#actions-that-must-not-happen-twice) before repeating an uncertain action.

## Carry-over state

State is what the next run needs to know, such as the last item processed or items carried over from yesterday. It does not replace the per-action record used to resume the same run.

If the real state lives outside the repo (in a system or a spreadsheet), keep only a short pointer to it here.

## Sensitive data

Run records often touch personal or financial data. Follow the repo's data-handling rule, if it has one: summarise or point to data instead of copying it. Each repo decides whether `runs/` is tracked in git or gitignored.

## What does not belong here

- Data handed over for a task → [`inputs/`](../inputs/)
- The flow itself → [`.agents/flows/`](../.agents/flows/)
- Deliverables, and drafts kept for review → [`outputs/`](../outputs/)
- An investigation into a failed run → [`.agents/findings/`](../.agents/findings/)
