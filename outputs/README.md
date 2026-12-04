# Outputs

**Deliverables you take away.** 

In operation, these are the results of a task, mission, or flow run. In coding, they may be build outputs (unless the repo puts them somewhere else) or reports.

Examples: a report, a filled-in form, a reconciled spreadsheet, a summary of the week, or a letter ready to send.

## Rules

- **Store the result, or point to it.** If a file is large, binary, or sensitive, keep it where it lives (a drive, a shared folder, a system) and put a short note here with the link. Git handles large binary files poorly.
- **Name files so you can find them.** Include the date or period when it helps, for example `2026-11-invoice-summary.md`.
- **Mind sensitive data.** Follow the repo's data-handling rule, if it has one, before committing personal or financial data.

## `review/` — a file you asked to keep

`outputs/review/` is optional. Use it when you want a draft or handoff kept as a file. Flow confirmations happen in chat through `flow-run`: a quick check is a short question, and a proposal that needs time to review waits for the next prompt. Create `outputs/review/` only when the first file arrives.

## What does not belong here

- Data handed over for a task → [`inputs/`](../inputs/)
- Lasting knowledge brought in from outside → [`library/`](../library/)
- Flow run records and carry-over state → [`runs/`](../runs/)
- Temporary working files → [`scratch/`](../scratch/)
- Application or library code → [`source/`](../source/)
