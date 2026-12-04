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

`flow-run` creates `YYYY-MM-DD-HHmm.run.md` when a run starts (`status: in-progress`) and ticks steps off live so a paused or interrupted run can resume without repeating outside actions. It records:

- the inputs used, by name or source (not copied, since [`inputs/`](../inputs/) is short-lived task data),
- the steps ticked off,
- the check results,
- any deviations from the flow,
- a short retro: what went well and what should change.

During a run, the agent does not change the flow. It logs deviations here and proposes changes afterwards.

## Carry-over state

State is what the next run needs to know, such as the last item processed or items carried over from yesterday. A run that fails halfway uses it to restart without doing anything twice.

If the real state lives outside the repo (in a system or a spreadsheet), keep only a short pointer to it here.

## Sensitive data

Run records often touch personal or financial data. Follow the repo's data-handling rule, if it has one: summarise or point to data instead of copying it. Each repo decides whether `runs/` is tracked in git or gitignored.

## What does not belong here

- Data handed over for a task → [`inputs/`](../inputs/)
- The flow itself → [`.agents/flows/`](../.agents/flows/)
- Deliverables, and drafts kept for review → [`outputs/`](../outputs/)
- An investigation into a failed run → [`.agents/findings/`](../.agents/findings/)
