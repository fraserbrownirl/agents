---
description: "Run security scan on codebase"
argument-hint: "[optional: specific path to scan]"
---

# Security Scan

Run comprehensive security checks on the codebase.

## Checks to Perform

### 1. Secret Detection
Look for hardcoded:
- API keys, tokens, passwords
- Connection strings with credentials
- Private keys or certificates
- AWS/GCP/Azure credentials

### 2. Injection Vulnerabilities
- SQL injection (string interpolation in queries)
- Command injection (os.system, exec, eval with user input)
- XSS (innerHTML, dangerouslySetInnerHTML with untrusted content)

### 3. Authentication/Authorization
- Missing auth checks on endpoints
- Weak password requirements
- Session management issues

### 4. Data Exposure
- Sensitive data in logs
- PII in error messages
- Debug mode enabled in production configs

### 5. Dependency Issues
- Known vulnerable dependencies (check package.json, requirements.txt)

## Output Format

```markdown
## Security Scan Results

### Critical Issues
- [file:line] Description of critical issue

### High Priority
- [file:line] Description

### Medium Priority
- [file:line] Description

### Recommendations
1. Specific remediation steps
```

## Tools to Use

If available, run:
```bash
# Python
bandit -r [path] 2>/dev/null || echo "bandit not installed"

# Check for secrets
grep -r "password\|secret\|api_key\|token" --include="*.py" --include="*.ts" --include="*.js" [path] | grep -v "test" | grep -v ".git"
```
