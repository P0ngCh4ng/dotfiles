---
name: db-management
description: Implementation notes and verified known bugs for the db-* zsh functions in ~/dotfiles/db.zsh (db-list, db-info, db-connect, db-backup, db-restore, db-status, db-start, db-stop, db-set-password, db-test-connection) and their projects.yml parser. Use when modifying or debugging db.zsh, pj-info/check-ports, or the databases section of projects.yml.
---

# db.zsh implementation notes

Commands, password env-var convention, security rules, schema and troubleshooting: `~/.claude/rules/dotfiles/database-management.md`. This skill covers only how `db.zsh` actually behaves.

## Layout

- `~/dotfiles/db.zsh` (~1250 lines) is sourced from `.zshrc`. `PROJECTS_FILE` (`~/dotfiles/projects.yml`) is defined in `.zshrc` next to `port-scan`, `check-ports`, `pj-info`, `pj-dashboard`, so `db.zsh` does not work when sourced alone.
- Arguments: project defaults to `$(basename $PWD)`. The db defaults to `main` (`db-connect`, `db-backup`, `db-restore`, `db-test-connection`, `db-set-password`). With no db, `db-info`, `db-start` and `db-stop` act on every db.
- Parsing: each function has its own copy of a line-by-line zsh `=~` state machine (`in_project` → `databases:` → `- name:` resets the per-db vars). It does not use yq. A fix to the parser must be applied to every copy.
- Helpers: `_get_db_password`, `_get_default_db_port` (mysql 3306 / postgresql 5432 / redis 6379 / mongodb 27017), `_is_container_running` (`docker ps`), `_start_container` (`docker-compose -f … up -d`, or `docker start`), `_stop_container`, `_cleanup_old_backups`, `_print_db_info`, `_print_db_detailed`, `_print_container_status`.
- Only mysql and postgresql are implemented. Redis, mongodb and sqlite get an "unsupported" error.
- Backup: `${backup.path:-~/dotfiles/etc/db/backup/<project>/<db>}/<YYYYmmdd_HHMMSS>.sql.gz` (mysql) or `.dump.gz` (pg_dump plain SQL). Rotation runs `find -mtime +retention_days` (default 7) and deletes every old file in that directory. `backup.enabled` is parsed but never checked. The files keep the default umask (no chmod).

## Known bugs (verified 2026-12-01, zsh 5.9)

| # | Bug | Effect | Fix |
|---|---|---|---|
| 1 | `${project^^}` is bash syntax. zsh reports `bad substitution` (in `_get_db_password`, `_print_db_detailed`, `db-set-password`) | No function ever reads the password env var. `db-set-password` and `db-info` abort. | `${(U)project//-/_}` (also maps `-` to `_`, as `db-set-password` attempts to) |
| 2 | The "next project" regex `^[[:space:]]*[a-zA-Z0-9_-]+:$` also matches the nested `docker:` and `backup:` lines | Parsing stops there, so `container`, `compose_file` and `backup.*` are ignored. `db-status sokko` reports "No Docker containers configured". `db-start` and `db-stop` do nothing, and backups use the defaults over a host connection. | Match project keys only at 2-space indent (as `check-ports` does: `^\ \ ([a-zA-Z0-9_-]+):$`) |
| 3 | `db-restore p db <arg>` uses `<arg>` as a literal path | `latest` (and a bare filename) fails with "Backup file not found". `latest` works only at the interactive prompt (3rd arg omitted). | Resolve `latest` and relative names against the backup dir |
| 4 | MySQL inside a container passes `-p"$password"` (backup, restore, test-connection) | The password shows in `ps`. `db-connect` correctly uses `-e MYSQL_PWD`. | Use `docker exec -e MYSQL_PWD=…` everywhere |
| 5 | `pj-info` never prints `Ports:` or `Tech:` (observed for sokko, pon, desq) | Use `check-ports` or read projects.yml | Fix the `ports:`/`tech:` regex in `.zshrc` |

The `docker` CLI is currently not in PATH (`docker-compose` is at `/usr/local/bin`), so `_is_container_running` is always false in this environment.

When changing these functions, run the read-only ones (`pj-info`, `db-list`, `db-status`, `db-info`) against the real projects.yml. Never test `db-restore` or `db-stop` on real data.
