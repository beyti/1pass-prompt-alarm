#!/usr/bin/env bash
# PreToolUse(Bash) hook: chime and notify when a git commit is waiting on a
# 1Password signature, since every commit is SSH-signed through 1Password and
# its approval prompt times out ("failed to fill whole buffer") if nobody answers.
# Never blocks the command: it always exits 0.
#
# Only a signature that actually waits on the user chimes. An unlocked 1Password
# signs in ~0.2s, so a watcher alerts only if op-ssh-sign is still running 10s
# after it appears — a locked vault or an approval prompt, and nothing else.
cmd=$(jq -r '.tool_input.command // empty' 2>/dev/null)
[[ -z "$cmd" ]] && exit 0

# Each shell segment separately: git [options] <subcommand>, where the
# subcommand creates a commit. The trailing space-or-end keeps merge-base and the
# like out; flags that make the subcommand commit nothing are skipped.
sp='[[:space:]]'
creates="(^|$sp)git($sp[^;&|]*)?$sp(commit|merge|rebase|cherry-pick|revert|am|pull)($sp|\$)"
inert="$sp--(abort|quit|skip|dry-run|no-commit|ff-only)($sp|\$)"
hit=0
while IFS= read -r seg; do
  if [[ "$seg" =~ $creates ]] && ! [[ "$seg" =~ $inert ]]; then hit=1; break; fi
done < <(printf '%s\n' "$cmd" | awk '{ gsub(/&&|\|\||[;|&]/, "\n"); print }')

# Any file afplay can play (mp3, wav, m4a, aiff). Falls back to Hero when the
# file is missing, so a moved file never silences the alert.
sound="$HOME/.claude/hooks/signing-alert-sound"
[[ -e "$sound" ]] || sound=/System/Library/Sounds/Hero.aiff

(( hit )) || exit 0

alert() {
  afplay "$sound" >/dev/null 2>&1 &
  # Silent: the sound above is the alert, so the banner doesn't play a second.
  osascript -e 'display notification "Approve the commit signature in 1Password" with title "Claude Code"' >/dev/null 2>&1 &
}

# Detached so the command starts at once. Waits up to 2 minutes for the
# signature, since pre-commit hooks can run long before git signs; checks every
# 0.2s.
(
  for (( i = 0; i < 600; i++ )); do
    pid=$(pgrep -nx op-ssh-sign) && break
    sleep 0.2
  done
  [[ -z "$pid" ]] && exit 0
  sleep 10
  kill -0 "$pid" 2>/dev/null && alert
) </dev/null >/dev/null 2>&1 &
disown
exit 0
