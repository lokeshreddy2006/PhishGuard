# PhishGuard n8n Workflow Guide (Phase 3)

Importable workflow: [`workflows/phishguard_scan_v1.json`](workflows/phishguard_scan_v1.json)
Contract spec: [`../docs/n8n_contract.md`](../docs/n8n_contract.md) (`schemaVersion: "1.0"`)
Synthetic fixtures: [`fixtures/synthetic_requests.json`](fixtures/synthetic_requests.json)

> **Important**: No API keys, tokens, or real user data belong in this folder, in workflow exports, in Flutter code, or in Git.

---

## 1. Workflow Overview

`PhishGuard Scam Triage v1.0` starts **inactive (`active: false`)** and implements:

1. **Webhook Trigger** — `POST /webhook/phishguard-scan` (responds via `Respond to Webhook`).
2. **Validate Request & Auth** — Checks optional `Authorization: Bearer <token>`, `schemaVersion === "1.0"`, `X-PhishGuard-Schema-Version`, channel allowlist, field lengths, and `http(s)` URL format for `suspiciousLink`. Rejects invalid/unauthorized calls with HTTP `400`/`401`.
3. **Extract Links & Sender** — Extracts normalized `http(s)` URLs and sender domain **without ever fetching or opening suspicious URLs**. Escapes `<untrusted_submission>` / `</untrusted_submission>` delimiters so message text cannot break out of prompt framing.
4. **Threat Intelligence (Optional, Read-Only)** — Calls `PHISHGUARD_THREAT_INTEL_URL` only if configured (`2500 ms` timeout, `onError: continueRegularOutput`). Unconfigured, missing, or failed lookups always return `reputationStatus: "unknown"`.
5. **AI Analysis (Optional, Free-Tier OpenAI-Compatible API)** — Calls `PHISHGUARD_AI_API_URL` only if both URL and `PHISHGUARD_AI_API_KEY` are set (`3500 ms` timeout, `temperature: 0`, `onError: continueRegularOutput`). Treats submission content strictly as untrusted data inside `<untrusted_submission>...</untrusted_submission>`.
6. **Decision & Contract Builder** —
   - Both providers unconfigured/failed → `analysis_unavailable` (never claims safe).
   - Low-confidence AI, AI `reviewNeeded: true`, or incomplete/unknown threat intel without a flagged link → `needs_human_review` (`reviewNeeded: true`).
   - Complete evidence (or flagged link) → `analysis_completed`.
   - Never fabricates scores, evidence, or safety verdicts.
7. **Needs Human Review?** — Decision branch routing to `Respond Human Review` or `Respond To Serverpod` (`HTTP 200`, strict schema `1.0`).

---

## 2. Environment Variables

### On Serverpod (`phisguard_server`)

Set as environment variables or in `phisguard_server/config/passwords.yaml` (never committed):

| Variable | `passwords.yaml` key | Required | Purpose |
| --- | --- | --- | --- |
| `PHISHGUARD_N8N_WEBHOOK_URL` | `n8nWebhookUrl` | Yes (to enable live scans) | Full n8n webhook URL, e.g. `http://localhost:5678/webhook/phishguard-scan` |
| `PHISHGUARD_N8N_AUTH_TOKEN` | `n8nAuthToken` | Recommended | Shared secret sent as `Authorization: Bearer <token>` |
| `PHISHGUARD_N8N_TIMEOUT_MS` | *(env only)* | No (default `8000`) | Clamped `1000..30000` ms |
| `PHISHGUARD_REVIEWER_USER_IDS` | `reviewerUserIds` | For human review | Comma-separated Serverpod `userIdentifier` values |

### On n8n

