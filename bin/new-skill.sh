#!/bin/bash
set -euo pipefail

AGENTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

name="${1:?Usage: new-skill.sh <skill-name>}"

# Validate name
if [[ ! "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
    echo "Error: Skill name must be lowercase alphanumeric with hyphens"
    echo "Example: my-skill-name"
    exit 1
fi

skill_dir="$AGENTS_DIR/skills/$name"

if [[ -d "$skill_dir" ]]; then
    echo "Error: Skill '$name' already exists"
    exit 1
fi

mkdir -p "$skill_dir"

cat > "$skill_dir/SKILL.md" << EOF
---
name: $name
description: Brief description of what this skill does and when to use it.
version: 1.0.0
---

# ${name//-/ }

## Overview

[Description of the skill]

## When to Use

[Conditions that trigger this skill]

## Instructions

[Step-by-step guidance]

## Examples

[Usage examples]
EOF

echo "Created skill: $skill_dir/SKILL.md"
echo ""
echo "Edit the file, then run: sync.sh skills"
