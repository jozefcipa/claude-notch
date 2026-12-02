# ClaudeSessionsBar

A macOS menu-bar app that shows every running [Claude Code](https://claude.com/claude-code) session and what it is doing: **Working…**, **Waiting for input**, **Done**, **Error** or **Idle**. While anything is active, a small "live activity" island grows out of the notch with a pulsing border, so you can tell at a glance when Claude needs you, even with the terminal buried under other windows.

| Working | Waiting for input | Done | Error |
|:--:|:--:|:--:|:--:|
| ![Working](docs/island-working.png) | ![Waiting](docs/island-waiting.png) | ![Done](docs/island-done.png) | ![Error](docs/island-error.png) |
| outline only, slow orange pulse, for as long as Claude works | activity pill with a fast amber pulse | activity pill with a steady green glow |

The menu-bar popover lists every session, most urgent first:

<img src="docs/popover.png" width="340" alt="Menu-bar popover with four sessions">

## Features

- **Live session list**: project name, your last prompt (or Claude's permission message while it waits), status pill, time since the last update.
- **Notch island, timed so it never nags**: *working* only shows a pulsing outline around the notch. *Waiting for input* and *Error* show the full activity pill for 5 s, then keep the outline until the session moves on. *Done* shows the pill for 5 s, then the outline for another 10 s, then hides itself (both durations are settings). Any new hook activity restarts the cycle.
- **Activity pill**: shows the most urgent session plus a `+N` badge for the others. It is a rounded rectangle right under the notch, so it never covers your menu items, and it ignores clicks. On Macs without a notch it appears at the top center.
- **Hover to get it out of the way**: move the pointer onto the island and it collapses to just a pulsing outline around the notch, so it never blocks the browser tab bar underneath. The next state change of any session (new prompt, permission request, done) restarts the cycle.
- **Click to jump to the terminal (iTerm2)**: rows of sessions running in iTerm2 show a pointing-hand cursor and a hover highlight; clicking one brings that exact window, tab and pane to the front. The hook records where the session lives (the `claude` process's tty, `TERM_PROGRAM` and a few terminal env vars); the iTerm provider matches the tty against AppleScript's `tty of session` (because `ITERM_SESSION_ID` goes stale when iTerm restores windows) and falls back to the session UUID. The first click triggers macOS's "control iTerm2" permission prompt. Sessions in other terminals are listed but not clickable.
- **Pixel bot**: a pixel-art bot in Claude orange, drawn on a 16×10 grid. It paces while working, waves when it needs you, and hops with happy eyes when done.
- **Menu-bar icon**: the bot as a template image, with a count of active sessions.
- **Settings in the UI** (popover → *Settings*), as a clean list of rows:
  - Launch at login
  - Live activity on/off, with how long the activity pill shows (default 5 s) and how long the outline lingers after a session finishes (default 10 s)
  - Claude Code hooks: a green "Installed" pill (amber when missing or outdated) plus Install / Update / Remove
- **Hook detection**: every 5 s the app checks that all its hooks are wired in `~/.claude/settings.json` and the script exists. If not, the popover opens with a banner (or "out of date" after an app update that adds hooks) with a one-click Install / Update button.
- **Remove a session by hand**: right-click a row → *Remove*. It only deletes the state file; a session that is still running comes back on its next hook event.
- **Self-cleaning**: the state file is deleted on exit, and if a `claude` process dies without saying goodbye (crash, closed terminal) it is deleted as soon as its PID is gone. Files with no recorded PID are deleted after 24 h; corrupt or leftover temp files after 1 h. Nothing piles up in `~/.claude/session-states/`.

## Install

Requires macOS 15+, Swift 6 toolchain (Xcode or Command Line Tools), `jq` (ships with macOS 15+) and [`just`](https://github.com/casey/just).

```sh
just app     # build, ad-hoc sign and copy to /Applications
just open    # launch; click the menu-bar icon → Settings → Install hooks
```

Then start a new `claude` session (sessions that were already running show up on their next prompt). Turn on **Launch at login** in Settings. Login items need the app to run from a bundle, so use the `/Applications` copy, not `just run`.

`just` lists every recipe:

| Recipe | What it does |
|---|---|
| `just app` | build the `.app` and install it to `/Applications` |
| `just open` | open the installed app |
| `just run` / `just build` | run / build the debug binary (no bundle, so no login item) |
| `just hooks` / `just unhooks` | add / remove the hooks from the terminal (same as the Settings button) |
| `just demo working` | fake a session to preview the UI: `working`, `waiting`, `done`, `idle`, `end` |
| `just demo-clean` | delete all fake sessions |
| `just clean` | remove build output |

## How it works

```
Claude Code ──hook event──▶ scripts/hook.sh ──▶ ~/.claude/session-states/<session_id>.json
                                                         │  polled every 0.5 s
                                                         ▼
                                       SessionStore ──▶ popover + notch island
```

**1. Hooks write state.** `hook.sh` is registered for these Claude Code events and maps each to a state:

| Hook event | State |
|---|---|
| `SessionStart` | idle |
| `UserPromptSubmit` | working (also stores your prompt) |
| `Notification` (permission prompts) | waiting for input |
| `PreToolUse` for `AskUserQuestion` / `ExitPlanMode` | waiting for input |
| `PostToolUse` | working again, but only if the session was waiting (a prompt was answered) |
| `Stop` | done |
| `StopFailure` | error (red; shows Claude's API error text, e.g. "API Error: Rate limit reached") |
| `SessionEnd` | session removed |

The `idle_prompt` notification (a reminder ~60 s after Claude finishes) is ignored, so a finished session stays "Done". The script writes `{state, cwd, prompt, message, pid, terminal: {program, tty, env}, ts}` atomically (temp file + `mv`) and finds the `claude` PID by walking up the process tree. It never blocks Claude: one `jq` call and a file write.

**2. The app reads state.** `SessionStore` polls the folder, drops dead PIDs, sorts sessions (waiting → working → done → idle) and works out what the notch should show: waiting beats working beats a recent "done".

**3. The notch island.** A borderless, click-through `NSPanel` sits just below the menu bar, centered under the notch. It draws a black `RoundedRectangle` with two strokes (a blurred glow and a sharp line) whose opacity is driven by a sine wave in a `TimelineView`. The animation pauses when nothing is active, so idle CPU use is about zero. Hovering is detected with a global `mouseMoved` monitor (no permissions needed), because the panel itself is click-through. The notch position comes from `NSScreen.safeAreaInsets` and `auxiliaryTopLeftArea` / `auxiliaryTopRightArea`.

**4. Hook installation.** `scripts/install-hooks.sh` copies `hook.sh` to `~/.claude/hooks/sessions-bar-hook.sh` (a stable path, so the app can move or update) and merges entries into `~/.claude/settings.json` with `jq`. It is idempotent, backs the file up to `settings.json.bak-sessions-bar`, and leaves your other hooks untouched. `remove` undoes exactly its own entries.

## Project layout

```
Sources/ClaudeSessionsBar/
  App/        entry point, app delegate
  Models/     Session, SessionState
  Services/   SessionStore (polls state files), HooksInstaller + HooksMonitor (install / detect), LaunchAtLogin
    Terminal/ TerminalProvider protocol + registry, ITermProvider
  Theme/      Palette (Claude colors, per-state tints)
  Support/    settings keys
  Views/      PopoverView, SessionRow, HooksBanner
    Settings/ settings rows: SettingsView, SettingRow, DurationStepper
    Clawd/    pixel bot: sprite drawing, animated view, menu-bar icon
    Island/   notch island: view, activity pill, notch outline, content, layout, hover model, window controller
scripts/      hook.sh, install-hooks.sh, build-app.sh, demo.sh
Resources/    AppIcon.icns
docs/         screenshots
justfile
```

## Adding another terminal

Sessions know nothing about iTerm; they only carry a `TerminalContext` (program, tty, a few env vars). To make rows of another terminal clickable, add a type conforming to `TerminalProvider` (`name`, `canFocus`, `focus`) in `Services/Terminal/` and list it in `TerminalFocus.providers`. If it needs an env var the hook doesn't capture yet, add it to the list in `scripts/hook.sh`.

## Limitations

- **Error coverage**: the red state comes from Claude Code's `StopFailure` hook (rate limit, billing, auth, API errors, 5xx/overloaded). The docs don't say whether running out of plan usage always fires it, so that case is unverified. An outage that makes the request hang without failing shows nothing.
- **Esc interrupt**: Claude fires no `Stop` hook when you press Esc, so that session reads "Working…" for up to 15 minutes, then flips to idle.
- **Display-only island**: it ignores clicks, so it can't focus the terminal.
- **Ad-hoc signed**: no developer certificate. If Gatekeeper complains on first launch, right-click → Open once.
- **Polling**: 0.5 s polling of a tiny folder is plenty. Swap in a `DispatchSource` if it ever shows up in a profile.
