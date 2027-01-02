#!/usr/bin/env bash
# Tells each agent where the shared memory (Graphiti) is. OpenCode gets it from its own config file.
{{- if not .enable_graphiti }}
exit 0
{{- else }}
url={{ includeTemplate "graphiti-url" . | quote }}
export PATH="$HOME/.local/bin:$HOME/.grok/bin:$PATH:/opt/homebrew/bin:/usr/local/bin"

needs() { command -v "$1" >/dev/null 2>&1 && ! grep -qsF "\"$url\"" "$HOME/$2"; }
if needs claude .claude.json; then
  claude mcp remove --scope user graphiti >/dev/null 2>&1
  claude mcp add --scope user --transport http graphiti "$url"
fi
if needs codex .codex/config.toml; then
  codex mcp add graphiti --url "$url"
fi
if needs gemini .gemini/settings.json; then
  gemini mcp add --scope user --transport http graphiti "$url"
fi
if needs grok .grok/config.toml; then
  grok mcp add --scope user --transport http graphiti "$url"
fi
if command -v agy >/dev/null 2>&1 && ! agy mcp list 2>/dev/null | grep -qF "$url"; then
  agy mcp add --type http graphiti "$url"
fi
exit 0
{{- end }}
