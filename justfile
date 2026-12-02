# Run `just` to list recipes.
default:
    @just --list

# Debug build
build:
    swift build

# Build and run from the terminal (debug, no bundle: login item won't work)
run:
    swift run

# Build the .app, ad-hoc sign it and install to /Applications
app:
    scripts/build-app.sh

# Open the installed app
open:
    open /Applications/ClaudeSessionsBar.app

# Add the Claude Code hooks to ~/.claude/settings.json
hooks:
    scripts/install-hooks.sh install

# Remove them again
unhooks:
    scripts/install-hooks.sh remove

# Fake a session: just demo working | waiting | done | idle | end [name]
demo state name="demo":
    scripts/demo.sh {{state}} {{name}}

# Remove all fake sessions
demo-clean:
    rm -f ~/.claude/session-states/demo-*.json

clean:
    swift package clean
    rm -rf ClaudeSessionsBar.app
