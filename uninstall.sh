#!/usr/bin/env bash
# claude-yap uninstaller
set -euo pipefail

echo "Removing claude-yap..."

# Remove hooks from all known settings locations
for f in \
  "$HOME/.claude/settings.json" \
  "$HOME/.claude/settings.local.json" \
  ".claude/settings.json" \
  ".claude/settings.local.json"; do

  if [ -f "$f" ] && command -v jq &>/dev/null; then
    UPDATED=$(jq '
      .hooks.Stop = ((.hooks.Stop // []) | map(select(.hooks | all(.command | test("claude-yap") | not)))) |
      .hooks.Notification = ((.hooks.Notification // []) | map(select(.hooks | all(.command | test("claude-yap") | not)))) |
      if .hooks.Stop == [] then del(.hooks.Stop) else . end |
      if .hooks.Notification == [] then del(.hooks.Notification) else . end |
      if .hooks == {} then del(.hooks) else . end
    ' "$f" 2>/dev/null) && echo "$UPDATED" | jq '.' > "$f"
    echo "  Cleaned $f"
  fi
done

# Remove install directory
if [ -d "$HOME/.claude-yap" ]; then
  rm -rf "$HOME/.claude-yap"
  echo "  Removed ~/.claude-yap/"
fi

echo ""
echo "claude-yap removed. Sad to see you go! 😢"
