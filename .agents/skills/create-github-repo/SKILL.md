---
name: create-github-repo
description: "Creates a new private GitHub repository under the user's account with gh CLI: checks installation and auth, gathers repo details, writes README and .gitignore, commits, and pushes. Optionally applies the integrated template to the new repo. Use when the user asks to create a GitHub repo, bootstrap a new repository, or set up a remote repo with initial docs."
---

# Create GitHub Repo

End-to-end workflow to create a new **private** GitHub repository, scaffold initial files, push the first commit, and optionally install an integrated manifest from this template.

An integrated repo often holds operational detail alongside code: flows, systems, accounts, people, and sometimes run records. Create it private by default. Do not offer a public option proactively; if the user asks for a public repo, confirm first, point out what it would expose, and ask whether they also want a `LICENSE` file (such as MIT).

**Persona:** Run as the [`manifester`](../../personas/manifester.agent.md): plain English, smallest useful change, correct placement.

## Prerequisites

- The user must be able to authenticate with GitHub in a browser.
- To apply the integrated template afterwards, this template repo and the new repo must both be open in the same workspace.

## Procedure

Copy this checklist and track progress:

```text
Task progress:
- [ ] 1. Check gh CLI is installed
- [ ] 2. Check gh is authenticated
- [ ] 3. Gather repo details from the user
- [ ] 4. Validate paths and repo name
- [ ] 5. Create the private GitHub repo and local clone
- [ ] 6. Write README and .gitignore
- [ ] 7. Initial commit and push
- [ ] 8. Offer to apply the integrated template
```

### 1. Check gh CLI is installed

Run:

```bash
gh --version
```

If the command is not found, **stop** and tell the user to install it and reopen their terminal. Do not continue until `gh` works.

