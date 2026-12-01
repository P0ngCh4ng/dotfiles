#!/usr/bin/env zsh
# db.zsh invocation forms. project defaults to $(basename $PWD); db defaults as noted.
db-list [project]
db-info [project] [db]                 # db omitted = all dbs
db-connect [project] [db=main]         # docker exec when container running, else host client
db-test-connection [project] [db=main] # runs SELECT 1
db-backup [project] [db=main]          # <backup dir>/<YYYYmmdd_HHMMSS>.sql.gz|.dump.gz, then rotation
db-restore [project] [db=main] [file]  # file = full path; omit it to pick from a list
                                       #   ('latest' works only at that prompt). Asks for 'yes'.
db-status [project]
db-start  [project] [db]               # db omitted = all dbs with a container
db-stop   [project] [db]
db-set-password [project] [db=main]    # hidden input, exports for the current shell only
pj-info <project>; check-ports; port-scan   # defined in ~/dotfiles/.zshrc
