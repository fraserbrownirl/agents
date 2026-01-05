#!/bin/bash
set -euo pipefail

AGENTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Installing agents configuration from $AGENTS_DIR"
echo ""

# Create necessary directories
echo "Creating directories..."
mkdir -p "$HOME/.claude"/{skills,agents,commands,hooks}
mkdir -p "$HOME/.config/opencode"/{agent,skill}
mkdir -p "$HOME/.opencode/skill"
mkdir -p "$HOME/.codex/skills"

# Run full sync
echo ""
"$AGENTS_DIR/bin/sync.sh" all

# Add bin to PATH hint
echo ""
echo "====================================="
echo "Installation complete!"
echo ""
echo "To add the agents CLI to your PATH, add this to your shell config:"
echo ""
echo "  export PATH=\"\$PATH:$AGENTS_DIR/bin\""
echo ""
echo "Then you can run:"
echo "  sync.sh all              # Sync everything"
echo "  sync.sh rules /path/to   # Sync rules to a project"
echo "====================================="
