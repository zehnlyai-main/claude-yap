#!/usr/bin/env bash
# claude-yap -- Fun notifications for Claude Code
# https://github.com/zehnlyai-main/claude-yap
# Author: abdulrohman

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/config.json"
EVENT_TYPE="${1:-stop}"

# --- Test mode ---
if [ "$EVENT_TYPE" = "test" ]; then
  SUBTYPE="${2:-stop}"
  EVENT_TYPE="$SUBTYPE"
  echo "claude-yap: sending test $EVENT_TYPE notification..."
fi

# --- Config command ---
if [ "$EVENT_TYPE" = "config" ]; then
  ${EDITOR:-vi} "$CONFIG_FILE"
  exit 0
fi

# --- Packs command ---
if [ "$EVENT_TYPE" = "packs" ]; then
  echo "Available message packs:"
  for f in "$SCRIPT_DIR/message-packs/"*.json; do
    name=$(basename "$f" .json)
    desc=""
    if command -v jq &>/dev/null; then
      desc=$(jq -r '.name // ""' "$f" 2>/dev/null)
    fi
    echo "  - $name ($desc)"
  done
  exit 0
fi

# --- Load config ---
if [ ! -f "$CONFIG_FILE" ]; then
  exit 0
fi

if ! command -v jq &>/dev/null; then
  exit 0
fi

NAME_PREFIX=$(jq -r '.name_prefix // "Master"' "$CONFIG_FILE")
PACK=$(jq -r '.message_pack // "default"' "$CONFIG_FILE")
TITLE=$(jq -r '.title // "Claude Code"' "$CONFIG_FILE")
EDITOR_OVERRIDE=$(jq -r '.editor // "auto"' "$CONFIG_FILE")

# --- Determine sound ---
if [ "$EVENT_TYPE" = "stop" ]; then
  SOUND=$(jq -r '.sounds.stop // "Glass"' "$CONFIG_FILE")
else
  SOUND=$(jq -r '.sounds.notification // "Ping"' "$CONFIG_FILE")
fi

# --- Build message list ---
PACK_FILE="$SCRIPT_DIR/message-packs/${PACK}.json"
if [ ! -f "$PACK_FILE" ]; then
  PACK_FILE="$SCRIPT_DIR/message-packs/default.json"
fi

if [ "$EVENT_TYPE" = "stop" ]; then
  JQ_KEY="stop_messages"
  CUSTOM_KEY="custom_stop_messages"
else
  JQ_KEY="notification_messages"
  CUSTOM_KEY="custom_notification_messages"
fi

# Get pack messages + custom messages, replace {name} placeholder
MESSAGES=()
while IFS= read -r line; do
  [ -n "$line" ] && MESSAGES+=("$line")
done < <(jq -r --arg key "$JQ_KEY" --arg prefix "$NAME_PREFIX" \
  '.[$key] // [] | map(gsub("\\{name\\}"; $prefix)) | .[]' \
  "$PACK_FILE" 2>/dev/null)

# Add custom messages
while IFS= read -r line; do
  [ -n "$line" ] && MESSAGES+=("$line")
done < <(jq -r --arg key "$CUSTOM_KEY" --arg prefix "$NAME_PREFIX" \
  '.[$key] // [] | map(gsub("\\{name\\}"; $prefix)) | .[]' \
  "$CONFIG_FILE" 2>/dev/null)

# Fallback
if [ ${#MESSAGES[@]} -eq 0 ]; then
  if [ "$EVENT_TYPE" = "stop" ]; then
    MESSAGES=("Done!")
  else
    MESSAGES=("Need your attention!")
  fi
fi

# --- Pick random message ---
MSG="${MESSAGES[$((RANDOM % ${#MESSAGES[@]}))]}"

# --- Detect editor ---
source "$SCRIPT_DIR/lib/detect-env.sh"
if [ "$EDITOR_OVERRIDE" != "auto" ]; then
  BUNDLE_ID=$(get_bundle_id "$EDITOR_OVERRIDE")
else
  BUNDLE_ID=$(detect_bundle_id)
fi

# --- Send notification ---
OS="$(uname -s)"
if [ "$OS" = "Darwin" ]; then
  source "$SCRIPT_DIR/lib/notify-macos.sh"
  send_macos_notification "$TITLE" "$MSG" "$SOUND" "$BUNDLE_ID"
elif [ "$OS" = "Linux" ]; then
  source "$SCRIPT_DIR/lib/notify-linux.sh"
  send_linux_notification "$TITLE" "$MSG" "$SOUND"
fi

exit 0
