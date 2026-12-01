---
name: pon-connection-architecture
description: PON!（~/pon/manual-pon）の PON 間データ連携（PonDataContext / PonDataTypes の出力エンベロープ / useEffect 自動トリガー）を変更・デバッグするとき、または新しい PON モジュールを追加・接続するときに使う。DB/UI/MD/Test/System PON! の読み書きキーと既知の不整合を記載。
---

# PON 接続アーキテクチャ（PonDataContext）

対象は `~/pon/manual-pon/src`（React 18 + PrimeReact + Webpack）。ディレクトリ構成は `~/pon/CLAUDE.md` を参照。
Auto PON / Orchestrator / MD・System PON / E2E は `complete-pon-integration` スキル。

**注意**: `contexts/`, `components/AutoPonExecutor.jsx`, `components/PonFlowVisualizer.jsx`, `e2e/`, `playwright.config.js` は git 未追跡（2026-12 時点）。消さないこと・必要ならコミットを提案。

## 正となるファイル（コードを読むこと。ここに写さない）

- `contexts/PonDataContext.jsx` — `usePonData()` が返す: `ponData`, `setPonData`, `updatePonData(key, value)`, `savePonData(partialObj)`, `clearPonData()`, `updateExecutionStatus(ponKey, status, error?)`。state は LocalStorage `pon-data` に自動保存/復元
- `types/PonDataTypes.js` — `PON_TYPES`（`DB_PON` … `SYSTEM_PON`）、`createPonOutput(ponType, data, error?)`、`validatePonOutput(output, expectedType)`、各 PON の data 形状（`DBPonDataType` など）
- `components/App.jsx` — `<PonDataProvider>` でタブ全体を包む。タブ: Auto PON / 手動PON / DB PON / UI PON / MD PON / UT/IT PON / System PON / テンプレート / ヘルプ

## Context キーと読み書き

| キー | 書き込み | 読み取り |
|---|---|---|
| `dataModel` | DBPon（`createPonOutput` 済み）、AutoPonExecutor | UIPon, MDPon, SmartTestPon, SystemPon, Visualizer |
| `uiScreens` | UIPon（DEBUG_MODE 分岐のみ）、AutoPonExecutor | MDPon, SmartTestPon, SystemPon, Visualizer |
| `specification` | MDPon、AutoPonExecutor | Visualizer |
| `testCases` | AutoPonExecutor のみ（SmartTestPon は読むだけ） | Visualizer |
| `generatedCode` | SystemPon、AutoPonExecutor | Visualizer |
| `executionStatus` / `errors` | `updateExecutionStatus`（Orchestrator 経由） | — |

出力は `{ meta: { ponType, version, generatedAt, projectId, success, error? }, data }`。下流は必ず `validatePonOutput(x, PON_TYPES.Y).valid` で判定し、`x.data.*` を読む。`projectId` は LocalStorage `manual_pon_current_project`。

## 自動トリガー

各 PON が `useEffect` で上流キーを監視し、`valid && !自分のキー && !triggeredフラグ` のとき生成する（UIPon: dataModel → uiScreens、MDPon / SmartTestPon: dataModel + uiScreens）。フラグを忘れると無限生成になる。

## 既知の不整合（触る前に確認）

1. **AutoPonExecutor は `createPonOutput` で包まずに `savePonData({ dataModel })` 等を保存**（Gemini 応答の生 JSON / 文字列）。そのため `validatePonOutput` を使う Visualizer・MDPon・SystemPon は Auto 実行結果を「未実行」と判定しうる
2. **UIPon は `const DEBUG_MODE = true` がハードコード**。Context への `uiScreens` 保存は DEBUG 分岐（固定サンプル画面）のみで、通常生成パスは Context に書かない
3. Test PON のタブ名は「UT/IT PON」、コンポーネントは `test-pon/src/components/SmartTestPon.jsx`

## 新しい PON を追加するとき

`PonDataTypes.js` に `PON_TYPES` と data 形状を追加 → `PonDataContext.jsx` の `initialState` にキーと `executionStatus` を追加 → 出力は `createPonOutput` で包んで `updatePonData` → 上流は `validatePonOutput` で検証し、未生成/エラー時は PrimeReact `Message` で案内して生成しない → `App.jsx` にタブ追加 → Auto 実行に含めるなら `ponOrchestrator.js` の `PON_EXECUTION_ORDER` と AutoPonExecutor の trigger も更新。