**Install (pick one for the user's OS):**

| OS | Command |
| --- | --- |
| Windows | `winget install --id GitHub.cli -e --accept-source-agreements --accept-package-agreements` |
| macOS | `brew install gh` |
| Linux (Debian/Ubuntu) | `sudo apt install gh` |

**Windows note:** after install, existing terminals may not see `gh` until the user opens a new terminal or refreshes PATH:

```powershell
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
```

Wait for the user to confirm `gh --version` works before continuing.

### 2. Check gh is authenticated

Run:

```bash
gh auth status
```

If not logged in, **stop** and tell the user to authenticate manually:

```bash
gh auth login
```

Suggested choices: **GitHub.com** → **HTTPS** → **Login with a web browser**.

Wait for the user to confirm `gh auth status` shows a logged-in account before continuing.

### 3. Gather repo details from the user

Ask for these items. Use a structured question tool when available; otherwise ask in chat.

| Input | Notes |
| --- | --- |
| **Repo name** | Lowercase with hyphens is fine. Becomes the GitHub repo name and local folder name. |
| **Destination directory** | Parent folder where the repo will live. Final path: `<destination>/<repo-name>/`. |
| **Purpose** | One or two sentences on what the repo is for. Used to write the README. |
| **Primary language** | Optional; ask only if the purpose mentions coding and the language is unclear. Used to append language ignores to `.gitignore`. |

Do not guess the purpose. Do not create the repo until name, destination, and purpose are confirmed.

### 4. Validate paths and repo name

Resolve the local path: `<destination>/<repo-name>/`.

Before creating anything, check:

- **GitHub:** `gh repo view <owner>/<repo-name>`. If it exists, stop and ask for a different name.
- **Local path:** if the folder exists and is non-empty, or is already a git repo with a different remote, stop and ask how to proceed.

Prefer a clean empty folder or a path that does not exist yet.

### 5. Create the private GitHub repo and local clone

From the **destination directory** (parent folder), run:

```bash
cd <destination>
gh repo create <repo-name> --private --clone --description "<short purpose>"
```

This creates the repo on GitHub and clones it to `<destination>/<repo-name>/`.

If `--clone` is not suitable (the folder already exists and is empty), create from source instead:

```bash
cd <destination>/<repo-name>
gh repo create <repo-name> --private --source=. --remote=origin --description "<short purpose>"
```

Use `--push` with `--source=.` only after the step 6 files exist.

After creation (unless the user explicitly confirmed a public repo), confirm with `gh repo view <owner>/<repo-name> --json visibility` that the visibility is `PRIVATE`. If it is not, stop and tell the user.

### 6. Write README and .gitignore

In the new repo root, create:

**`README.md`**: short and clear. Include:

- Title (repo name)
- Purpose (from step 3, in the user's words where possible)
- A **Status** line (for example, "New repo; no flows or code yet.")

Keep it under ~40 lines unless the user asked for more.

**No `LICENSE` file by default.** A private repo keeps all rights with the owner. Add a `LICENSE` file only if the user asks for one (or confirmed a public repo).

**`.gitignore`**: use this base block (never ignore `.agents/`):

```gitignore
# OS
.DS_Store
Thumbs.db

# Editors / IDEs (keep shared extension recommendations)
.vscode/*
!.vscode/extensions.json
.idea/
*.swp
*~
.cursor/

# Office lock files
~$*
.~lock.*#

# Local secrets (credentials are recorded by env-var name only)
.env
.env.*

# Discovery shim, temporary working files, short-lived task inputs, and the local morning note
.claude/
/tomorrow.txt
scratch/*
!scratch/README.md
inputs/*
!inputs/README.md
```

If the repo includes code in a known language, append standard ignore patterns for that language (for example `node_modules/`, `.venv/`, `target/`, or `build/`).

Do not add flows, references, or other manifest files here; step 8 does that.

### 7. Initial commit and push

From the repo root:

```bash
git add README.md .gitignore
git commit -m "Add README and gitignore."
git branch -M main
git push -u origin main
```

If a `LICENSE` file was added by user request, include it in the commit. If the branch is already `main` and tracking, skip the rename. Report the repo URL from the `gh repo create` output.

### 8. Offer to apply the integrated template

Ask the user:

> Do you want to apply the integrated template to this new repo?

**If no:** stop with a short summary (repo URL, local path, files created).

**If yes:** both repos must be roots in the **same VS Code (or Cursor) workspace** before the template can be applied. Prepare the workspace first (below), then apply it.

#### Prepare workspace (required before applying the template)

Check whether `<destination>/<repo-name>/` is already a workspace root (the agent can read and write files there alongside the template folder).

**Already in workspace** → continue to step 8b.

**Not in workspace** — try in this order:

1. **Multi-root `.code-workspace` file open:** add the new repo path to the `folders` array in that file, save it, and tell the user to reload the workspace if the editor does not pick it up automatically.

   ```json
   { "path": "<absolute-path-to>/<repo-name>" }
   ```

2. **Single-folder workspace (most common):** the agent **cannot** add a folder from here. **Stop** and ask the user to do this manually:

   > Add the new repo to this workspace:
   > 1. **File → Add Folder to Workspace…**
   > 2. Select `<destination>/<repo-name>`
   > 3. Confirm when both folders appear in the sidebar

   Wait for the user to confirm before continuing.

#### 8b. Apply the integrated template

1. Confirm the workspace has **both** this template repo and the new repo as roots. If still ambiguous, ask which folder is the target.
2. Apply this integrated template to the new repo as the **target repo** by running [`template-bootstrap`](../template-bootstrap/SKILL.md).
3. Run the apply work as the [`manifester`](../../personas/manifester.agent.md) persona, and remind the user to run `scripts/link-claude-skills.ps1` (or `.sh`) once if they use Claude Code (see [`setup.ref.md`](../../reference/setup.ref.md)).

## Completion checks

- `gh auth status` was valid before repo creation.
- Repo exists on GitHub at `https://github.com/<owner>/<repo-name>` and its visibility is `PRIVATE` (unless the user explicitly confirmed public).
- Local clone at `<destination>/<repo-name>/` has `README.md` and `.gitignore` (never ignoring `.agents/`).
- Initial commit is on `main` and pushed to `origin`.
- The user was offered the integrated template; if yes, the workspace was prepared (both repos as roots) and the template was applied or the user was told it could not be.

## Decision tree

```text
gh installed?
├─ No .............. STOP: give install steps; wait for user
└─ Yes
    gh authenticated?
    ├─ No .......... STOP: gh auth login; wait for user
    └─ Yes
        Have name, destination, purpose?
        ├─ No ...... ASK user
        └─ Yes
            Create private repo → verify PRIVATE → write files → commit → push
            Offer integrated template?
            ├─ No ...... DONE
            └─ Yes
                New repo in workspace?
                ├─ No .. user adds folder (or agent edits .code-workspace)
                └─ Yes .. apply integrated template
```
