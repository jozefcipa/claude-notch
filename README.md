<p align="center"><img src="Resources/AppIcon.svg" width="128" alt="ClaudeNotch icon"></p>
<h1 align="center">ClaudeNotch</h1>

A macOS menu-bar app that shows every running [Claude Code](https://claude.com/claude-code) session and what it is doing: **Working…**, **Waiting for input**, **Done**, **Error** or **Idle**. While anything is active, a small "live activity" island grows out of the notch with a pulsing border, so you can tell at a glance when Claude needs you, even with the terminal buried under other windows.

| Working | Waiting for input | Done | Error |
|:--:|:--:|:--:|:--:|
| ![Working](docs/island-working.png) | ![Waiting](docs/island-waiting.png) | ![Done](docs/island-done.png) | ![Error](docs/island-error.png) |
| outline only, slow orange pulse, for as long as Claude works | activity pill with a fast amber pulse | activity pill with a steady green glow |

The menu-bar popover lists every session, most urgent first:

<img src="docs/popover.png" width="340" alt="Menu-bar popover with four sessions">

## Features

- **Session list**: project, last prompt (or permission message), status, time since last update. Right-click a row → *Remove*.
- **Notch island**: a pulsing outline while working; a full pill (most urgent session plus `+N`) for 5 s on waiting, error or done. Hover to collapse it. Durations are configurable.
- **Jump to terminal**: click a row to focus its iTerm2 window, tab and pane. Other terminals are listed but not clickable.
- **Pixel bot** in the popover and menu-bar icon, with a count of active sessions.
- **Settings**: launch at login, island timings, hook install / update / remove. A banner appears if the hooks are missing or outdated.
- **Self-cleaning**: state files are deleted when a session ends or its `claude` process dies.

## Install

**Prebuilt (Apple Silicon):** download `ClaudeNotch.zip` from [Releases](../../releases), unzip, move `ClaudeNotch.app` to `/Applications`. The app is ad-hoc signed, not notarized, so macOS blocks the first launch: open **System Settings → Privacy & Security → Open Anyway**, or run `xattr -dr com.apple.quarantine /Applications/ClaudeNotch.app`.

**From source.** Requires macOS 15+, Swift 6 toolchain (Xcode or Command Line Tools), `jq` (ships with macOS 15+) and [`just`](https://github.com/casey/just).

```sh
just app     # build, ad-hoc sign and copy to /Applications
just open    # launch; click the menu-bar icon → Settings → Install hooks
```

Then start a new `claude` session (running ones show up on their next prompt). For **Launch at login**, use the `/Applications` copy, not `just run`.

`just` lists every recipe:

| Recipe | What it does |
|---|---|
| `just app` | build the `.app` and install it to `/Applications` |
| `just open` | open the installed app |
| `just run` / `just build` | run / build the debug binary (no bundle, so no login item) |
| `just hooks` / `just unhooks` | add / remove the hooks from the terminal |
| `just demo working` | fake a session: `working`, `waiting`, `done`, `idle`, `end` |
| `just demo-clean` | delete all fake sessions |
| `just clean` | remove build output |

## How it works

<img src="docs/how-it-works.svg" alt="Claude Code sends hook events to hook.sh, which writes a state file per session; SessionStore polls them and drives the popover and notch island">

`hook.sh` is registered for these Claude Code events and maps each to a state:

| Hook event | State |
|---|---|
| `SessionStart` | idle |
| `UserPromptSubmit` | working (also stores your prompt) |
| `Notification` (permission prompts) | waiting for input |
| `PreToolUse` for `AskUserQuestion` / `ExitPlanMode` | waiting for input |
| `PostToolUse` | working again, if the session was waiting |
| `Stop` | done |
| `StopFailure` | error (shows Claude's API error text) |
| `SessionEnd` | session removed |

It writes the state file atomically and finds the `claude` PID by walking up the process tree. `SessionStore` polls the folder, drops dead PIDs and sorts sessions (waiting → working → done → idle). The island is a click-through `NSPanel` under the notch; hover is detected with a global `mouseMoved` monitor.

`scripts/install-hooks.sh` copies the hook to `~/.claude/hooks/claude-notch-hook.sh` and merges entries into `~/.claude/settings.json` with `jq`. It is idempotent, backs up the file to `settings.json.bak-claude-notch`, and leaves your other hooks alone.

## Project layout

```
Sources/ClaudeNotch/
  App/        entry point, app delegate
  Models/     Session, SessionState
  Services/   SessionStore, HooksInstaller + HooksMonitor, LaunchAtLogin
    Terminal/ TerminalProvider protocol + registry, ITermProvider
  Theme/      Palette
  Support/    settings keys
  Views/      popover, rows, settings, pixel bot, notch island
scripts/      hook.sh, install-hooks.sh, build-app.sh, demo.sh
Resources/    AppIcon.icns
docs/         screenshots
justfile
```

## Adding another terminal

Add a type conforming to `TerminalProvider` (`name`, `canFocus`, `focus`) in `Services/Terminal/` and list it in `TerminalFocus.providers`. If it needs an env var the hook doesn't capture yet, add it to the list in `scripts/hook.sh`.

## Limitations

- **Errors**: the red state comes from the `StopFailure` hook; whether running out of plan usage fires it is unverified, and a hanging request shows nothing.
- **Esc interrupt**: Claude fires no `Stop` hook, so the session reads "Working…" for up to 15 minutes, then idle.
- **Display-only island**: it ignores clicks.
- **Not notarized**: the release build is ad-hoc signed and arm64 only, so first launch needs the Gatekeeper step above.
