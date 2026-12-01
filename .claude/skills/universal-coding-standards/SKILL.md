---
name: universal-coding-standards
description: Language-agnostic coding standards for any project (naming, structure, error handling, logging, security, comments, code review). Use when writing, refactoring, or reviewing code in any language.
---

# Universal Coding Standards

Baseline rules (immutability, file/function size limits, nesting depth, error handling, input validation,
quality checklist) live in `~/.claude/rules/common/coding-style.md`. Bug patterns: `~/.claude/rules/common/bug-prevention.md`.
Testing: `~/.claude/rules/common/testing.md`. This skill adds only what those don't cover:

- **Project conventions win**: match the existing naming case, layout, and error style of the codebase before applying personal preference; improve incrementally.
- **Naming**: functions = verbs (`loadUser`), booleans = predicates (`isActive`, `hasPermission`), avoid vague names (`data`, `tmp`, `Manager`, `Util`) and non-standard abbreviations.
- **Constants**: no magic numbers/strings; name them with units (`DEBOUNCE_DELAY_MS`).
- **Errors**: when catching, either handle fully, wrap with context and rethrow, or fall back explicitly — never swallow.
- **Logging**: structured where possible; never log secrets, tokens, passwords, or personal data.
- **Security**: no secrets in version control; parameterize queries/commands; be careful with paths and deserializing untrusted data.
- **Comments** explain *why*, not *what*. Mark deprecations with the replacement.
- **Optimize on evidence**, not speculation; but watch algorithmic complexity on large inputs.
- **Refactor** in small, test-covered steps; remove dead code when found.
