# Scripts

**Executable helper scripts** for this repository, covering both project maintenance scripts and manifest plumbing. [`link-claude-skills.ps1`](link-claude-skills.ps1) / [`.sh`](link-claude-skills.sh) points `.claude/skills` at [`.agents/skills/`](../.agents/skills/). Run it once after each clone; see [`.agents/reference/setup.ref.md`](../.agents/reference/setup.ref.md).

## Conventions

- **Naming:** Use descriptive `<verb>-<noun>.<ext>` names (for example `.ps1` for Windows and `.sh` for macOS/Linux, or another language when the project calls for it).
- **Document usage:** Record common build, test, run, and maintenance commands in `.agents/reference/commands.ref.md` and one-time machine setup in `.agents/reference/setup.ref.md`.
- **Keep secrets out:** Read credentials from environment variables; never hardcode secret values in scripts.
- **Keep flow-only helpers with their flow:** If a script only exists to support one flow, put it in that flow's companion folder `.agents/flows/<flow>/` rather than here.
- **`code-auto` task folders:** In a repo without `.agents/plans/` (such as a flows-only repo), [`code-auto`](../.agents/skills/code-auto/SKILL.md) keeps each small task in its own `scripts/<task>/` folder: the scripts plus `<task>.auto.md`, which holds their spec, how to run them, and the run log. Read it before changing those scripts.

## What does not belong here

- Application or library code → [`source/`](../source/)
- Throwaway experiments → [`scratch/`](../scratch/)
- Repeatable agent workflows → [`.agents/flows/`](../.agents/flows/) or [`.agents/skills/`](../.agents/skills/)
