# Inputs

**Data handed over for a task** that is running now or will start soon. The agent processes it, and when the task closes it is cleared, archived, or kept as you choose.

Examples: a customer list to write to, this month's bank export to reconcile, a batch of order numbers to check, or a sample payload to debug.

## Inputs or library?

| | `inputs/` | [`library/`](../library/) |
| --- | --- | --- |
| Holds | data to process | knowledge to learn from |
| Lasts | until the task or run is done | for good |
| The agent | reads it, works on it, and sends results to `outputs/` | extracts facts into `.agents/` |

**Test:** if the file still matters after the task ends, it belongs in `library/`.

## Rules

- **Not tracked in git.** Everything here except this README is gitignored, because task data is short-lived and often personal or financial. If a repo needs to track inputs, change `.gitignore` and follow its data-handling rule.
- **Prefer the system it came from.** If the agent can read the data directly from a system, it does not need a copy here.
- **Keep the file as handed over.** Work on a copy in [`scratch/`](../scratch/); results go to [`outputs/`](../outputs/).
- **Group by task.** When a task has more than one file, put them in a subfolder named after the task or flow so it is clear what is safe to delete.
- **Clean up when done.** When a task or flow run closes, decide whether to delete, archive, or keep the task's inputs. A run record names the inputs it used or where they came from; it does not copy the data.
- **Keep records out of `.agents/`.** Never copy individual records (customers, amounts, accounts) into `.agents/`. If an input reveals something lasting, such as a new column layout in an export, record that in [`.agents/reference/`](../.agents/reference/).

## What does not belong here

- Lasting knowledge (manuals, contracts, policies, specs) → [`library/`](../library/)
- Deliverables you produce → [`outputs/`](../outputs/)
- Flow run records → [`runs/`](../runs/)
- Temporary working files → [`scratch/`](../scratch/)
- Application or library code → [`source/`](../source/)
