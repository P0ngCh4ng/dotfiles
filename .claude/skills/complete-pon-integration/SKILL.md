---
name: complete-pon-integration
description: PON!（~/pon/manual-pon）の「要件→コード」全自動実行系（Auto PON Executor、PonOrchestrator、PON Flow Visualizer、MD PON! 仕様書生成、System PON! コード生成/ZIP、llmService、Playwright E2E）を変更・デバッグ・テストするときに使う。PON 間データ契約は pon-connection-architecture を参照。
---

# 完全 PON 統合（Auto PON 実行系）

実装は 2026-03 に完了済み（機能一覧・使い方は `~/pon/CLAUDE.md`）。ゼロから作り直さず、既存コードを読んで修正する。
データ契約・Context キー・既知の不整合は `pon-connection-architecture` スキル。

## ファイル（`~/pon/manual-pon/` 配下）

| 役割 | ファイル | 要点 |
|---|---|---|
| Auto PON タブ | `src/components/AutoPonExecutor.jsx` | `GeminiAdapter`（`REACT_APP_GEMINI_API_KEY`, 既定 `gemini-2.5-flash`）を直接呼ぶ。各段の結果を `savePonData` で生保存 |
| 順次実行 | `src/services/ponOrchestrator.js` | `PON_EXECUTION_ORDER = dbPon→uiPon→mdPon→testPon→systemPon`、`executeAll(triggers, updateExecutionStatus, onProgress)`、`stop()`、既定 `stopOnError: true` |
| 可視化 | `src/components/PonFlowVisualizer.jsx` | 各キーを `validatePonOutput` で判定して Timeline 表示 |
| MD PON! | `src/md-pon/src/components/MDPon.jsx` | DB+UI から Markdown/Mermaid 仕様書（react-markdown + remark-gfm） |
| System PON! | `src/system-pon/src/components/SystemPon.jsx` | `llmService.generateComponent` → JSZip + file-saver で ZIP |
| LLM | `src/services/llmService.js` | `LLM_CONFIG.provider` 既定 `'mock'`（固定テンプレートを返す）。`'claude'` で Anthropic API 直呼び |
| E2E | `e2e/complete-pon-flow.spec.js` ほか 5 本、`playwright.config.js` | `complete-pon-flow` は 10 テスト |

主な `data-testid`: `auto-pon-executor`, `requirement-input`, `execute-button`, `stop-button`, `clear-button`, `pon-flow-visualizer`, `md-pon-container`, `generate-spec-button`, `download-spec-button`, `system-pon-container`, `generate-code-button`, `download-zip-button`。

## 起動・テスト（ポートに注意）

- 開発: リポジトリ直下 `npm start` → `manual-pon` で `webpack serve`、**8888**（projects.yml と一致）
- `cd manual-pon && npm start` は `node server.js`（**3000**、`dist/` を配信するので先に `npm run build`）
- E2E: `cd manual-pon && npx playwright test`。`baseURL` と `webServer` は **3000**（`npm start` = server.js）
- 単体: `npm test`（Jest）

## 変更時の注意

- Auto 実行結果は `createPonOutput` で包まれていないため、Visualizer/MDPon/SystemPon と整合させるならまずここを直す（詳細は pon-connection-architecture）
- `llmService` を mock 以外にするとブラウザから API キーを使うことになる。サーバー経由（`server.js` の `POST /api/llm-proxy`、OPENAI/CLAUDE/GEMINI 対応）を検討
- モノレポ移行（`packages/@pon/*`, `apps/pon-web`）は未稼働。実アプリは `manual-pon`（`~/pon/NEXT_STEPS.md`）
