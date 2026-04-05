# claude-yap 🗣️

> Fun, customizable desktop notifications for Claude Code.
> Never miss when Claude finishes cooking or needs your attention.

## Quick Install

```bash
curl -fsSL https://raw.githubusercontent.com/zehnlyai-main/claude-yap/main/install.sh | bash
```

The installer will:
- Install dependencies (`terminal-notifier` on macOS, `notify-send` on Linux)
- Ask what Claude should call you
- Let you pick a message pack
- Auto-detect your editor
- Set up the hooks in your Claude Code settings

## What It Does

Claude Code has a hook system. claude-yap plugs into it so you get desktop notifications when:

- **Claude finishes a task** — "Cooked Master 🍳"
- **Claude needs your input** — "Master, pretty please? 🥹"

Messages are randomized from fun message packs. Fully customizable.

## Supported Environments

### Platforms

| Platform | Notification Method |
|----------|-------------------|
| macOS | terminal-notifier |
| Linux | notify-send |

### Editors & Terminals (auto-detected)

| Editor/Terminal | Supported |
|----------------|-----------|
| VS Code | Yes |
| Cursor | Yes |
| Google Antigravity | Yes |
| Windsurf | Yes |
| Zed | Yes |
| iTerm2 | Yes |
| Terminal.app | Yes |
| Ghostty | Yes |
| Warp | Yes |
| Kitty | Yes |
| Alacritty | Yes |

On macOS, notifications appear with your editor's icon and clicking them brings you back to it.

## Customize

Edit `~/.claude-yap/config.json`:

```json
{
  "name_prefix": "Boss",
  "message_pack": "casual",
  "sounds": { "stop": "Hero", "notification": "Submarine" },
  "editor": "auto"
}
```

### Message Packs

| Pack | Vibe |
|------|------|
| `default` | The OG (Master, done, cooked, crushed it) |
| `casual` | Chill (Yo, it's done, EZ clap) |
| `formal` | Corporate (Task completed, awaiting input) |
| `anime` | Weeb (Senpai, I finished! uwu) |
| `pirate` | Arr (The task be done, cap'n!) |

### Custom Messages

Add your own in config.json:

```json
{
  "custom_stop_messages": ["LFG {name}! 🚀", "W {name} 🏆"],
  "custom_notification_messages": ["Oi {name}! Look! 📢"]
}
```

Use `{name}` as a placeholder — it gets replaced with your `name_prefix`.

### Available Sounds (macOS)

Basso, Blow, Bottle, Frog, Funk, Glass, Hero, Morse, Ping, Pop, Purr, Sosumi, Submarine, Tink

## Commands

```bash
~/.claude-yap/claude-yap.sh test              # Send a test notification
~/.claude-yap/claude-yap.sh test stop          # Test stop notification
~/.claude-yap/claude-yap.sh test notification  # Test approval notification
~/.claude-yap/claude-yap.sh config             # Open config in your editor
~/.claude-yap/claude-yap.sh packs              # List available message packs
```

## How It Works

1. Install script drops files into `~/.claude-yap/`
2. Adds hook entries to your Claude Code settings (non-destructive merge)
3. When Claude triggers a Stop or Notification event, it calls `~/.claude-yap/claude-yap.sh`
4. The script reads your config, picks a random message, detects your editor, and sends a native notification

## Uninstall

```bash
~/.claude-yap/uninstall.sh
```

## License

MIT — by [abdulrohman](https://github.com/zehnlyai-main)
