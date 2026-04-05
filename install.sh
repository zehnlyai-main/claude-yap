#!/usr/bin/env bash
# claude-yap installer
# curl -fsSL https://raw.githubusercontent.com/zehnlyai-main/claude-yap/main/install.sh | bash
set -euo pipefail

REPO="zehnlyai-main/claude-yap"
INSTALL_DIR="$HOME/.claude-yap"
BRANCH="main"

# --- Banner ---
echo ""
echo "  ╔══════════════════════════════════════╗"
echo "  ║         claude-yap 🗣️                ║"
echo "  ║   Fun notifications for Claude Code  ║"
echo "  ╚══════════════════════════════════════╝"
echo ""
echo "  by abdulrohman (github.com/$REPO)"
echo ""

# --- Check OS ---
OS="$(uname -s)"
echo "Detected OS: $OS"

# --- Install dependencies ---
if [ "$OS" = "Darwin" ]; then
  # macOS
  if ! command -v brew &>/dev/null; then
    echo "Homebrew not found. Please install it first: https://brew.sh"
    exit 1
  fi
  if ! command -v terminal-notifier &>/dev/null; then
    echo "Installing terminal-notifier..."
    brew install terminal-notifier
  else
    echo "terminal-notifier: already installed"
  fi
  if ! command -v jq &>/dev/null; then
    echo "Installing jq..."
    brew install jq
  else
    echo "jq: already installed"
  fi
elif [ "$OS" = "Linux" ]; then
  if ! command -v notify-send &>/dev/null; then
    echo "Installing libnotify..."
    if command -v apt-get &>/dev/null; then
      sudo apt-get install -y libnotify-bin
    elif command -v dnf &>/dev/null; then
      sudo dnf install -y libnotify
    elif command -v pacman &>/dev/null; then
      sudo pacman -S --noconfirm libnotify
    else
      echo "Could not install libnotify. Please install it manually."
    fi
  else
    echo "notify-send: already installed"
  fi
  if ! command -v jq &>/dev/null; then
    echo "Installing jq..."
    if command -v apt-get &>/dev/null; then
      sudo apt-get install -y jq
    elif command -v dnf &>/dev/null; then
      sudo dnf install -y jq
    elif command -v pacman &>/dev/null; then
      sudo pacman -S --noconfirm jq
    else
      echo "Could not install jq. Please install it manually."
    fi
  else
    echo "jq: already installed"
  fi
else
  echo "Unsupported OS: $OS"
  exit 1
fi

# --- Download claude-yap ---
echo ""
echo "Installing claude-yap to $INSTALL_DIR..."

if [ -d "$INSTALL_DIR" ]; then
  echo "Updating existing installation..."
  rm -rf "$INSTALL_DIR"
fi

if command -v git &>/dev/null; then
  git clone --depth 1 "https://github.com/$REPO.git" "$INSTALL_DIR" 2>/dev/null
else
  # Fallback: download tarball
  mkdir -p "$INSTALL_DIR"
  curl -fsSL "https://github.com/$REPO/archive/refs/heads/$BRANCH.tar.gz" | \
    tar xz -C "$INSTALL_DIR" --strip-components=1
fi

chmod +x "$INSTALL_DIR/claude-yap.sh"

# --- Interactive setup ---
echo ""

# Name prefix
read -rp "What should Claude call you? [Master]: " NAME_INPUT
NAME_PREFIX="${NAME_INPUT:-Master}"

# Message pack
echo ""
echo "Pick a message pack:"
echo "  1) default  - The OG vibes (Done Master, Cooked Master...)"
echo "  2) casual   - Chill (Yo boss, it's done...)"
echo "  3) formal   - Corporate (Task completed successfully...)"
echo "  4) anime    - Senpai notice me mode"
echo "  5) pirate   - Arr, the task be done cap'n!"
read -rp "Choose [1]: " PACK_INPUT
case "${PACK_INPUT:-1}" in
  2) PACK="casual" ;;
  3) PACK="formal" ;;
  4) PACK="anime" ;;
  5) PACK="pirate" ;;
  *) PACK="default" ;;
esac

