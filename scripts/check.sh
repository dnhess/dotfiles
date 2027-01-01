#!/usr/bin/env bash
# Checks the rules this repo promises. Renders both profiles into temp folders; never touches $HOME.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
bad() { echo "FAIL: $1"; fail=1; }

WORK_TMP="$(mktemp -d)"
trap 'rm -rf "$WORK_TMP"' EXIT

frontmatter_field() {
  awk -v key="$1" '
    NR == 1 { if ($0 !~ /^---[[:space:]]*$/) exit; in_fm = 1; next }
    in_fm && /^---[[:space:]]*$/ { closed = 1; exit }
    in_fm && !found {
      prefix = key ":"
      if (index($0, prefix) == 1) {
        val = substr($0, length(prefix) + 1)
        sub(/^[[:space:]]+/, "", val)
        sub(/[[:space:]]+$/, "", val)
        q = substr(val, 1, 1)
        if (length(val) >= 2 && (q == "\"" || q == sprintf("%c", 39)) && substr(val, length(val), 1) == q) {
          val = substr(val, 2, length(val) - 2)
        }
        found = 1
      }
    }
    END { if (closed && found) print val }
  ' "$2"
}

# Public-safe: no secrets in any tracked or about-to-be-added file.
if git grep --untracked -nIE \
  '(sk-[A-Za-z0-9_-]{20,}|AIza[0-9A-Za-z_-]{35}|gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,}|xai-[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|BEGIN ([A-Z]+ )?PRIVATE KEY)'; then
  bad "possible secret above. Remove it, and revoke it if it was ever pushed."
fi

# Every skill is valid, documented, referenced, and reaches Claude Code too.
for dir in home/dot_agents/skills/*/; do
  [ -d "$dir" ] || continue
  name="$(basename "$dir")"; file="${dir}SKILL.md"
  if [ ! -f "$file" ]; then
    bad "$dir is missing SKILL.md"
    continue
  fi
  [ "$(head -n1 "$file")" = "---" ] || bad "$file must start with ---"
  awk 'NR>1 && /^---[[:space:]]*$/ {ok=1; exit} NR>1 && !/^[A-Za-z_-]+:/ && !/^[[:space:]]/ {exit} END {exit !ok}' "$file" \
    || bad "$file: close the top section with ---, or Codex and Gemini drop the skill"
  [ "$(frontmatter_field name "$file")" = "$name" ] || bad "$file: name must be $name"
  desc="$(frontmatter_field description "$file")"
  [ -n "$desc" ] || bad "$file: add a description that says when to use it"
  [ "${#desc}" -le 1024 ] || bad "$file: description is over 1024 characters"
  [ -f "home/dot_claude/skills/$name/SKILL.md.tmpl" ] || bad "$name: add home/dot_claude/skills/$name/SKILL.md.tmpl so Claude Code sees it"
  grep -Fq "\`$name\`" home/.chezmoitemplates/AGENTS.md.tmpl || bad "$name: reference \`$name\` in home/.chezmoitemplates/AGENTS.md.tmpl"
  grep -Fq "\`$name\`" README.md || bad "$name: document \`$name\` in README.md"
done

# Every Claude Code skill directory has a matching source in home/dot_agents/skills/.
for dir in home/dot_claude/skills/*/; do
  [ -d "$dir" ] || continue
  name="$(basename "$dir")"
  [ -d "home/dot_agents/skills/$name" ] || bad "home/dot_claude/skills/$name has no matching source in home/dot_agents/skills/"
done

# The plugin files parse, agree, and point at the folder that holds the skills.
python3 - <<'PY' || bad "fix the plugin files above, or cloud agents and web chats lose the skills"
import json, os, sys
ok = True
names = set()
for kind in (".claude-plugin", ".cursor-plugin"):
    try:
        with open(f"{kind}/marketplace.json", encoding="utf-8") as fh:
            market = json.load(fh)
        entry, = market["plugins"]
        root = entry["source"]
        with open(f"{root}/{kind}/plugin.json", encoding="utf-8") as fh:
            plugin = json.load(fh)
        names |= {entry["name"], plugin["name"]}
        skills = os.path.normpath(os.path.join(root, plugin["skills"]))
        if skills != os.path.normpath("home/dot_agents/skills"):
            raise ValueError(f"skills points at {skills}, not home/dot_agents/skills")
    except (OSError, ValueError, KeyError, TypeError) as err:
        print(f"{kind}: {type(err).__name__}: {err}")
        ok = False
if len(names) > 1:
    print(f"plugin names differ: {sorted(names)}")
    ok = False
sys.exit(not ok)
PY

# Every skill the global rules name exists.
while IFS= read -r name; do
  [ -n "$name" ] || continue
  [ -d "home/dot_agents/skills/$name" ] || bad "AGENTS.md.tmpl names a skill that doesn't exist: $name"
