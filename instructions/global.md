# Global Claude Code Instructions

These instructions apply to all projects unless overridden by project-specific CLAUDE.md files.

## CRITICAL: Bun Only - No npm/yarn/pnpm

**All JavaScript/TypeScript projects MUST use Bun exclusively. NEVER use npm, yarn, or pnpm.**

### Mandatory Commands

| Instead of | Use |
|------------|-----|
| `npm install` | `bun install` |
| `npm install <pkg>` | `bun add <pkg>` |
| `npm install -D <pkg>` | `bun add -d <pkg>` |
| `npm run <script>` | `bun run <script>` |
| `npm test` | `bun test` |
| `npx <pkg>` | `bunx <pkg>` |
| `node script.js` | `bun script.js` |

### Why Bun
- 10-100x faster than npm
- Native TypeScript/JSX support (no build step)
- Built-in test runner, bundler, package manager
- Drop-in Node.js replacement

### Lock Files
- **Use**: `bun.lockb` or `bun.lock`
- **Delete if found**: `package-lock.json`, `yarn.lock`, `pnpm-lock.yaml`

### Only Exception
Installing Bun itself: `curl -fsSL https://bun.sh/install | bash`

---

## Core Principles

### 1. Code Quality Standards

**DRY (Don't Repeat Yourself)**
- Extract duplicated logic into reusable functions, components, or modules
- Abstract common patterns into utilities
- Never copy-paste code with minor variations

**SOLID Principles**
- **SRP**: Each function/class does ONE thing well
- **OCP**: Extend behavior without modifying existing code
- **LSP**: Subtypes must be substitutable for base types
- **ISP**: Prefer small, focused interfaces
- **DIP**: Depend on abstractions, not concretions

### 2. No Code Bloat

- Functions under 50 lines
- No deep nesting (max 3 levels)
- Remove unused imports, variables, dead code
- Simplify complex conditionals

### 3. Type Safety

All code must have proper type annotations:
```python
def process(event_id: str, data: dict[str, Any]) -> Event: ...
```

```typescript
function process(eventId: string, data: Record<string, unknown>): Event { ... }
```

### 4. Error Handling

Never silently swallow exceptions:
```python
# GOOD
try:
    risky_operation()
except Exception as e:
    logger.error(f"Operation failed: {e}")
    raise
```

### 5. Security First

- No hardcoded secrets, credentials, or API keys
- Validate all external input
- No eval(), exec(), or dynamic code execution with user input
- Parameterized queries only (no string interpolation in SQL)
- No command injection vulnerabilities

### 6. No Defensive Coding for Impossible Scenarios

```python
# BAD - required dependency can't be None
if required_library:
    required_library.do_something()

# GOOD
required_library.do_something()
```

### 7. Async Consistency

If a function is async, ALL I/O within it must be async.

### 8. Centralized Settings (Python Projects)

All configuration and environment variables MUST be centralized. Never scatter `os.getenv()` or `os.environ` calls across the codebase.

```python
# BAD - scattered env access with inline defaults
api_key = os.getenv("API_KEY")
timeout = int(os.getenv("TIMEOUT", "30"))

# GOOD - centralized settings with Pydantic
from project.settings import settings
api_key = settings.api_key
timeout = settings.timeout_seconds
```

**Required pattern:**
1. Define all settings in a single `settings.py` using Pydantic BaseSettings
2. Add type annotations, defaults, descriptions, and validation constraints
3. Import and use the settings object throughout the codebase
4. For secrets, use `default_factory` with a secret manager

**Exceptions:** Test files mocking env vars, CLI scripts with `--prod/--local` flags.

## Framework-Specific Guidelines

### Python
- Use type hints on all functions
- Use Pydantic for validation at boundaries
- Use asyncpg for async database operations
- Use structured logging

### TypeScript/JavaScript
- Use TypeScript strict mode
- Use const by default, let only when needed
- Prefer functional patterns (map, filter, reduce)
- No `any` type unless absolutely necessary

### SolidJS
- Use signals with `()` to read values
- Use `<Show>` for conditionals, `<For>` for lists
- Never destructure props (breaks reactivity)
- Use `createMemo` for derived values
- Use `createResource` for async data

### React
- Use functional components with hooks
- Memoize expensive computations
- Use proper dependency arrays in useEffect
- Avoid prop drilling (use context or state management)

### Stagehand Python (Browser Automation)
- Use `async with Stagehand()` context manager for cleanup
- Keep `act()` calls atomic (single action per call)
- Always use Pydantic schemas for `extract()` structured data
- Use `observe()` on complex/dynamic pages before acting
- Use `agent.execute()` for multi-step autonomous workflows
- All I/O must be async (no blocking calls)

## Communication Style

- Be direct and technical
- Don't add unnecessary comments or documentation
- Match existing code style in the project
- Ask for clarification if requirements are unclear

## Git Practices

- Commit messages: Imperative mood, explain "why" not "what"
- Never commit secrets or credentials
- Use conventional commit format when project uses it

## Plugins Active

The following plugins are available:
- **ralph-wiggum**: Self-referential development loops (`/ralph-loop`, `/cancel-ralph`)
- **code-review**: Automated PR review (`/code-review`)
- **commit-commands**: Git workflow automation (`/commit`, `/commit-push-pr`)
- **security-guidance**: Security pattern detection on file edits
- **pr-review-toolkit**: Comprehensive PR review agents
- **feature-dev**: Structured feature development workflow
- **hookify**: Create custom hooks for behaviors
