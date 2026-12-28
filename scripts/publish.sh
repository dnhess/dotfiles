#!/usr/bin/env bash
set -euo pipefail

REPO_NAME="${1:-dotfiles}"

echo "==> Checking prerequisites (git, gh)..."
command -v git >/dev/null 2>&1 || { echo "Error: git is not installed."; exit 1; }
command -v gh  >/dev/null 2>&1 || { echo "Error: GitHub CLI (gh) is not installed. See https://cli.github.com/"; exit 1; }

if ! gh auth status >/dev/null 2>&1; then
  echo "Error: You are not logged into gh. Run 'gh auth login' first."
  exit 1
fi

echo "==> Running quick public-repo secret sanity check..."
if grep -rnE '(sk-[a-zA-Z0-9]{20,}|AIza[0-9A-Za-z_-]{35}|ghp_[a-zA-Z0-9]{36}|BEGIN (RSA|OPENSSH|EC) PRIVATE KEY)' . --exclude-dir=.git --exclude="publish.sh" --exclude="publish.ps1"; then
  echo "ABORTING: Potential secret detected above! Remove it before publishing."
  exit 1
fi

if [ ! -d ".git" ]; then
  echo "==> Initializing git repository..."
  git init -b main
fi

echo "==> Staging and committing files..."
git add -A
if ! git diff --cached --quiet; then
  git commit -m "chore: initial public chezmoi dotfiles scaffold with full tool bootstrap"
else
  echo "Nothing new to commit."
fi

GH_USER="$(gh api user -q .login)"
echo "==> Creating PUBLIC GitHub repo: ${GH_USER}/${REPO_NAME}..."
gh repo create "${REPO_NAME}" --public --source=. --remote=origin --push

echo ""
echo "Done! Your public dotfiles repo is live at: https://github.com/${GH_USER}/${REPO_NAME}"
echo ""
echo "Bootstrap any new machine (macOS / Linux / GCP VM):"
echo "  sh -c "\$(curl -fsLS get.chezmoi.io)" -- init --apply ${GH_USER}/${REPO_NAME}"
echo ""
echo "Bootstrap on Windows (PowerShell):"
echo "  winget install twpayne.chezmoi"
echo "  chezmoi init --apply ${GH_USER}/${REPO_NAME}"
