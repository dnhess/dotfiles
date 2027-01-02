#!/usr/bin/env bash
# Copies the private files (guides, home addresses, your principles) from a private repo to ~/.config/.
# Runs on every apply, so `chezmoi update` also brings their newest version.
repo=dnhess/config
clone="$HOME/.local/share/agent-config"
export PATH="$HOME/.local/bin:$PATH:/opt/homebrew/bin:/usr/local/bin" GIT_TERMINAL_PROMPT=0

say() { echo "[setup] $*"; }
find_token() { token="${GH_TOKEN:-$(gh auth token --hostname github.com --user "${repo%%/*}" 2>/dev/null)}"; }
as_owner() { GH_TOKEN="$token" git -c credential.helper= -c 'credential.helper=!gh auth git-credential' "$@"; }

if ! command -v gh >/dev/null 2>&1 || ! command -v git >/dev/null 2>&1; then
  say "Private guides skipped: they need git and gh. Once those are installed, run: chezmoi apply"
  exit 0
fi
find_token

# Ask once per machine. Someone who said no can run sign-in later.
asked="$HOME/.local/state/dotfiles/github-offered"
if [ -z "$token" ] && [ ! -e "$asked" ] && [ -t 0 ]; then
  mkdir -p "$(dirname "$asked")"
  touch "$asked"
  read -rp "[setup] Sign in to GitHub as ${repo%%/*} to fetch your private guides? [Y/n] " answer
  case "$answer" in
    [nN]*) ;;
    *) gh auth login --hostname github.com --git-protocol https --web; find_token ;;
  esac
fi
(umask 077; mkdir -p "$HOME/.config/dotfiles-local" "$HOME/.config/agent-rules")

# Replace only files that still match the last copy fetched. Anything else was written or changed on this machine.
list() { (cd "$clone" 2>/dev/null && find dotfiles-local agent-rules -type f 2>/dev/null); }
untouched=""
while read -r file; do
  ! cmp -s "$clone/$file" "$HOME/.config/$file" || untouched="$untouched|$file|"
done < <(list)

if [ -z "$token" ]; then
  say "Private guides skipped: not signed in to GitHub as ${repo%%/*}. Run sign-in, then: chezmoi apply"
elif [ -d "$clone/.git" ]; then
  as_owner -C "$clone" pull -q --ff-only || say "Couldn't refresh the private guides, so the old ones stay."
elif (umask 077; mkdir -p "$clone") && as_owner clone -q -c core.autocrlf=false "https://github.com/$repo.git" "$clone"; then
  :
else
  say "Couldn't fetch the private guides from $repo."
fi

while read -r file; do
  mine="$HOME/.config/$file"
  cmp -s "$clone/$file" "$mine" && continue
  if [ ! -e "$mine" ] || [[ "$untouched" == *"|$file|"* ]]; then
    mkdir -p "$(dirname "$mine")"
    cp "$clone/$file" "$mine"
  else
    say "Kept your own ~/.config/$file, which differs from the one in $repo. To switch to that one, delete yours and run: chezmoi apply"
  fi
done < <(list)
exit 0
