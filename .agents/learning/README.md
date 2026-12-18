# Learning

Workspaces of the **[`teach-me`](../skills/teach-me/SKILL.md) skill**, one folder per topic. Use this folder to preserve what was taught, what examples and exercises were used, and what follow-up practice or open questions remain. These files are managed by the `teach-me` skill rather than by general planning or reference skills.

## The `teach-me` skill

[`teach-me`](../skills/teach-me/SKILL.md) is a stateful, multi-session teaching workflow adapted from Matt Pocock's `teach` skill in [mattpocock/skills](https://github.com/mattpocock/skills) (also on [skills.sh](https://www.skills.sh/mattpocock/skills/teach)). It has two flavours: world topics, taught from trusted outside sources and the manifest, and codebase topics (how a part of this repo works or how its modules are architected), taught only from the repo's code and docs.

Start or continue a topic by invoking the skill yourself with `/teach-me <topic>`; agents do not start it on their own.

## Layout

Each topic gets one dash-case folder, `<topic>/`, holding the files the skill defines: `MISSION.md`, `RESOURCES.md`, `NOTES.md`, `learning-records/`, `lessons/`, `cheatsheets/`, and `assets/`. See the skill's [Teaching Workspace](../skills/teach-me/SKILL.md#teaching-workspace) section for what each one holds and how its files are named.

## What belongs here

- The topic and learning goal of a `teach-me` session.
- Key explanations, examples, and exercises used in the session.
- Follow-up prompts, practice tasks, or open questions to revisit.

## What does not belong here

- Project decisions → [`adr/`](../adr/)
- Current system or subsystem mechanics → [`reference/`](../reference/)
- Multi-session project work → [`plans/`](../plans/)
- Analysis or investigation results → [`findings/`](../findings/)
- Temporary working files → [`scratch/`](../../scratch/)
