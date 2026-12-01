---
name: auto-architecture-documentation
description: How the auto-documentation hooks behave (.claude/architecture/, .claude/database/ docs; check-project-docs.js, track-doc-updates.js) and which commands generate the docs. Use when docs are missing or stale, or when /update-architecture, /update-database or doc-updater is involved.
---

# Auto architecture documentation

The policy (doc structure, when to propose updates, generation steps, quality bar) lives in `~/.claude/rules/common/auto-documentation.md`. Generation is done by `/update-architecture` and `/update-database` (`~/.claude/commands/`), which launch the `doc-updater` agent. This file records only what the hooks actually do (verified 2026-12-01 in `~/.claude/settings.json` and `~/.claude/hooks/scripts/`).

| Hook | Script | Behavior |
|---|---|---|
| SessionStart | `check-project-docs.js` | Runs only in a git repo that has `.claude/`. Missing `.claude/architecture/overview.md` or `.claude/database/schema.md` → suggests the matching command. If either file is older than 30 days → stale warning. |
| PostToolUse `Edit\|Write` | `track-doc-updates.js` | Counts edits in `.claude/context/mod-tracker.json` (resets after 1 h idle). At 5 or more edits it suggests `/update-architecture`. A path containing `migration`, `schema.prisma`, `schema.sql`, `/models/` or `/database/` suggests `/update-database`. |

There is no SessionEnd doc hook. `/update-docs` and `/document`, which the rule mentions, do not exist in `~/.claude/commands/`.
