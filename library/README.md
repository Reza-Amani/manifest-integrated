# Library

**Original files brought in** from outside the repo that carry **lasting knowledge**. They stay for good, and agents learn from them.

Examples: manuals, contracts, policies, price lists, API specs, diagrams, scans, and reference spreadsheets.

## Rules

- **Keep files untouched.** They are the source. Do not edit or rename them to suit the agent.
- **Extract facts, do not copy them.** When an agent needs facts from a file here, it writes them into [`.agents/reference/`](../.agents/reference/) and links back. `reference/` is the working copy; `library/` stays the original.
- **Process documents stay here too.** If a PDF or diagram describes a procedure, the file stays here. The flow an agent writes from it goes in [`.agents/flows/`](../.agents/flows/) and links back to this file.
- **Mind sensitive data.** Follow the repo's data-handling rule, if it has one, before adding personal or financial files. If a file must not be committed, add a short note here pointing to where it lives.

## What does not belong here

- Data to process for a current or upcoming task (a customer list, a bank export) → [`inputs/`](../inputs/)
- Deliverables you produce → [`outputs/`](../outputs/)
- Flow run records → [`runs/`](../runs/)
- Temporary working files → [`scratch/`](../scratch/)
- Application or library code → [`source/`](../source/)
- Secret values (passwords, keys, tokens) → nowhere in the repo
