#!/usr/bin/env zsh
# Password env vars for db.zsh: <PROJECT>_DB_<DB>_PASSWORD (uppercase; use '_' for '-')
#   sokko/main -> SOKKO_DB_MAIN_PASSWORD
# NOTE: _get_db_password currently fails in zsh (bug 1 in ../SKILL.md), so these are not read yet.

# Persistent: ~/.zshenv (then chmod 600 ~/.zshenv)
# export MYAPP_DB_MAIN_PASSWORD='...'

# From a password manager instead of plain text (1Password CLI example):
# export MYAPP_DB_MAIN_PASSWORD="$(op read 'op://Dev/myapp-db/password')"

# Session only, hidden input:
# db-set-password myapp main
