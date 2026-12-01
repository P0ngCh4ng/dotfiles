---
name: multi-agent-orchestration
description: How to coordinate multiple subagents (planner, code-reviewer, doc-updater, etc.) with the Agent tool — parallel vs sequential vs fix-and-re-review loops, writing self-contained briefs, and synthesizing results. Use when a task or slash command calls for launching more than one agent.
---

# Multi-Agent Orchestration

- **Which agents each slash command launches, and when**: `~/.claude/rules/common/slash-command-automation.md` (single source of truth).
- **When to auto-launch / not launch, parallel conditions**: `~/.claude/rules/common/agent-automation.md`.
- **Available agents**: `~/.claude/agents/*.md` (`name:` in frontmatter is the `subagent_type`; e.g. `planer.md` defines `planner`). Files without `.md` are not loaded.

## Mechanics (Claude Code Agent tool)

- Call shape: `Agent({ subagent_type: "planner", description: "3-5 words", prompt: "..." })`.
- **Parallel** = several Agent calls in the *same* message. **Sequential** = wait for the result, then pass it into the next prompt.
- A subagent sees only its prompt (not the conversation), so the brief must include goal, relevant file paths, constraints, what's already ruled out, and the expected output format (e.g. "severity · file:line · issue · fix").
- A subagent returns one final report; it cannot hold a back-and-forth conversation with the user. User Q&A (interviews, confirmations) happens in the main session.
- The report is not shown to the user — relay a synthesis.

## Patterns

| Pattern | Use when | Example |
|---|---|---|
| Parallel | Independent perspectives on the same input | `planner` ∥ `code-reviewer` for `/plan` |
| Sequential | Next step needs previous output | `planner` → implement → `code-reviewer` for `/tdd` |
| Fix loop | Iterate until clean, with a cap | `code-reviewer` → fix → re-review (max 3, see `issue-review-flow`); `emacs-verifier` |

## Synthesis

Merge results into one answer: dedupe, resolve conflicts explicitly (say which agent's view you took and why), order by severity, and turn into concrete next actions. Don't paste raw reports.

## Anti-patterns

- Launching sequentially when nothing depends on the previous result.
- Launching a reviewer in parallel with the step whose output it needs.
- Spawning agents for simple questions or lookups you can do with a few tool calls.
- Vague briefs ("review this") — the agent has no context.
