#!/usr/bin/env bash
# notify-macos.sh -- macOS notification sender for claude-yap

send_macos_notification() {
  local title="$1" message="$2" sound="$3" bundle_id="$4"

  # Try terminal-notifier first (best experience)
  local TN=""
  if command -v terminal-notifier &>/dev/null; then
    TN="terminal-notifier"
  elif [ -x "/opt/homebrew/bin/terminal-notifier" ]; then
    TN="/opt/homebrew/bin/terminal-notifier"
  elif [ -x "/usr/local/bin/terminal-notifier" ]; then
    TN="/usr/local/bin/terminal-notifier"
  fi

  if [ -n "$TN" ]; then
    "$TN" -title "$title" -message "$message" -sound "$sound" \
           -sender "$bundle_id" -activate "$bundle_id" 2>/dev/null
  else
    # Fallback to osascript
    osascript -e "display notification \"$message\" with title \"$title\" sound name \"$sound\"" 2>/dev/null
  fi
}
