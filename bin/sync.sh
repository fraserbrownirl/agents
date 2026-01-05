#!/bin/bash
set -euo pipefail

AGENTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLAUDE_DIR="$HOME/.claude"
OPENCODE_DIR="$HOME/.config/opencode"
OPENCODE_SKILL_DIR="$HOME/.opencode/skill"
CODEX_DIR="$HOME/.codex"

echo "Syncing from $AGENTS_DIR..."

# Sync skills
sync_skills() {
    echo "Syncing skills..."
    
    for skill_dir in "$AGENTS_DIR/skills"/*/; do
        name=$(basename "$skill_dir")
        source="$skill_dir/SKILL.md"
        
        if [[ ! -f "$source" ]]; then
            echo "  Skipping $name: no SKILL.md"
            continue
        fi
        
        echo "  $name"
        
        # Claude: flat file, strip frontmatter
        mkdir -p "$CLAUDE_DIR/skills"
        sed '/^---$/,/^---$/d' "$source" > "$CLAUDE_DIR/skills/$name.md"
        
        # OpenCode: folder structure, symlink
        mkdir -p "$OPENCODE_SKILL_DIR/$name"
        ln -sf "$source" "$OPENCODE_SKILL_DIR/$name/SKILL.md"
        
        # Codex: folder structure, symlink
        mkdir -p "$CODEX_DIR/skills/$name"
        ln -sf "$source" "$CODEX_DIR/skills/$name/SKILL.md"
    done
}

# Sync instructions
sync_instructions() {
    echo "Syncing instructions..."
    
    if [[ -f "$AGENTS_DIR/instructions/global.md" ]]; then
        ln -sf "$AGENTS_DIR/instructions/global.md" "$CLAUDE_DIR/CLAUDE.md"
        ln -sf "$AGENTS_DIR/instructions/global.md" "$CODEX_DIR/instructions.md"
        mkdir -p "$OPENCODE_DIR"
        ln -sf "$AGENTS_DIR/instructions/global.md" "$OPENCODE_DIR/AGENTS.md"
        echo "  global.md -> all tools"
    fi
}

# Sync agents
sync_agents() {
    echo "Syncing agents..."
    
    mkdir -p "$CLAUDE_DIR/agents"
    mkdir -p "$OPENCODE_DIR/agent"
    
    for agent in "$AGENTS_DIR/agents"/*.md; do
        [[ -f "$agent" ]] || continue
        name=$(basename "$agent")
        echo "  $name"
        ln -sf "$agent" "$CLAUDE_DIR/agents/$name"
        ln -sf "$agent" "$OPENCODE_DIR/agent/$name"
    done
}

# Sync commands
sync_commands() {
    echo "Syncing commands..."
    
    mkdir -p "$CLAUDE_DIR/commands"
    
    for cmd in "$AGENTS_DIR/commands"/*.md; do
        [[ -f "$cmd" ]] || continue
        name=$(basename "$cmd")
        echo "  $name"
        ln -sf "$cmd" "$CLAUDE_DIR/commands/$name"
    done
}

# Sync rules to a project
sync_rules_to_project() {
    local project_dir="${1:-.}"
    
    if [[ ! -d "$project_dir" ]]; then
        echo "Error: $project_dir not found"
        return 1
    fi
    
    echo "Syncing rules to $project_dir..."
    
    mkdir -p "$project_dir/.cursor/rules"
    
    for rule in "$AGENTS_DIR/rules"/*.mdc; do
        [[ -f "$rule" ]] || continue
        name=$(basename "$rule")
        echo "  $name"
        ln -sf "$rule" "$project_dir/.cursor/rules/$name"
    done
}

# Main
case "${1:-all}" in
    skills)
        sync_skills
        ;;
    instructions)
        sync_instructions
        ;;
    agents)
        sync_agents
        ;;
    commands)
        sync_commands
        ;;
    rules)
        sync_rules_to_project "${2:-.}"
        ;;
    all)
        sync_skills
        sync_instructions
        sync_agents
        sync_commands
        echo ""
        echo "Done! Rules must be synced per-project: ./bin/sync.sh rules /path/to/project"
        ;;
    *)
        echo "Usage: sync.sh [skills|instructions|agents|commands|rules|all]"
        echo ""
        echo "  skills       Sync skills to Claude, OpenCode, Codex"
        echo "  instructions Sync global instructions"
        echo "  agents       Sync agent definitions"
        echo "  commands     Sync slash commands"
        echo "  rules <dir>  Sync rules to a project's .cursor/rules/"
        echo "  all          Sync everything (except project rules)"
        ;;
esac
