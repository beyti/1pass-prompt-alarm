# 1pass-prompt-alarm

A [Claude Code](https://claude.com/claude-code) hook for macOS that plays a sound
and shows a notification when a git commit has been waiting on a 1Password
signature for 10 seconds.

If commits are SSH-signed through 1Password, its approval prompt times out when
nobody answers, and the commit fails. This gives you time to approve it
first, and only makes noise if you missed it.

It only covers signing for git commands that Claude Code runs. Other 1Password
prompts, such as `op` CLI access or browser unlocks, don't trigger it.

## Install

Requires macOS, `jq`, and git commit signing through 1Password (`op-ssh-sign`).

```sh
mkdir -p ~/.claude/hooks
cp signing-alert.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/signing-alert.sh
```

Add the hook to `~/.claude/settings.json`, merging it with any hooks you already have:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "~/.claude/hooks/signing-alert.sh",
            "timeout": 5,
            "async": true
          }
        ]
      }
    ]
  }
}
```

## Customize

- **Delay:** change `sleep 10` in `signing-alert.sh`.
- **Sound:** put any file `afplay` can play (mp3, wav, m4a, aiff) at
  `~/.claude/hooks/signing-alert-sound`, with no extension. Without one, the
  macOS Hero sound plays.

## License

MIT
