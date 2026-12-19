# PhishGuard Serverpod ↔ n8n Contract (`schemaVersion: "1.0"`)

This document defines the exact JSON contract between **PhishGuard Serverpod (`phisguard_server`)** and the **n8n scam-detection workflow** for Yugmora Hackathon 2026 (Problem Statement 5).

> **Important**: Serverpod validates, forwards, parses, and returns structured data. All core scam detection logic (link/sender extraction, threat-intelligence checks, AI analysis, plain-language explanation, and ambiguity detection) lives inside **n8n**.

---

## Configuration (Server-Side Only)

Configure via environment variables or `phisguard_server/config/passwords.yaml` (never in Flutter code or Git):

| Setting | Environment Variable | `passwords.yaml` key | Default | Notes |
| --- | --- | --- | --- | --- |
| n8n Webhook URL | `PHISHGUARD_N8N_WEBHOOK_URL` | `n8nWebhookUrl` | *(unset)* | Must be full `http://` or `https://` URL. If unset, endpoint returns `analysisUnavailable` with `errorCode: "n8n_not_configured"`. |
| Shared Auth Token | `PHISHGUARD_N8N_AUTH_TOKEN` | `n8nAuthToken` | *(unset)* | Optional. Sent as `Authorization: Bearer <token>`. |
| Request Timeout | `PHISHGUARD_N8N_TIMEOUT_MS` | *(env only)* | `8000` | Clamped to `1000..30000` ms. |
| Reviewer Allowlist | `PHISHGUARD_REVIEWER_USER_IDS` | `reviewerUserIds` | *(unset)* | Comma-separated Serverpod `userIdentifier` values allowed to access `humanReview` alongside users carrying scope `phishguard:reviewer`. |

---

## Request: Serverpod → n8n

- **Method**: `POST <PHISHGUARD_N8N_WEBHOOK_URL>`
- **Headers**:
  - `Content-Type: application/json`
  - `Accept: application/json`
  - `X-PhishGuard-Schema-Version: 1.0`
  - `Authorization: Bearer <PHISHGUARD_N8N_AUTH_TOKEN>` *(only if configured)*
- **Body**:

```json
{
  "schemaVersion": "1.0",
  "requestId": "PG-A1B2-C3D4",
  "requestedAt": "2026-12-19T11:20:00.000Z",
  "isSynthetic": true,
  "channel": "email",
  "messageText": "[DEMO] Urgent payroll check...",
  "sender": {
    "display": "Northstar Sample Tech",
    "email": "alerts@account-verify-demo.example"
  },
  "subject": "Action Required: Confirm your payroll profile today",
  "targetUrl": null
}
```

Valid `channel` values:
`sms`, `whatsapp`, `telegram`, `email`, `jobOffer`, `suspiciousLink`, `screenshotManual`, `voiceManual`.

> **Security**: `messageText` and `targetUrl` are validated for size/format only. Serverpod never logs raw message content and never opens or fetches `targetUrl`.

---

## Response: n8n → Serverpod

- **HTTP Status**: `200 OK` (any non-2xx status is treated as `analysisUnavailable` with `errorCode: "n8n_http_error"`).
- **Body** (`application/json`):

```json
{
  "schemaVersion": "1.0",
  "status": "needs_human_review",
  "summary": "Sender domain could not be verified against threat intelligence; AI found urgency language. Queued for human review.",
  "evidenceItems": [
    {
      "code": "urgency_language",
      "label": "Urgent deadline wording",
      "detail": "The message pressures the recipient to act before 6:00 PM today.",
      "severity": "caution",
      "source": "ai_analysis"
    },
    {
      "code": "intel_unavailable",
      "label": "Domain reputation unknown",
      "detail": "Threat intelligence lookup did not have records for this synthetic domain.",
      "severity": "unknown",
      "source": "threat_intel"
    }
  ],
  "linkFindings": [
    {
      "url": "https://portal-verify-demo.example/reset",
      "reputationStatus": "unknown",
      "source": "threat_intel",
      "detail": "No reputation data available; never assume an unchecked link is safe."
    }
  ],
  "reviewNeeded": true,
  "reviewReason": "Conflicting or incomplete threat-intelligence evidence requires human verification."
}
```

