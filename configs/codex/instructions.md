# Global Codex Instructions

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

## Package Management

```bash
# Installing packages
bun add <package>              # Add a dependency
bun add -d <package>           # Add a dev dependency
bun remove <package>           # Remove a dependency
bun update                     # Update dependencies

# Running scripts
bun run dev                    # Run dev script
bun run build                  # Run build script
bun <file.ts>                  # Run TypeScript directly

# Executing packages
bunx <package>                 # Execute a package (like npx)
bunx playwright test           # Run playwright
bunx tsc --noEmit              # Type check
```

## Docker with Bun

```dockerfile
FROM oven/bun:1 AS base
WORKDIR /app
COPY package.json bun.lockb ./
RUN bun install --frozen-lockfile
COPY . .
RUN bun run build
CMD ["bun", "run", "start"]
```

## CI/CD with Bun

```yaml
- uses: oven-sh/setup-bun@v1
  with:
    bun-version: latest
- run: bun install
- run: bun test
- run: bun run build
```
