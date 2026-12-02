#!/bin/sh
# Usage: install-hooks.sh [install|remove]. Idempotent; backs up settings.json first.
# Copies hook.sh to a stable path (~/.claude/hooks) so the app can be moved or updated.
S="${CLAUDE_SETTINGS:-$HOME/.claude/settings.json}"
HOOK="$HOME/.claude/hooks/claude-notch-hook.sh"
SRC="$(cd "$(dirname "$0")" && pwd)/hook.sh"
[ -f "$S" ] || echo '{}' > "$S"
cp "$S" "$S.bak-claude-notch"
drop='.hooks |= ((. // {}) | with_entries(.value |= map(select(.hooks | all(.command | startswith($h) | not)))) | with_entries(select(.value | length > 0)))'

if [ "${1:-install}" = remove ]; then
  jq --arg h "$HOOK" "$drop" "$S.bak-claude-notch" > "$S" && rm -f "$HOOK" && echo "hooks removed"
  exit $?
fi

mkdir -p "$(dirname "$HOOK")" && cp "$SRC" "$HOOK" && chmod +x "$HOOK"
jq --arg h "$HOOK" "$drop"'
  | def add(ev; arg; m):
      .hooks[ev] = (.hooks[ev] // []) + [({hooks: [{type: "command", command: ($h + " " + arg)}]} + (if m then {matcher: m} else {} end))];
  add("SessionStart"; "idle"; null)
  | add("UserPromptSubmit"; "working"; null)
  | add("PostToolUse"; "resume"; "*")
  | add("PreToolUse"; "waiting"; "AskUserQuestion|ExitPlanMode")
  | add("Notification"; "waiting"; null)
  | add("Stop"; "done"; null)
  | add("StopFailure"; "error"; null)
  | add("SessionEnd"; "end"; null)
' "$S.bak-claude-notch" > "$S" && echo "hooks installed"
