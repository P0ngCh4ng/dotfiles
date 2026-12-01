---
name: tdd-workflow
description: Use this skill when writing new features, fixing bugs, or refactoring code. Enforces test-driven development (RED → GREEN → REFACTOR) with 80%+ coverage including unit, integration, and E2E tests.
---

# TDD Workflow

Policy (80% coverage, unit + integration + E2E all required, RED→GREEN→REFACTOR) lives in
`~/.claude/rules/common/testing.md`. Slash command: `/tdd` (agent sequence: `~/.claude/rules/common/slash-command-automation.md`).
This skill only adds the practical details below.

## Loop

1. Write the user journey / acceptance criteria as test names (happy path, boundaries, invalid input, error/fallback paths).
2. Run the tests and confirm they FAIL for the expected reason (not an import/syntax error).
3. Minimal implementation → tests pass → refactor while green.
4. Run coverage with the project's own script (check `package.json` / `composer.json` / `pyproject.toml`; don't assume `npm run test:coverage` exists).

## Pitfalls to avoid

- Assert user-visible behavior / outputs, not internal state or private calls.
- E2E selectors: `getByRole`, `getByLabel`, `data-testid` — not CSS classes or DOM structure.
- No `page.waitForTimeout()` for waiting; use web-first assertions (`await expect(locator).toHaveCount(n)`), which auto-retry.
- Each test creates its own data; no ordering dependencies between tests.
- Mock only external boundaries (DB client, HTTP APIs, LLM/embedding APIs); keep unit tests deterministic (no real time, randomness, network).
- Never delete or `skip` a test just to make the suite green.

## Coverage threshold (Jest)

The key is `coverageThreshold` (singular):

```json
{ "jest": { "coverageThreshold": { "global": { "branches": 80, "functions": 80, "lines": 80, "statements": 80 } } } }
```

Vitest: `test.coverage.thresholds` in `vitest.config.*`.
