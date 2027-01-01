#!/usr/bin/env bash
# Checks the rules this repo promises. Renders both profiles into temp folders; never touches $HOME.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
bad() { echo "FAIL: $1"; fail=1; }

# Public-safe: no secrets in any tracked or about-to-be-added file.
if git grep --untracked -nIE \
  '(sk-[A-Za-z0-9_-]{20,}|AIza[0-9A-Za-z_-]{35}|gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,}|xai-[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|BEGIN ([A-Z]+ )?PRIVATE KEY)'; then
  bad "possible secret above. Remove it, and revoke it if it was ever pushed."
fi

# Every skill is valid and reaches Claude Code too.
for dir in home/dot_agents/skills/*/; do
  name="$(basename "$dir")"; file="${dir}SKILL.md"
  [ "$(head -n1 "$file")" = "---" ] || bad "$file must start with ---"
  awk 'NR>1 && /^---[[:space:]]*$/ {ok=1; exit} NR>1 && !/^[A-Za-z_-]+:/ && !/^[[:space:]]/ {exit} END {exit !ok}' "$file" || bad "$file: close the top section with ---, or Codex and Gemini drop the skill"
  [ "$(sed -n 's/^name: //p' "$file" | head -n1)" = "$name" ] || bad "$file: name must be $name"
  desc="$(sed -n 's/^description: //p' "$file" | head -n1)"
  [ -n "$desc" ] || bad "$file: add a description that says when to use it"
  [ "${#desc}" -le 1024 ] || bad "$file: description is over 1024 characters"
  [ -f "home/dot_claude/skills/$name/SKILL.md.tmpl" ] || bad "$name: add home/dot_claude/skills/$name/SKILL.md.tmpl so Claude Code sees it"
done

# Every skill the global rules name exists.
while read -r name; do
  [ -d "home/dot_agents/skills/$name" ] || bad "AGENTS.md.tmpl names a skill that doesn't exist: $name"
done < <(grep -oE "(the|Use) \`[a-z]+(-[a-z]+)*\`( skill| before| when| only)" home/.chezmoitemplates/AGENTS.md.tmpl | sed 's/^[^`]*`//; s/`.*//' | sort -u)

# Each profile renders, and every agent gets the same rules.
for profile in personal work; do
  out="$(mktemp -d)"
  printf '[data]\nprofile = "%s"\nauto_install = false\nenable_graphiti = false\ngraphiti_url = ""\n' "$profile" > "$out/chezmoi.toml"
  mkdir "$out/home"
  HOME="$out/home" chezmoi --source "$PWD" --destination "$out/home" --config "$out/chezmoi.toml" \
    apply --exclude=scripts 2> "$out/err" || { cat "$out/err"; bad "$profile profile does not render"; continue; }
  h="$out/home"
  diff -r home/dot_agents/skills "$h/.agents/skills" > /dev/null || bad "$profile: ~/.agents/skills differs from source"
  diff -r home/dot_agents/skills "$h/.claude/skills" > /dev/null || bad "$profile: ~/.claude/skills differs from source"
  for f in .codex/AGENTS.md .gemini/GEMINI.md .config/opencode/AGENTS.md; do
    cmp -s "$h/.claude/CLAUDE.md" "$h/$f" || bad "$profile: $f differs from CLAUDE.md"
  done
  rules="$h/.claude/CLAUDE.md"
  if [ "$profile" = work ]; then
    grep -q 'Zero Personal Egress' "$rules" || bad "work rules lost the security boundary"
    ! grep -qE 'GCP VM|Use Gemini' "$rules" || bad "work rules contain a personal-only instruction"
  else
    ! grep -q 'Zero Personal Egress' "$rules" || bad "personal rules contain the work section"
  fi
done

[ "$fail" = 0 ] && echo "All checks passed."
exit "$fail"
