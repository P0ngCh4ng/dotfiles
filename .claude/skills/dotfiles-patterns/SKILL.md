---
name: dotfiles-patterns
description: Commit conventions and Makefile caveats for the ~/dotfiles repository (zsh, Emacs, .claude, projects.yml, cage). Use when committing to or deploying ~/dotfiles.
---

# ~/dotfiles patterns

Repo structure, make targets, aliases, Emacs and cage are documented in `~/dotfiles/CLAUDE.md` (loaded automatically in that repo). Commit format: `~/.claude/rules/common/git-workflow.md`. This file adds only what those two don't cover.

## Commits (from the last 100 commits, 2026-12-01)

- 99 of the last 100 commits use Conventional Commits `type(scope): …`, mostly in Japanese or English.
- Frequent scopes: `emacs` (incl. `emacs/claude-code`), `claude`, `zsh`, `serena`, `gitignore`, `hooks`, `dashboard`, `cage`, `rules`.
- Typical co-changes: `.emacs.d/init.el` + `CLAUDE.md`; `projects.yml` → `make update-cage`.

## Makefile caveats (verified)

- `make update` runs `git pull origin master`, but the branch is `main`, so the target fails. Use `git pull` instead.
- `make clean` removes the symlinks **and `rm -rf` the repo itself**. Never run it casually.
- `make help` lists a `make test` target that does not exist.
- `make init` runs `etc/init/init.sh`, which runs `etc/init/osx/*.sh` on macOS only. `etc/init/linux/cargo.sh` is never invoked.
- `make deploy` symlinks every `.??*` entry (except `.DS_Store`, `.git`, `.gitmodules`, `.travis.yml`, `.claude-dotfiles`) into `$HOME`, then runs `update-cage`.
