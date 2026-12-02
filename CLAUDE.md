# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

ClaudeNotch: a macOS 15+ menu-bar app (SwiftPM, Swift 6 toolchain, no Xcode project, no third-party deps) that shows every running Claude Code session's state, plus a "live activity" island under the notch.

## Commands

Uses [`just`](https://github.com/casey/just); `just` lists recipes.

- `just build` / `just run` - debug build / run (`swift build` / `swift run`). No `.app` bundle, so bundled resources (`hook.sh`, `install-hooks.sh`) and launch-at-login don't work.
- `just app` - `scripts/build-app.sh`: release build, hand-written `Info.plist`, ad-hoc sign, zip to `ClaudeNotch.zip`, kill the running app, install to `/Applications`.
- `just hooks` / `just unhooks` - install/remove hooks in `~/.claude/settings.json` from the terminal.
- `just demo <working|waiting|done|idle|error|end> [name]` - fake a session by piping JSON into `hook.sh`; `just demo-clean` removes them. This is the way to exercise the UI.

There are no tests and no linter.

## Architecture

The app and Claude Code communicate only through files in `~/.claude/session-states/<session_id>.json`:

1. **`scripts/hook.sh`** (POSIX sh + `jq`) is registered for Claude Code hook events with a state argument (`idle|working|waiting|error|resume|done|end`). It writes the state file atomically (`.tmp` + `mv`), merging with the previous file, and records the `claude` PID (walking up the process tree), its tty, `TERM_PROGRAM` and a list of terminal env vars. `resume` only flips `waiting` → `working`; some `Notification` types are ignored.
2. **`scripts/install-hooks.sh`** copies the hook to `~/.claude/hooks/claude-notch-hook.sh` and merges entries into `settings.json` with `jq` (idempotent, backup at `settings.json.bak-claude-notch`). Both scripts are bundled into the `.app` Resources and run from there by `HooksInstaller`.
3. **`SessionStore`** (singleton, `@MainActor`) polls the folder every 0.5 s, decodes `SessionFile` → `Session`, deletes files for dead PIDs / orphans / junk, demotes `working` older than 15 min to idle, sorts by `SessionState.priority`, and computes the `IslandDisplay` (pill vs outline, timings from `SettingsKey`).
4. **UI**: `ClaudeNotchApp` (`MenuBarExtra` → `PopoverView`) and `IslandWindowController` (click-through `NSPanel` under the notch, hover-to-collapse via global `mouseMoved` monitor) both observe `SessionStore.shared`.

Cross-cutting invariants:

- **The state file format is a contract** between `hook.sh` and `SessionFile` (`Models/Session.swift`). Change both together.
- **Hook events are listed twice**: in `install-hooks.sh` and in `HooksInstaller.requiredEvents` (used to detect installed/outdated/missing for `HooksBanner`). Keep in sync.
- `HooksInstaller.syncScript()` overwrites the installed hook with the bundled one on launch when they differ, so hook changes ship with app updates without reinstalling.
- `GitInfo` reads `.git` directly (no `git` process), including linked worktrees, to show repo name and branch.

## Project layout

```
Sources/ClaudeNotch/
  App/        entry point, app delegate
  Models/     Session, SessionState, GitInfo, TerminalContext, IslandDisplay
  Services/   SessionStore, HooksInstaller + HooksMonitor, LaunchAtLogin
    Terminal/ TerminalProvider protocol + registry, ITermProvider
  Theme/      Palette
  Support/    settings keys
  Views/      popover, rows, settings, pixel bot, notch island
scripts/      hook.sh, install-hooks.sh, build-app.sh, demo.sh
Resources/    AppIcon.icns, AppIcon.svg
docs/         screenshots, how-it-works diagram
```

## Adding another terminal

Add a type conforming to `TerminalProvider` (`name`, `canFocus`, `focus`) in `Services/Terminal/` and list it in `TerminalFocus.providers`. If it needs an env var the hook doesn't capture yet, add it to the list in `scripts/hook.sh`. Only iTerm2 is implemented (via AppleScript, hence `NSAppleEventsUsageDescription` in `build-app.sh`).

## Conventions

- Swift: 2-space indent.
- Mark deliberate simplifications with a `// ponytail:` comment naming the ceiling (see `SessionStore`).
- Known limitations (Esc interrupt fires no `Stop`, island is display-only, ad-hoc signed arm64 build) are in the README.
