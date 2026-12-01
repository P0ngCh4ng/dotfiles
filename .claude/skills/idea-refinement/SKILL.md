---
name: idea-refinement
description: Detects vague or underspecified ideas ("〜を作りたい", "I'm thinking about...", "What if we...", "add notifications") and refines them through Socratic questioning into concrete requirements before planning. Use when a request lacks a problem statement, users, success criteria, constraints, or scope.
---

# Idea Refinement

Trigger: the request is missing several of — problem (why), users (who), success criteria, constraints, scope (in/out).
Don't trigger for clear, well-scoped requests or simple questions. Manual entry point: `/interview`.

## How

Subagents can't converse with the user, so run the interview **in the main session**. Use the agent files only as question guides:

1. **Route (2-3 questions)** — per `~/.claude/agents/interviewer.md`: can the user state *what* and *for whom*?
   - No → WHAT interview: questions from `~/.claude/agents/requirements-interviewer.md` (problem, users, goals, success criteria, scope).
   - Yes, but steps are unclear → HOW interview: `~/.claude/agents/implementation-bridge.md` (steps, dependencies, gaps). This one may be launched as a subagent with the gathered answers to propose a structure.
2. Ask **one question at a time** (or use AskUserQuestion for multiple-choice). Don't guess, don't add features the user didn't mention, don't jump to implementation during a WHAT interview.
3. Summarize: problem, users, requirements (must/should), success criteria, constraints, out of scope, open questions. Ask the user to confirm.
4. Next step: `/plan`.
