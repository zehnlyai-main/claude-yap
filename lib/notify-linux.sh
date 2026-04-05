#!/usr/bin/env bash
# notify-linux.sh -- Linux notification sender for claude-yap

send_linux_notification() {
  local title="$1" message="$2" sound="$3"

  # Send desktop notification
  if command -v notify-send &>/dev/null; then
    notify-send "$title" "$message" --app-name="Claude Code" 2>/dev/null
  fi

  # Play sound (best effort)
  if command -v paplay &>/dev/null; then
    case "$sound" in
      Glass|Ping|Pop)
        paplay /usr/share/sounds/freedesktop/stereo/message-new-instant.oga 2>/dev/null &
        ;;
      *)
        paplay /usr/share/sounds/freedesktop/stereo/bell.oga 2>/dev/null &
        ;;
    esac
  fi
}
