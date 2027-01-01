# dotfiles

Cross-platform (`macOS`, `Linux`, `Windows`) dotfiles managed with [`chezmoi`](https://www.chezmoi.io/) for a unified multi-agent AI workflow across **OpenCode 2**, **Herdr**, **Claude Code**, **Codex CLI**, and **Gemini CLI**.

Designed to stay **100% public-safe**: zero secrets, API keys, hostnames, or company-specific details are committed to this repository. Machine-specific differences are handled via interactive `chezmoi` prompts (`personal` vs. `work` profile) and an untracked `~/.config/dotfiles-local/` folder.

## Quick Bootstrap (Any New Machine)

### macOS / Linux (including GCP VM)
```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply dnhess/dotfiles
```

### Windows (PowerShell)
```powershell
winget install twpayne.chezmoi
chezmoi init --apply dnhess/dotfiles
```

> **Tip for Work Machines:** Because this repo is public and contains no secrets, you can run `chezmoi init --apply` on a work machine without authenticating your personal GitHub account. Select `work` when prompted—`auto_install` defaults to `false` on work profiles, and **Tailscale** is strictly skipped on `work` profiles even if you opt in to auto-installing CLIs.

> **Personal machines:** Claude Code gets the skills from the `dnhess` plugin, not from `chezmoi`. Sign in to a Claude account that has the plugin, or [install it](#install-the-plugin) on that machine. If an earlier version copied the skills to `~/.claude/skills/`, delete those copies, or Claude lists each skill twice.

## What Gets Automated

### 1. Automatic Tool Installation (`run_once_before_` scripts)
When you opt in to `auto_install` during `chezmoi init`, `chezmoi` checks for missing binaries and installs them before applying configs:
* **OpenCode 2:** `curl -fsSL https://opencode.ai/v2/install | bash` (macOS/Linux) or `npm install -g @opencode/cli` (Windows).
* **Herdr:** `curl -fsSL https://herdr.dev/install.sh | sh` (macOS/Linux) or `irm https://herdr.dev/install.ps1 | iex` (Windows).
* **Claude Code:** `curl -fsSL https://claude.ai/install.sh | bash` (macOS/Linux) or `irm https://claude.ai/install.ps1 | iex` (Windows).
* **OpenAI Codex CLI:** `curl -fsSL https://chatgpt.com/codex/install.sh | sh` (macOS/Linux) or `irm https://chatgpt.com/codex/install.ps1 | iex` (Windows).
* **Gemini CLI:** `brew install gemini-cli` (macOS/Linux if Homebrew is present) or `npm install -g @google/gemini-cli` (Linux/Windows).
* **Tailscale (`personal` profile only):** `curl -fsSL https://tailscale.com/install.sh | sh` (Linux), `brew install --cask tailscale` (macOS), or `winget install --id Tailscale.Tailscale` (Windows).
* **Herdr Native Integrations:** Automatically runs `herdr integration install` for detected agents (`opencode`, `claude`, `codex`) so sidebar status reporting works natively.

### 2. Managed Configurations

| Tool | Target Path | Behavior |
| :--- | :--- | :--- |
| **OpenCode (Core)** | `~/.config/opencode/opencode.jsonc` | Opt-in worktrees (`.worktrees/`). Enables Graphiti MCP only when selected during init. |
| **OpenCode (CLI)** | `~/.config/opencode/cli.json` | Clean v2 CLI schema baseline. |
| **Herdr** | `~/.config/herdr/config.toml` | Starter config (`auto_create = false` for opt-in worktrees). |
| **Global Instructions** | `~/.config/opencode/AGENTS.md`, `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.gemini/GEMINI.md` | All rendered from one master template (`home/.chezmoitemplates/AGENTS.md.tmpl`). |
| **Shared Skills** | `~/.agents/skills/`, `~/.claude/skills/` | One source in `home/dot_agents/skills/`. OpenCode 2, Codex, Gemini CLI, and Grok read `~/.agents/skills/`; Claude gets them from [the plugin](#install-the-plugin). On `work` profiles, where your Claude account may differ, they're also copied to `~/.claude/skills/`. |
| **Your Principles** | `~/.config/agent-rules/` | Untracked. `design-principles.md` and `empirical-research.md` live here (with optional repo-specific technical additions in `docs/agents/`), read by `decide` and `empirical-research`. Run `interview-me` on each machine to write them. `project-goals.md` lives only in `<repo>/docs/agents/`. |
| **Local Overrides** | `~/.config/dotfiles-local/` | Untracked folder for machine-local env vars, API keys, or corporate gateway URLs. |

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
