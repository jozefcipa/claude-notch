#!/bin/sh
# Claude Code hook -> ~/.claude/session-states/<session_id>.json (read by ClaudeNotch).
# Usage: hook.sh <idle|working|waiting|error|resume|done|end>
#   error  = StopFailure (rate limit, billing, outage...): message = Claude's API error text.
#   resume = PostToolUse: flips waiting -> working once a permission prompt was answered.
dir="$HOME/.claude/session-states"
state=$1
input=$(cat)
sid=$(printf '%s' "$input" | jq -r '.session_id // empty' 2>/dev/null)
[ -z "$sid" ] && exit 0
f="$dir/$sid.json"

if [ "$state" = end ]; then rm -f "$f"; exit 0; fi
if [ "$state" = resume ]; then
  grep -q '"waiting"' "$f" 2>/dev/null || exit 0
  state=working
fi
if [ "$state" = waiting ]; then
  # idle_prompt fires ~60 s after Stop (just a reminder); auth_success is not a prompt.
  case $(printf '%s' "$input" | jq -r '.notification_type // empty' 2>/dev/null) in
    idle_prompt | auth_success | elicitation_complete | elicitation_response | agent_completed | quota_auto_resume_*) exit 0 ;;
  esac
fi

# PID of the claude process, so the app can drop sessions that died without SessionEnd.
pid=""
p=$PPID
for _ in 1 2 3 4 5 6; do
  [ "$(basename -- "$(ps -o comm= -p "$p" 2>/dev/null)")" = claude ] && { pid=$p; break; }
  p=$(ps -o ppid= -p "$p" 2>/dev/null | tr -d ' ')
  [ -z "$p" ] && break
done

# Where the session lives, so the app can focus it: the tty of the claude process (the most reliable key),
# plus TERM_PROGRAM and a few terminal-specific env vars that the app's terminal providers may use.
tty=""
[ -n "$pid" ] && tty=$(ps -o tty= -p "$pid" 2>/dev/null | tr -d ' ')
case $tty in "" | "??") tty="" ;; *) tty="/dev/$tty" ;; esac

mkdir -p "$dir"
[ -f "$f" ] && old=$f || old=/dev/null
printf '%s' "$input" | jq --arg state "$state" --arg pid "$pid" --arg tty "$tty" --slurpfile old "$old" '
  ($old[0] // {}) as $o
  | {state: $state, cwd: (.cwd // $o.cwd // ""),
     prompt: (.prompt // $o.prompt // ""),
     message: (if $state == "waiting" then (.message // .tool_input.questions[0].question // "")
               elif $state == "error" then (.last_assistant_message // .error_details // .error // "error")
               else "" end),
     pid: ($pid | tonumber? // null), terminal: {program: ($ENV.TERM_PROGRAM // null),
                tty: (if $tty == "" then null else $tty end),
                env: (["ITERM_SESSION_ID", "TERM_SESSION_ID", "KITTY_WINDOW_ID", "WEZTERM_PANE", "TMUX_PANE"]
                      | map(select($ENV[.] != null) | {(.): $ENV[.]}) | add // {})},
     start: (if $state == "working" and ($o.state != "working" and $o.state != "waiting") then now else ($o.start // now) end),
     ts: now}' > "$f.tmp"
mv "$f.tmp" "$f"
exit 0
