#!/usr/bin/env bash
# Walks through the sign-ins once per machine, the first time there is a terminal. After that, run sign-in yourself.
offered="$HOME/.local/state/dotfiles/sign-in-offered"
[ ! -e "$offered" ] || exit 0
"$HOME/.local/bin/sign-in"
if [ -t 0 ]; then
  mkdir -p "$(dirname "$offered")"
  touch "$offered"
fi
exit 0
