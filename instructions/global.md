# Global Instructions

These instructions apply to all projects unless overridden by project-specific CLAUDE.md files.

## Tools

- **JavaScript/TypeScript**: Use `bun` exclusively (not npm/yarn/pnpm)
- **Python**: Use `uv` exclusively (not pip/poetry)

## Communication

- Be direct and technical
- Match existing code style
- Ask for clarification if requirements are unclear

## Git

- Commit messages: Imperative mood, explain "why" not "what"
- Never commit secrets or credentials

## Plugins

- **ralph-wiggum**: Self-referential dev loops (`/ralph-loop`, `/cancel-ralph`)
- **code-review**: Automated PR review (`/code-review`)
- **commit-commands**: Git workflow (`/commit`, `/commit-push-pr`)
- **security-guidance**: Security pattern detection on file edits
- **pr-review-toolkit**: Comprehensive PR review agents
- **feature-dev**: Structured feature development workflow
- **hookify**: Create custom hooks for behaviors
