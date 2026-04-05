#!/usr/bin/env bash
# detect-env.sh -- Auto-detect coding environment for claude-yap

get_bundle_id() {
  local editor_name="$1"
  case "$editor_name" in
    vscode|code)      echo "com.microsoft.VSCode" ;;
    cursor)           echo "com.todesktop.230313mzl4w4u92" ;;
    antigravity)      echo "com.google.antigravity" ;;
    windsurf)         echo "com.codeium.windsurf" ;;
    zed)              echo "dev.zed.Zed" ;;
    iterm|iterm2)     echo "com.googlecode.iterm2" ;;
    terminal)         echo "com.apple.Terminal" ;;
    ghostty)          echo "com.mitchellh.ghostty" ;;
    warp)             echo "dev.warp.Warp-Stable" ;;
    kitty)            echo "net.kovidgoyal.kitty" ;;
    alacritty)        echo "org.alacritty" ;;
    *)                echo "com.apple.Terminal" ;;
  esac
}

detect_bundle_id() {
  # Method 1: Walk parent process tree
  local CUR=$$
  while [ "$CUR" != "1" ] && [ -n "$CUR" ]; do
    local PAR
    PAR=$(ps -o ppid= -p "$CUR" 2>/dev/null | tr -d ' ')
    [ -z "$PAR" ] && break
    local COMM
    COMM=$(ps -o comm= -p "$PAR" 2>/dev/null)
    COMM="${COMM##*/}"
    case "$COMM" in
      *Antigravity*)  echo "com.google.antigravity"; return ;;
      *Cursor*)       echo "com.todesktop.230313mzl4w4u92"; return ;;
      Code|code)      echo "com.microsoft.VSCode"; return ;;
      *Windsurf*)     echo "com.codeium.windsurf"; return ;;
      *Zed*)          echo "dev.zed.Zed"; return ;;
      iTerm2)         echo "com.googlecode.iterm2"; return ;;
      Terminal)       echo "com.apple.Terminal"; return ;;
      ghostty)        echo "com.mitchellh.ghostty"; return ;;
      *Warp*)         echo "dev.warp.Warp-Stable"; return ;;
      kitty)          echo "net.kovidgoyal.kitty"; return ;;
      alacritty)      echo "org.alacritty"; return ;;
    esac
    CUR="$PAR"
  done

  # Method 2: TERM_PROGRAM env var
  case "${TERM_PROGRAM:-}" in
    vscode)         echo "com.microsoft.VSCode" ;;
    iTerm.app)      echo "com.googlecode.iterm2" ;;
    Apple_Terminal)  echo "com.apple.Terminal" ;;
    ghostty)        echo "com.mitchellh.ghostty" ;;
    WarpTerminal)   echo "dev.warp.Warp-Stable" ;;
    *)              echo "com.apple.Terminal" ;;
  esac
}
