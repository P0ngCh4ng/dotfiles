---
name: onlinemedic-architecture
description: ONLINE MEDIC（~/onlinemedic、LINE Bot のオンライン医療相談）の業務フローとコード構成。Ask Insight 問診 webhook、patient_code / email ↔ LINE ID マッピング、Google Calendar 予約・リマインダー Cron、相談後の Stripe 決済、キャンセル、Prisma モデルを実装・調査・デバッグするときに使う。
---

# ONLINE MEDIC アーキテクチャ

運用情報（Render ID・デプロイ・ポート・リッチメニュー・運用ルール）は `~/onlinemedic/CLAUDE.md` が正。ここには載せない。
**リポジトリ内の `SKILL.md` / `.claude/SKILL.md` / `README.md` / `CALENDAR_REMINDER_FLOW.md` / `INTEGRATION_PLAN.md` は Google Forms・`CL-XXXXX`・60 分前リマインダー等の旧仕様を含む**。コード（`src/`, `prisma/schema.prisma`）を優先すること。

## 構成（`src/`、Express + TypeScript + Prisma/PostgreSQL）

- `index.ts` — DI・ルーティング・Cron 起動。`LOCAL` 設定時 `PORT||3005`、それ以外 `PORT||10800`
- `ChatController.ts` — LINE イベント振り分け。postback `action=`: `online_consul`, `cancel`, `cancel_confirm`, `cancel_abort`, `inquiry`, `payment_*`（`reserve` は無効化済み）
- `ReminderUseCase.ts` — 中核（patient_code、Ask Insight、リマインダー、相談後決済、キャンセル、医師向け問診転記）
- `PaymentUseCase.ts` / `API/StripeAPI.ts` — Stripe（相談料既定 ¥3,000）
- `MemberVerificationUseCase.ts` / `API/WPMemberAPI.ts` — `onlinemedic.jp` WP 会員の email 存在確認
- `API/GoogleCalendarAPI.ts` — サービスアカウントで予定取得・削除・説明追記・Meet リンク抽出
- `Services/ReminderCronService.ts` — Cron 定義
- ChatClinic 由来の `GPTService`, `LineUseCase`, `MessageRepository`, `API/ClinicCallAPI.ts` もまだ残っている（`index.ts` で生成）
- `liff-payment/` — Vite 製 LIFF 決済画面（ローカル 3008、`/payment` でも静的配信）

## 患者フロー

1. 友だち追加 / 「相談」postback → `generatePatientCode`（**UUID v4**、`PatientCode` テーブル、ユーザー非表示）→ `ASK_INSIGHT_FORM_URL?patient_code=...` を LINE 送信
2. 患者が Ask Insight で問診 → `POST /webhook/ask-insight`（`Authorization: Bearer ASK_INSIGHT_WEBHOOK_SECRET`、body `{patient_code, email, answers}`）→ 即 200 を返し非同期で `handleAskInsightWebhook`
3. `UserEmail`（email ↔ line_id）保存、`AskInsightSession` 保存 → WP 会員確認 NG なら登録 URL、OK なら `GOOGLE_CALENDAR_APPOINTMENT_URL` を LINE 送信（`line_sent_at` で 1 回のみ）
4. 患者が Google Calendar 予約ページで予約（Meet 自動付与）。**email が予定の参加者になることがマッピングの前提**
5. Cron がリマインダー → 相談（Google Meet）→ 終了後に決済 URL（LIFF `2005717820-79lhgZOj` / ローカル `localhost:3008`）
6. キャンセル: `getCancellationConfirmMessage`（line_id→email→90 日内の予定を検索）→ `cancelBooking` で予定削除 + Reminder 削除

## Cron（`ReminderCronService`、`DISABLE_CRON=true` で全停止。Calendar API は `GOOGLE_SERVICE_ACCOUNT_KEY` 未設定だと null で各処理 no-op）

| 間隔 | 処理 |
|---|---|
| 5 分 | `checkAndSendReminders` — 0〜35 分先の予定。25〜35 分前 → `30min`、2〜8 分前 → `5min` |
| 5 分 | `checkAndSendPostConsultationPayment` — 15 分以内に終了した予定 → 決済 URL（`post_consultation`） |
| 5 分 | `notifyDoctorOfNewBookings` — 30 日内の予定の参加者 email に未通知の問診があれば予定の説明欄に追記 |
| 毎日 3:00 | 古い Reminder 削除 |

重複防止は `Reminder` の `@@unique([line_id, calendar_event_id, reminder_type])`。`syncFormResponses` は no-op（Google Forms 廃止、2026-06）。

## データモデル（`prisma/schema.prisma`、provider = postgresql）

`User`, `PatientCode`, `UserEmail`, `AskInsightSession`, `Reminder`, `StripeCustomer`, `Payment`, ChatClinic 由来の `Message`, `Conversation`。スキーマはファイルを直接読むこと。

## エンドポイント（主なもの）

`POST /callback`（LINE）、`POST /webhook/ask-insight`、`/api/payment/*`、`/api/admin/*`（`ADMIN_SECRET` 必須）、`GET /health`、`/test/*`（多くは `LOCAL` 時のみ）。

## 環境変数（名前のみ。値は `.env`）

LINE: `CHANNEL_ACCESS_TOKEN`, `CHANNEL_SECRET` / DB: `DATABASE_URL` / Google: `GOOGLE_SERVICE_ACCOUNT_KEY`, `GOOGLE_CALENDAR_ID`, `GOOGLE_CALENDAR_APPOINTMENT_URL` / Ask Insight: `ASK_INSIGHT_FORM_URL`, `ASK_INSIGHT_WEBHOOK_SECRET` / Stripe: `STRIPE_SECRET_KEY`, `STRIPE_PUBLISHABLE_KEY`, `STRIPE_WEBHOOK_SECRET` / その他: `MEMBER_REGISTRATION_URL`, `ADMIN_SECRET`, `DISABLE_CRON`, `LOCAL`, `PORT`, `GMAIL_USER`, `GMAIL_APP_PASSWORD`, `GPTAPIKEY`