done < <(grep -oE '([Uu]se( the)? `[a-z][a-z0-9-]*`|`[a-z][a-z0-9-]*` skill)' home/.chezmoitemplates/AGENTS.md.tmpl | sed 's/^[^`]*`//; s/`.*//' | sort -u)

# Each profile renders across Graphiti off/on, and every agent gets the same rules.
for profile in personal work; do
  for graphiti in false true; do
    out="$WORK_TMP/${profile}-graphiti-${graphiti}"
    mkdir -p "$out/home"
    gurl=""
    [ "$graphiti" = true ] && gurl="http://127.0.0.1:8000/mcp/"
    printf '[data]\nprofile = "%s"\nauto_install = false\nenable_graphiti = %s\ngraphiti_url = "%s"\n' \
      "$profile" "$graphiti" "$gurl" > "$out/chezmoi.toml"
    HOME="$out/home" chezmoi --source "$PWD" --destination "$out/home" --config "$out/chezmoi.toml" \
      apply --exclude=scripts 2> "$out/err" || { cat "$out/err"; bad "$profile (graphiti=$graphiti) profile does not render"; continue; }
    h="$out/home"
    diff -r home/dot_agents/skills "$h/.agents/skills" > /dev/null || bad "$profile (graphiti=$graphiti): ~/.agents/skills differs from source"
    if [ "$profile" = work ]; then
      diff -r home/dot_agents/skills "$h/.claude/skills" > /dev/null || bad "$profile (graphiti=$graphiti): ~/.claude/skills differs from source"
    else
      [ ! -e "$h/.claude/skills" ] || bad "$profile (graphiti=$graphiti): ~/.claude/skills is copied, so Claude lists every skill twice. Ignore it in home/.chezmoiignore"
    fi
    for f in .codex/AGENTS.md .gemini/GEMINI.md .config/opencode/AGENTS.md; do
      cmp -s "$h/.claude/CLAUDE.md" "$h/$f" || bad "$profile (graphiti=$graphiti): $f differs from CLAUDE.md"
    done
    rules="$h/.claude/CLAUDE.md"
    if [ "$profile" = work ]; then
      grep -q 'Zero Personal Egress' "$rules" || bad "work (graphiti=$graphiti) rules lost the security boundary"
      ! grep -qE 'home mini PC|Use Gemini' "$rules" || bad "work (graphiti=$graphiti) rules contain a personal-only instruction"
      if [ "$graphiti" = true ]; then
        grep -q 'Work limit:' "$rules" || bad "work (graphiti=true) rules missing Work limit"
      else
        ! grep -q 'Shared Temporal Memory' "$rules" || bad "work (graphiti=false) rules unexpectedly include Graphiti"
      fi
    else
      ! grep -q 'Zero Personal Egress' "$rules" || bad "personal (graphiti=$graphiti) rules contain the work section"
      if [ "$graphiti" = true ]; then
        grep -q 'Shared Temporal Memory' "$rules" || bad "personal (graphiti=true) rules missing Graphiti section"
        ! grep -q 'Work limit:' "$rules" || bad "personal (graphiti=true) rules contain Work limit"
      else
        ! grep -q 'Shared Temporal Memory' "$rules" || bad "personal (graphiti=false) rules unexpectedly include Graphiti"
      fi
    fi
    python3 -c '
import json, sys
with open(sys.argv[1], encoding="utf-8") as fh:
    body = "".join(line for line in fh if not line.lstrip().startswith("//"))
json.loads(body)
' "$h/.config/opencode/opencode.jsonc" || bad "$profile (graphiti=$graphiti): opencode.jsonc is not valid JSONC"
  done
done

# Rendered shell install scripts parse cleanly across profiles and auto_install settings.
for profile in personal work; do
  for auto_install in false true; do
    out="$WORK_TMP/scripts-${profile}-auto-${auto_install}"
    mkdir -p "$out/home"
    printf '[data]\nprofile = "%s"\nauto_install = %s\nenable_graphiti = false\ngraphiti_url = ""\n' \
      "$profile" "$auto_install" > "$out/chezmoi.toml"
    for tmpl in \
      home/run_once_before_10-install-tools.sh.tmpl \
      home/run_onchange_after_20-install-agent-tools.sh.tmpl; do
      rendered="$out/$(basename "$tmpl" .tmpl)"
      if ! HOME="$out/home" chezmoi --source "$PWD" --config "$out/chezmoi.toml" execute-template \
        < "$tmpl" > "$rendered" 2> "$out/err"; then
        cat "$out/err"
        bad "$tmpl failed to render ($profile, auto_install=$auto_install)"
        continue
      fi
      bash -n "$rendered" || bad "$tmpl failed bash -n ($profile, auto_install=$auto_install)"
      if [ "$profile" = work ] && [ "$tmpl" = "home/run_once_before_10-install-tools.sh.tmpl" ]; then
        ! grep -qi 'tailscale' "$rendered" || bad "$tmpl includes Tailscale on work profile (auto_install=$auto_install)"
      fi
    done
  done
done

[ "$fail" = 0 ] && echo "All checks passed."
exit "$fail"
