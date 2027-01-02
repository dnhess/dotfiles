# dotfiles

Cross-platform (`macOS`, `Linux`, `Windows`) dotfiles managed with [`chezmoi`](https://www.chezmoi.io/) for a unified multi-agent AI workflow across **OpenCode 2**, **Herdr**, **Claude Code**, **Codex CLI**, and **Gemini CLI**.

Designed to stay **100% public-safe**: zero secrets, API keys, hostnames, or company-specific details are committed to this repository. Machine-specific differences are handled via interactive `chezmoi` prompts (`personal` vs. `work` profile) and an untracked `~/.config/dotfiles-local/` folder.

## Set up a new machine

One command, once per machine. It installs the tools, copies the config and your private guides, then walks you through signing in.

### macOS / Linux
```sh
sh -c "$(curl -fsLS get.chezmoi.io/lb)" -- init --apply --promptDefaults dnhess/dotfiles
```

### Windows (PowerShell)
```powershell
winget install twpayne.chezmoi
# In a new window:
chezmoi init --apply --promptDefaults dnhess/dotfiles
```

Run `chezmoi update` any time to get the newest tools list, config and guides. Run `sign-in` (in Git Bash on Windows) to finish any sign-ins you skipped.

> **Work machines:** Leave out `--promptDefaults` and choose `work` when asked. Nothing personal is installed or fetched there: no Tailscale, no personal accounts, no private files. `auto_install` is off by default.

> **Personal machines:** Claude Code gets the skills from the `dnhess` plugin, not from `chezmoi`. Sign in to a Claude account that has the plugin, or [install it](#install-the-plugin) on that machine. If an earlier version copied the skills to `~/.claude/skills/`, delete those copies, or Claude lists each skill twice.

## What Gets Automated

### 1. Tools
[`home/.chezmoidata/tools.yaml`](home/.chezmoidata/tools.yaml) lists every tool and how each system installs it. Add or remove tools there and nowhere else. With `auto_install` on, each `chezmoi apply` installs what's missing and names anything that failed. New tools are also connected to Herdr and RTK.

### 2. Private files (`personal` profile only)
Guides, home addresses and your principles live in the private repo `dnhess/config`. Each `chezmoi apply` copies its `dotfiles-local` and `agent-rules` folders to `~/.config/`. A file you changed on the machine is kept, and you're told about it.

### 3. Keys (`personal` profile only)
Keys stay in 1Password and are fetched when needed: `agent-op read op://agents/ITEM/FIELD`, or `agent-op run --env-file=FILE -- COMMAND`. Each machine stores only the token of a read-only service account, which `agent-op login` asks for.

### 4. Managed Configurations

| Tool | Target Path | Behavior |
| :--- | :--- | :--- |
| **OpenCode (Core)** | `~/.config/opencode/opencode.jsonc` | Opt-in worktrees (`.worktrees/`). Enables Graphiti MCP only when selected during init. |
| **OpenCode (CLI)** | `~/.config/opencode/cli.json` | Clean v2 CLI schema baseline. |
| **Herdr** | `~/.config/herdr/config.toml` | Starter config (`auto_create = false` for opt-in worktrees). |
| **Global Instructions** | `~/.config/opencode/AGENTS.md`, `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.gemini/GEMINI.md` | All rendered from one master template (`home/.chezmoitemplates/AGENTS.md.tmpl`). |
| **Shared Skills** | `~/.agents/skills/`, `~/.claude/skills/` | One source in `home/dot_agents/skills/`. OpenCode 2, Codex, Gemini CLI, and Grok read `~/.agents/skills/`; Claude gets them from [the plugin](#install-the-plugin). On `work` profiles, where your Claude account may differ, they're also copied to `~/.claude/skills/`. |
| **Your Principles** | `~/.config/agent-rules/` | Untracked. `design-principles.md` and `empirical-research.md` live here (with optional repo-specific technical additions in `docs/agents/`), read by `decide` and `empirical-research`. On `personal` machines they come from the [private files](#2-private-files-personal-profile-only); run `interview-me` to write or refresh them, then save the change there. `project-goals.md` lives only in `<repo>/docs/agents/`. |
| **Graphiti** | Claude Code, Codex, Gemini CLI, Grok and Antigravity settings | Adds the shared memory server when it is turned on. Its address comes from the private files unless you typed one during setup. |
| **Local Overrides** | `~/.config/dotfiles-local/` | Untracked folder for the private guides, machine-local env vars, or corporate gateway URLs. |

## Skills

| Skill | What it does |
| :--- | :--- |
| `decide` | Settles a choice from your written principles and goals before asking you. |
| `empirical-research` | Tests a new idea, dependency, or architectural bet with a small falsifiable spike before building it. |
| `interview-me` | Asks you questions and writes those files. Runs only when you ask. |
| `prove-it` | Runs the change for real before calling it done. |
| `independent-review` | Gets a review from an agent that didn't write the change. |
| `land-prs` | Merges finished pull requests one at a time, each with a verdict from an agent that didn't write it. |
| `rules-to-checks` | Turns written rules into tests, lint rules or hooks. |
| `try-skill-edit` | Compares an old and new skill blind, and keeps the edit only if it wins. |
| `smart-worktree` | Works in place unless there's a conflict. |

### Install the plugin

The repo is also a plugin. Claude Code on `personal` machines gets the skills from it, and so do cloud agents and web chats, where these dotfiles aren't installed:

* **Your Claude account (web chat, Claude Code, cloud sessions):** in [Customize → Plugins](https://claude.ai/customize/plugins), choose **Add marketplace**, enter `dnhess/dotfiles`, install `dnhess`, and turn on **Sync automatically**.
* **Claude Code on one machine:** `/plugin install dnhess --marketplace dnhess/dotfiles`
* **Grok Build or Cursor app, and its cloud agents:** in **Customize**, add a plugin **From GitHub Repository** and enter this repo's URL.
* **Grok command line on one machine:** `grok plugin install dnhess/dotfiles#home/dot_agents --trust`

A plugin carries only the skills. The global instructions and `~/.config/agent-rules/` stay on machines set up with chezmoi.

To add a skill, create `home/dot_agents/skills/<name>/SKILL.md` and a matching one-line include in `home/dot_claude/skills/<name>/SKILL.md.tmpl`, then run `./scripts/check.sh`.

## First-Time Publishing (From This Zip)

Run the included publish script to initialize Git, run a quick secret check, and push to a new **public** GitHub repo via `gh`:

* **macOS / Linux:** `./scripts/publish.sh` (or `./scripts/publish.sh my-dotfiles`)
* **Windows (PowerShell):** `./scripts/publish.ps1` (or `./scripts/publish.ps1 -RepoName my-dotfiles`)

## Day-to-Day Commands

```sh
chezmoi diff        # Preview changes before applying
chezmoi apply       # Apply templates to $HOME
chezmoi update      # Pull latest from GitHub and apply
chezmoi edit FILE   # Edit a managed template directly
chezmoi init        # Re-run profile/install prompts on this machine
```
