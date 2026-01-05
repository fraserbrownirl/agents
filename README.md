# Unified Agent Configuration

Single source of truth for AI coding assistant configurations across Claude Code, OpenCode, Codex, and Cursor.

## Structure

```
agents/
├── skills/                    # Reusable skills (folder/<name>/SKILL.md)
│   ├── ask-questions-if-underspecified/
│   ├── bun/
│   ├── supabase-operations/
│   └── ...
│
├── rules/                     # Always-on coding rules (.mdc format)
│   ├── dry-solid-principles.mdc
│   ├── no-sql-injection.mdc
│   └── ...
│
├── agents/                    # Custom agent definitions
│   ├── design-reviewer.md
│   ├── security-auditor.md
│   └── ...
│
├── commands/                  # Slash commands
│   ├── code-review.md
│   ├── commit.md
│   └── ...
│
├── hooks/                     # Event-based triggers
│
├── instructions/              # Global instructions
│   └── global.md              # -> CLAUDE.md, AGENTS.md, instructions.md
│
├── mcp/                       # MCP server configurations
│   └── servers.json
│
├── configs/                   # Tool-specific configs (reference)
│   ├── claude/
│   ├── opencode/
│   └── codex/
│
└── bin/                       # Sync scripts
    ├── install.sh             # One-time setup
    ├── sync.sh                # Manual sync
    ├── watch.sh               # Auto-sync on changes
    └── new-skill.sh           # Create new skill template
```

## Quick Start

```bash
# Install (creates symlinks to all tools)
./bin/install.sh

# Add to PATH (optional, add to ~/.zshrc or ~/.bashrc)
export PATH="$PATH:$HOME/Projects/git/agents/bin"

# Sync after making changes
sync.sh all

# Sync rules to a specific project
sync.sh rules /path/to/project

# Watch for changes and auto-sync
watch.sh
```

## How It Works

### Skills

Skills are stored in `skills/<name>/SKILL.md` with YAML frontmatter:

```markdown
---
name: my-skill
description: When to use this skill (triggers auto-loading)
version: 1.0.0
---

# Skill Content
...
```

**Sync behavior:**
- **Claude**: Strips frontmatter, creates flat `~/.claude/skills/<name>.md`
- **OpenCode**: Symlinks to `~/.opencode/skill/<name>/SKILL.md`
- **Codex**: Symlinks to `~/.codex/skills/<name>/SKILL.md`

### Rules

Rules are `.mdc` files with frontmatter (Cursor format):

```markdown
---
alwaysApply: true
---

# Rule Content
...
```

Rules are synced to project `.cursor/rules/` directories via `sync.sh rules /path`.

### Instructions

`instructions/global.md` is symlinked to:
- `~/.claude/CLAUDE.md`
- `~/.config/opencode/AGENTS.md`
- `~/.codex/instructions.md`

### Agents

Agent definitions are symlinked to:
- `~/.claude/agents/`
- `~/.config/opencode/agent/`

### Commands

Commands are symlinked to `~/.claude/commands/`.

## Creating New Content

```bash
# Create a new skill
./bin/new-skill.sh my-new-skill

# Create a new rule
cat > rules/my-rule.mdc << 'EOF'
---
alwaysApply: true
---

# My Rule
...
EOF

# Sync to all tools
./bin/sync.sh all
```

## Tool Compatibility Matrix

| Content | Claude | OpenCode | Codex | Cursor |
|---------|--------|----------|-------|--------|
| Skills | ✅ (flat, no frontmatter) | ✅ (folder) | ✅ (folder) | ❌ |
| Rules | ❌ (use hooks) | ✅ (via instructions[]) | ❌ | ✅ (.mdc) |
| Agents | ✅ | ✅ | ❌ | ❌ |
| Commands | ✅ | ❌ | ❌ | ❌ |
| Instructions | ✅ CLAUDE.md | ✅ AGENTS.md | ✅ instructions.md | ❌ |

## File Locations After Sync

```
~/.claude/
├── CLAUDE.md -> ~/Projects/git/agents/instructions/global.md
├── skills/*.md (copied, frontmatter stripped)
├── agents/*.md -> ~/Projects/git/agents/agents/*.md
└── commands/*.md -> ~/Projects/git/agents/commands/*.md

~/.config/opencode/
├── AGENTS.md -> ~/Projects/git/agents/instructions/global.md
└── agent/*.md -> ~/Projects/git/agents/agents/*.md

~/.opencode/skill/
└── <name>/SKILL.md -> ~/Projects/git/agents/skills/<name>/SKILL.md

~/.codex/
├── instructions.md -> ~/Projects/git/agents/instructions/global.md
└── skills/<name>/SKILL.md -> ~/Projects/git/agents/skills/<name>/SKILL.md

/path/to/project/.cursor/rules/
└── *.mdc -> ~/Projects/git/agents/rules/*.mdc
```
