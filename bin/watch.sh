#!/bin/bash
set -euo pipefail

AGENTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Watching for changes in $AGENTS_DIR..."
echo "Press Ctrl+C to stop"
echo ""

# Check for fswatch (macOS) or inotifywait (Linux)
if command -v fswatch &> /dev/null; then
    fswatch -o \
        "$AGENTS_DIR/skills" \
        "$AGENTS_DIR/rules" \
        "$AGENTS_DIR/instructions" \
        "$AGENTS_DIR/agents" \
        "$AGENTS_DIR/commands" | \
    while read -r; do
        echo ""
        echo "Change detected at $(date '+%H:%M:%S'), syncing..."
        "$AGENTS_DIR/bin/sync.sh" all
        echo "Done."
    done
elif command -v inotifywait &> /dev/null; then
    inotifywait -m -r -e modify,create,delete \
        "$AGENTS_DIR/skills" \
        "$AGENTS_DIR/rules" \
        "$AGENTS_DIR/instructions" \
        "$AGENTS_DIR/agents" \
        "$AGENTS_DIR/commands" | \
    while read -r; do
        echo ""
        echo "Change detected at $(date '+%H:%M:%S'), syncing..."
        "$AGENTS_DIR/bin/sync.sh" all
        echo "Done."
    done
else
    echo "Error: Install fswatch (macOS) or inotify-tools (Linux) for watch mode"
    echo ""
    echo "  macOS:  brew install fswatch"
    echo "  Linux:  apt install inotify-tools"
    exit 1
fi
