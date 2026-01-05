---
description: "Audit a folder for missing test coverage"
argument-hint: "[folder path e.g., apps/frontend or src/services]"
---

# Test Coverage Audit

Perform a comprehensive audit of the specified folder for missing test coverage.

## Step 1: Identify Target

Parse the argument as the target folder path.

## Step 2: Discover Existing Tests

Find what tests already exist:
```bash
ls tests/test_*.py 2>/dev/null || ls **/*.test.ts 2>/dev/null
```

## Step 3: Find Untested Code

### Look For:
- Public functions (not `_private` or `__dunder__`)
- Public methods in classes
- Functions with business logic (if/else, loops, calculations)
- Functions that could fail (network, file, database operations)
- Error handling paths (try/except blocks)
- Edge cases (empty input, None values, boundaries)

### Skip:
- Private methods - test via public interface
- Simple getters/setters with no logic
- Configuration/constants files
- Type definitions / dataclasses with no methods
- Framework boilerplate

## Step 4: Prioritize

| Priority | Criteria |
|----------|----------|
| Critical | Core business logic, data transformations, security-related |
| High | Service layer, repository methods, external integrations |
| Medium | Helper functions, utility methods, validation |
| Low | Simple wrappers, logging utilities |

## Step 5: Report

```markdown
# Test Coverage Audit: [Module Name]

## Summary
- Files Audited: X
- Functions/Methods Found: Y
- Currently Tested: Z
- Coverage Gap: N items

## Critical Priority
- [ ] `file.py::function_name` - [why it needs tests]

## High Priority
- [ ] `file.py::ClassName.method` - [why it needs tests]

## Already Tested
- `file.py::function` - covered by test_file.py

## Out of Scope
- Private methods, dataclasses, etc.
```
