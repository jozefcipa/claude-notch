#!/bin/sh
# Fake a session for UI testing: demo.sh <working|waiting|done|idle|end> [name]   (name defaults to "demo")
name=${2:-demo}
hook="$(dirname "$0")/hook.sh"
payload=$(printf '{"session_id":"demo-%s","cwd":"/Users/me/%s","prompt":"Refactor the billing service","message":"Claude needs permission to use Bash","notification_type":"permission_prompt"}' "$name" "$name")
if [ "$1" = done ]; then
  # Backdate the run start by a random 3 s .. 2 h (log-uniform) so "took ..." varies.
  printf '%s' "$payload" | "$hook" working
  f="$HOME/.claude/session-states/demo-$name.json"
  secs=$(awk 'BEGIN { srand(); print 3 * exp(rand() * log(2400)) }')
  jq --argjson secs "$secs" '.start = now - $secs' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
fi
printf '%s' "$payload" | "$hook" "$1"
