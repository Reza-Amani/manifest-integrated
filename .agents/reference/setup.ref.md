# Setup

After each clone, run [`scripts/link-claude-skills.ps1`](../../scripts/link-claude-skills.ps1) on Windows or [`scripts/link-claude-skills.sh`](../../scripts/link-claude-skills.sh) on macOS/Linux once. It points `.claude/skills` at [`.agents/skills/`](../skills/), which is the real skill directory. Adding, renaming, or removing a skill does not require running it again. `.claude/` is gitignored.

```powershell
.\scripts\link-claude-skills.ps1
```

```bash
bash scripts/link-claude-skills.sh
```
