#!/bin/sh
# Fake a session for UI testing: demo.sh <working|waiting|done|idle|end> [name]   (name defaults to "demo")
name=${2:-demo}
printf '{"session_id":"demo-%s","cwd":"/Users/me/%s","prompt":"Refactor the billing service","message":"Claude needs permission to use Bash","notification_type":"permission_prompt"}' "$name" "$name" \
  | "$(dirname "$0")/hook.sh" "$1"