# Editor
echo ""
echo "Which editor/terminal do you use?"
echo "  1) auto        - Auto-detect (recommended)"
echo "  2) vscode      - VS Code"
echo "  3) cursor      - Cursor"
echo "  4) antigravity - Google Antigravity"
echo "  5) windsurf    - Windsurf"
echo "  6) zed         - Zed"
echo "  7) iterm2      - iTerm2"
echo "  8) terminal    - Terminal.app"
echo "  9) ghostty     - Ghostty"
echo "  10) warp       - Warp"
read -rp "Choose [1]: " EDITOR_INPUT
case "${EDITOR_INPUT:-1}" in
  2) EDITOR_CHOICE="vscode" ;;
  3) EDITOR_CHOICE="cursor" ;;
  4) EDITOR_CHOICE="antigravity" ;;
  5) EDITOR_CHOICE="windsurf" ;;
  6) EDITOR_CHOICE="zed" ;;
  7) EDITOR_CHOICE="iterm2" ;;
  8) EDITOR_CHOICE="terminal" ;;
  9) EDITOR_CHOICE="ghostty" ;;
  10) EDITOR_CHOICE="warp" ;;
  *) EDITOR_CHOICE="auto" ;;
esac

# Hook target
echo ""
echo "Where should hooks be installed?"
echo "  1) global  - ~/.claude/settings.json (all projects)"
echo "  2) project - .claude/settings.json (this project, shared with team)"
echo "  3) local   - .claude/settings.local.json (this project, personal)"
read -rp "Choose [1]: " TARGET_INPUT
case "${TARGET_INPUT:-1}" in
  2) HOOK_TARGET="project" ;;
  3) HOOK_TARGET="local" ;;
  *) HOOK_TARGET="global" ;;
esac

# --- Write config ---
cat > "$INSTALL_DIR/config.json" << CONF
{
  "name_prefix": "$NAME_PREFIX",
  "message_pack": "$PACK",
  "custom_stop_messages": [],
  "custom_notification_messages": [],
  "sounds": {
    "stop": "Glass",
    "notification": "Ping"
  },
  "editor": "$EDITOR_CHOICE",
  "title": "Claude Code"
}
CONF

echo ""
echo "Config saved to $INSTALL_DIR/config.json"

# --- Merge hooks into Claude settings ---
case "$HOOK_TARGET" in
  global)  SETTINGS_FILE="$HOME/.claude/settings.json" ;;
  project) SETTINGS_FILE=".claude/settings.json" ;;
  local)   SETTINGS_FILE=".claude/settings.local.json" ;;
esac

mkdir -p "$(dirname "$SETTINGS_FILE")"

STOP_CMD="$INSTALL_DIR/claude-yap.sh stop"
NOTIF_CMD="$INSTALL_DIR/claude-yap.sh notification"

if [ -f "$SETTINGS_FILE" ]; then
  SETTINGS=$(cat "$SETTINGS_FILE")
else
  SETTINGS='{}'
fi

# Merge hooks using jq (non-destructive)
SETTINGS=$(echo "$SETTINGS" | jq \
  --arg stop_cmd "$STOP_CMD" \
  --arg notif_cmd "$NOTIF_CMD" \
  '
  def remove_yap: map(select(.hooks | all(.command | test("claude-yap") | not)));
  def make_hook($cmd): {"matcher":"","hooks":[{"type":"command","command":$cmd}]};

  .hooks.Stop = ((.hooks.Stop // []) | remove_yap) + [make_hook($stop_cmd)] |
  .hooks.Notification = ((.hooks.Notification // []) | remove_yap) + [make_hook($notif_cmd)]
  ')

echo "$SETTINGS" | jq '.' > "$SETTINGS_FILE"

echo "Hooks installed to $SETTINGS_FILE"

# --- Test ---
echo ""
echo "Sending test notification..."
"$INSTALL_DIR/claude-yap.sh" test stop

echo ""
echo "  ✅ claude-yap installed!"
echo ""
echo "  Commands:"
echo "    ~/.claude-yap/claude-yap.sh test           - Test notifications"
echo "    ~/.claude-yap/claude-yap.sh config          - Edit config"
echo "    ~/.claude-yap/claude-yap.sh packs           - List message packs"
echo ""
echo "  Config: ~/.claude-yap/config.json"
echo "  Uninstall: ~/.claude-yap/uninstall.sh"
echo ""