| Variable | Required | Purpose |
| --- | --- | --- |
| `PHISHGUARD_N8N_AUTH_TOKEN` | Recommended | Must match Serverpod's token; rejects missing/wrong bearer tokens with HTTP `401` |
| `PHISHGUARD_THREAT_INTEL_URL` | Optional | Your read-only reputation proxy/API endpoint (must accept `{ urls, senderDomain }` and return `{ findings: [{ url, reputationStatus, source, detail }], senderReputation }`; **never** fetch suspicious URLs directly) |
| `PHISHGUARD_THREAT_INTEL_KEY` | Optional | Sent as `Authorization: Bearer <key>` to your threat-intel endpoint |
| `PHISHGUARD_AI_API_URL` | Optional | OpenAI-compatible chat completions endpoint (e.g. Gemini OpenAI-compat, Groq, or OpenRouter free tier) |
| `PHISHGUARD_AI_API_KEY` | Optional | Bearer API key for the chosen free-tier model API |
| `PHISHGUARD_AI_MODEL` | Optional | Model identifier (defaults to `gpt-4o-mini` if unset; set to your chosen free-tier model ID) |

> **n8n note**: Modern self-hosted n8n versions may block `$env` inside Code/Expression nodes unless `N8N_BLOCK_ENV_ACCESS_IN_NODE=false` is explicitly set in the n8n host environment, or you can bind credentials via n8n's built-in Credentials store instead of env vars. Never export workflows containing literal keys.

---

## 3. Execution History & Privacy Limitations

The workflow JSON disables execution data retention at the workflow level:

- `saveDataErrorExecution: "none"`
- `saveDataSuccessExecution: "none"`
- `saveManualExecutions: false`
- `saveExecutionProgress: false`

For self-hosted n8n, also configure globally:

```env
EXECUTIONS_DATA_SAVE_ON_ERROR=none
EXECUTIONS_DATA_SAVE_ON_SUCCESS=none
EXECUTIONS_DATA_SAVE_MANUAL_EXECUTIONS=false
EXECUTIONS_DATA_PRUNE=true
EXECUTIONS_DATA_MAX_AGE=1
```

**Important privacy limitations:**
- **Webhook payloads contain raw submitted text** while in flight to n8n and (if AI is configured) to the external AI provider. Use **synthetic demo data only** during the hackathon.
- **OTP/PIN masking (`[REDACTED-NUM]`) in Serverpod's `ScanValidation.buildRedactedExcerpt` is partial**: it only replaces standalone 4–8 digit numeric sequences in the `human_review_case` excerpt. It does **not** remove names, emails, phone numbers with formatting/country codes, addresses, URLs, account IDs, or passwords.
- Manual test runs inside the n8n editor UI can display payload data in your browser session even when persistence is disabled.

---

## 4. Timeout Budget & Local Connectivity

- Serverpod default timeout: `8000 ms` (`PHISHGUARD_N8N_TIMEOUT_MS`).
- n8n workflow timeout: `7 s` (`settings.executionTimeout: 7`).
  - Threat Intel HTTP node: `2500 ms` timeout.
  - AI Analysis HTTP node: `3500 ms` timeout.
  - Overhead buffer: ~`1000 ms` for validation/parsing/response.
- **Local connectivity**:
  - Serverpod on host → n8n on host: `http://localhost:5678/webhook/phishguard-scan`.
  - Serverpod in Docker → n8n on host: `http://host.docker.internal:5678/webhook/phishguard-scan`.
  - Use **Production URL** (`/webhook/phishguard-scan`) when active, not `/webhook-test/...` (test URL only accepts a single manual click in the n8n editor).

---

## 5. Testing

### Local offline verification (no n8n required)

```bash
node n8n/verify_workflow.mjs
```

Executes the actual JavaScript from every Code node inside `workflows/phishguard_scan_v1.json` across:
- workflow privacy flags and secret-free check,
- bearer token rejection (`401`) and acceptance,
- invalid schema (`400`) and short message (`400`),
- prompt-injection delimiter escaping and URL extraction without network access,
- unconfigured providers → `analysis_unavailable` + `reputationStatus: "unknown"`,
- threat-intel error + uncertain AI → `needs_human_review`,
- flagged link + high-confidence AI → `analysis_completed`,
- invalid AI JSON → `analysis_unavailable` (zero fabricated evidence).

### Live smoke test (once you install/start n8n and activate the workflow)

```bash
curl -X POST http://localhost:5678/webhook/phishguard-scan \
  -H "Content-Type: application/json" \
  -H "X-PhishGuard-Schema-Version: 1.0" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d @n8n/fixtures/synthetic_requests.json
```

(Extract a single fixture object such as `.validEmailUrgent.body` when posting a single scan request.)