### Allowed Enum Values

- **`schemaVersion`** *(required)*: Must equal `"1.0"`. Any mismatch returns `analysisUnavailable` (`errorCode: "n8n_schema_mismatch"`).
- **`status`** *(required)*:
  - `"analysis_completed"` → maps to `ScanStatus.analysisCompleted`
  - `"needs_human_review"` → maps to `ScanStatus.needsHumanReview` (also triggered automatically if `reviewNeeded: true`)
  - `"analysis_unavailable"` → maps to `ScanStatus.analysisUnavailable`
  - Any other value → `analysisUnavailable` (`errorCode: "n8n_schema_mismatch"`)
- **`evidenceItems[].severity`**: `"unknown"`, `"info"`, `"caution"`, `"warning"` (unknown/unrecognized values safely fall back to `"unknown"`).
- **`linkFindings[].reputationStatus`**: `"unknown"`, `"flagged"`, `"suspicious"`, `"no_known_issue"` (unknown/unrecognized values safely fall back to `"unknown"`; Serverpod always defangs URLs into `defangedUrl` before returning to Flutter).
- **`summary`** *(required)*: Non-empty plain-language explanation string.
- **`reviewNeeded`** *(required boolean)*: When `true`, Serverpod promotes status to `needsHumanReview` and attempts to persist a minimal `HumanReviewCase` row in PostgreSQL.

> **Never fabricate safety**: Unknown or unavailable threat-intelligence results must remain `"unknown"`. Never return `"verified safe"` when a service is unconfigured or inconclusive.

---

## Error Codes Returned by Serverpod

| `errorCode` | Meaning |
| --- | --- |
| `n8n_not_configured` | `PHISHGUARD_N8N_WEBHOOK_URL` / `n8nWebhookUrl` is missing or not a valid `http(s)` URL. |
| `n8n_timeout` | The n8n webhook did not respond within the configured timeout. |
| `n8n_network_error` | Could not connect to the configured n8n webhook host. |
| `n8n_http_error` | n8n returned a non-2xx HTTP status code. |
| `n8n_invalid_response` | Response body was not valid JSON or not a JSON object. |
| `n8n_schema_mismatch` | Missing/unsupported `schemaVersion`, invalid `status`, or missing required `summary`/`reviewNeeded` fields. |
| `n8n_workflow_unavailable` | n8n explicitly responded with `status: "analysis_unavailable"`. |

---

## Data Persistence & Privacy

- **Standard scans (`ScanRequest` / `ScanAnalysisResult`)**: Transient DTOs only. **Not stored in PostgreSQL.**
- **Escalated review cases (`human_review_case` table)**: Persisted **only** when `reviewNeeded == true` (or `status == needsHumanReview`), storing the minimum required fields:
  - `caseId` (random non-sequential ID, e.g. `PG-XXXX-XXXX`)
  - `channel`
  - `redactedExcerpt` (max 200 chars, with standalone 4–8 digit OTP/PIN-like sequences masked as `[REDACTED-NUM]`; this is **partial** masking and does **not** remove names, emails, formatted phone numbers, addresses, URLs, or passwords)
  - `reasonForReview`
  - `status` (`pending` / `completed`), `reviewDecision`, `reviewerNote`, `reviewerUserId`
  - `isSynthetic`, `createdAt`, `updatedAt`, `reviewedAt`
- **Full raw message text, secrets, tokens, and API keys are never stored in PostgreSQL or logged by Serverpod.** See [`n8n/README.md`](../n8n/README.md) for n8n execution-history retention settings and prompt-injection defenses.
