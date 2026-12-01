---
name: git-history-analysis
description: Git履歴（コミット規約・頻繁に変更されるファイル・同時変更パターン）を分析してプロジェクトの開発パターンを抽出し、SKILL.md や CLAUDE.md にまとめる方法。新規プロジェクト参加時、暗黙知の文書化、/skill-create 実行時に使う。
---

# Git履歴分析 → パターン抽出

コマンド版は `/skill-create`（`~/.claude/commands/skill-create.md`）。ここは正しいデータ収集コマンドと観点だけ。

## データ収集（独立なので Bash を同一メッセージで並列に呼ぶ。`&`/`wait` は出力が混ざるので使わない）

```bash
# コミット件名・日付
git log -n 200 --pretty=format:'%h|%ad|%s' --date=short
# 変更頻度 Top20（--pretty=format: でハッシュ行を出さない。grep -v '^[a-f0-9]' はファイル名まで消すので使わない）
git log -n 200 --name-only --pretty=format: | grep -v '^$' | sort | uniq -c | sort -rn | head -20
# コミット type の分布（Conventional Commits）
git log -n 200 --pretty=format:'%s' | sed -E 's/^([a-z]+)(\([^)]*\))?!?:.*/\1/' | sort | uniq -c | sort -rn
```

構造・技術スタックは Glob / Read（`package.json`, `composer.json`, `pyproject.toml` 等）で確認。

## 分析観点

- コミット規約: type/scope の使い分け、言語、本文の有無
- ホットスポット: 頻繁に変わるファイル = 主要機能・変更リスクの高い箇所
- 共起: 一緒に変わるファイル群（例: migration + model + test）→ 定型ワークフローとして記述
- 命名・ディレクトリ規約、テストの置き場所

## 出力

- 置き場所: プロジェクト固有なら `<project>/.claude/skills/<name>/SKILL.md`、または `CLAUDE.md` に追記
- frontmatter は `name` と、トリガー語を含む `description` が必須
- タイポ修正などトリビアルなコミットは除外。コミットメッセージ中の機密情報を転記しない
