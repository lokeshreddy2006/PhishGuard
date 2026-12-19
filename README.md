# PhishGuard

**PhishGuard** (Yugmora Hackathon 2026 — Problem Statement 5) is a privacy-first scam message triage application built with **Flutter**, **Riverpod**, **Serverpod 4**, **PostgreSQL**, **n8n**, **Groq AI**, and **Gnani AI**.

*(Internal package and folder names remain `phisguard`.)*

## Architecture

- **`phisguard_flutter`**: Responsive Flutter + Riverpod web/mobile UI with:
  - Custom `+` attachment menu (SMS, WhatsApp, Telegram, Email, Job Offer, Screenshot, Suspicious Link, Voice Input)
  - Phase 5 Risk Analysis & Evidence Dashboard (coverage counts, severity-sorted evidence, defanged non-clickable links, honest `unknown`/`unavailable` states)
  - Phase 6 protected Human Review Queue UI
  - Phase 7 Gnani AI audio-file picker (`file_selector`) wired to editable transcript input
  - Phase 8 aggregated Scam Trends dashboard (counts only, clear synthetic vs. real separation)
- **`phisguard_server`**: Serverpod `4.2.0` backend with:
  - `scan.submitScan` (validates, forwards to n8n, logs metadata only, persists minimal redacted `human_review_case` only when `reviewNeeded == true`)
  - `humanReview.{getAccessStatus, listPendingCases, submitDecision}` (protected by `phishguard:reviewer` scope or `PHISHGUARD_REVIEWER_USER_IDS` / `reviewerUserIds`)
  - `voice.transcribeAudio` (server-side Gnani AI STT v3 proxy with production auth enforcement and per-caller rate limiting)
  - `trends.getTrendsSummary` (aggregated counts only from `human_review_case`)
  - Best-effort `DiscordAlertService` sending allowlisted metadata only (`caseId`, `channel`, `status`, `isSynthetic`)
- **`phisguard_client`**: Generated Serverpod Dart client (do not edit manually).
- **`n8n/`**: Importable workflows (`phishguard_scan_v1.json`, `phishguard_discord_alert_v1.json`), synthetic fixtures, contract verifier (`node n8n/verify_workflow.mjs`), and setup guide (`n8n/README.md`).

## Quick Local Setup

1. **n8n**: Import and activate `n8n/workflows/phishguard_scan_v1.json` (and optionally `phishguard_discord_alert_v1.json`). Configure Groq, optional threat-intel, Discord webhook, and `PHISHGUARD_N8N_AUTH_TOKEN` privately on n8n (see `n8n/README.md`).
2. **Serverpod secrets** (gitignored `phisguard_server/config/passwords.yaml` under `development:`):
   ```yaml
   n8nWebhookUrl: 'http://localhost:5678/webhook/phishguard-scan'
   discordAlertWebhookUrl: 'http://localhost:5678/webhook/phishguard-discord-alert'
   gnaniApiKey: 'YOUR_GNANI_API_KEY'
   reviewerUserIds: 'YOUR_SERVERPOD_USER_ID'
   # n8nAuthToken: 'YOUR_SHARED_TOKEN'
   ```
3. **Run**:
   ```powershell
   cd phisguard_server
   serverpod start
   ```

## Tests

```powershell
# Server unit tests
cd phisguard_server
dart test test/unit

# Flutter widget & unit tests
cd ..\phisguard_flutter
flutter test

# n8n workflow contract verifier
cd ..
node n8n/verify_workflow.mjs
```

## Current Limitations

- **Threat intelligence**: `PHISHGUARD_THREAT_INTEL_URL` is not configured yet; link reputation honestly reports `unknown`.
- **Cloud n8n connectivity**: Cloud scam analysis remains unavailable until Serverpod Cloud can securely reach an authenticated public HTTPS n8n workflow.
- **PII masking**: Regex masking on persisted review fields (`redactedExcerpt`, `reasonForReview`, `reviewerNote`) is best-effort only and does not guarantee complete anonymization. Use synthetic data for demos.
- **Screenshot OCR & live mic recording**: Pending; manual text entry and audio-file upload are supported.
- **No secrets in Git**: `config/passwords.yaml`, `.serverpod/`, `.scloud/`, and `web/app` are excluded via `.gitignore`.
