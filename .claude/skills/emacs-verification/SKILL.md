---
name: emacs-verification
description: Copy-paste shell and elisp commands for verifying ~/.emacs.d/init.el and ~/.emacs.d/elisp/*.el changes (syntax/paren check, byte-compile, startup test, GUI keybinding test, verification-helpers.el). Use with /verify-emacs, the emacs-verifier agent, or after editing Emacs config.
---

# Emacs verification commands

What batch mode can or cannot prove, and when GUI testing is required: `~/.claude/rules/dotfiles/verification-strategy.md` and `~/.claude/rules/dotfiles/emacs-environment.md`. This file holds only the commands.

Environment (verified 2026-12-01): GNU Emacs 30.2 at `/Applications/Emacs.app/Contents/MacOS/Emacs`. **`emacs` is not in PATH**, so always use the full path. `~/.emacs.d` → `~/dotfiles/.emacs.d`. `init.el` sets `load-prefer-newer t`. `init.elc` and `elisp/*.elc` are gitignored.

```bash
E=/Applications/Emacs.app/Contents/MacOS/Emacs
cp ~/.emacs.d/init.el ~/.emacs.d/init.el.backup.$(date +%Y%m%d_%H%M%S)   # backup first

# 1. Paren/read syntax without loading (no side effects)
$E --batch -Q -l ~/.emacs.d/elisp/verification-helpers.el \
  --eval '(princ (if (verification-helpers-syntax-check-file (expand-file-name "~/.emacs.d/init.el")) "OK\n" "NG\n"))'

# 2. Load init.el in batch. Ignore "Cannot load" for :after/:defer packages.
$E --batch -l ~/.emacs.d/init.el 2>&1 | grep -iE 'error|warning' | grep -v 'Cannot load'

# 3. Byte-compile, then remove the .elc so a stale one never shadows the source
$E --batch --eval '(byte-compile-file (expand-file-name "~/.emacs.d/elisp/FILE.el"))' 2>&1 | grep -iE 'error|warning'
rm -f ~/.emacs.d/init.elc ~/.emacs.d/elisp/*.elc

# 4. Real (GUI) startup that exits after 3s
$E --eval '(run-with-timer 3 nil #'"'"'kill-emacs)'
```

Script pitfalls: after `cmd | tee log`, `$?` is tee's exit status (use `${PIPESTATUS[0]}` in bash or `$pipestatus[1]` in zsh). `set -e` aborts at the first failing check, so the remaining checks never run.

## verification-helpers.el (`~/.emacs.d/elisp/`)

`verification-helpers-syntax-check-file FILE`, `-test-load-file FILE` → `(ok . err)`, `-check-all` (a plist of `:undefined-functions`, `:undefined-variables`, `:obsolete-functions` and `:package-status` scanned from `*Messages*`), `-find-unbalanced-parens`, `-dump-messages`.

## GUI check (run with `M-:` in the running Emacs.app)

```elisp
(list (featurep 'PKG) (fboundp 'FUNC) (key-binding (kbd "KEY")))
;; e.g. (list (featurep 'claude-code-projects) (fboundp 'claude-code-select-project) (key-binding (kbd "C-c C-p")))
```

If the result contains nil, check the `*Messages*` buffer, then run `M-x require RET PKG`.
