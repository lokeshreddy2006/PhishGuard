# PhishGuard — Flutter & Serverpod project

## 10-phase roadmap

| Phase | Scope | Status | Notes |
| --- | --- | --- | --- |
| 1 | Flutter UI and smart input selector | **Completed** | Responsive UI, `+` attachment menu (8 input types), synthetic samples, 14/14 Flutter tests pass. |
| 2 | Serverpod models and endpoints | **Completed** | `scan.submitScan`, protected `humanReview`, initial migration `20261219134057898-initial` applied locally, 23/23 server tests pass. |
| 3 | n8n core scam-detection workflow | **Completed** | `n8n/workflows/phishguard_scan_v1.json` imported & active locally, URL extraction fix verified (`13/13` Node verifier checks). |
| 4 | Free AI and threat-intelligence integration | **Partial (pending threat intel)** | Groq AI verified live (`needsHumanReview`, `PG-R82R-6FHL` persisted with redaction). Threat-intelligence provider (`PHISHGUARD_THREAT_INTEL_URL`) is still pending and returns honest `unknown`. |
| 5 | Risk analysis and evidence dashboard | **In progress / implemented in UI** | Modular `lib/widgets/analysis_dashboard.dart` with coverage counts, severity-sorted evidence cards, defanged non-clickable link panel, and honest unknown/unavailable states. |
| 6 | Human review system | **Completed (UI + backend; live reviewer allowlist pending)** | Protected `humanReview` endpoint + `human_review_case` table + `HumanReviewDashboard` (`lib/widgets/human_review_dashboard.dart`, `lib/providers/human_review_provider.dart`). All 6 reviewer UI tests pass; live sign-in requires configuring `reviewerUserIds` / `phishguard:reviewer`. |
| 7 | Gnani AI integration | **Verified live (audio picker + STT proxy)** | `VoiceEndpoint.transcribeAudio` + `GnaniSttService` verified live with synthetic spoken WAV (`status=completed`, `transcriptNonEmpty=true`, `languageCode=indic-auto`). Flutter `Choose audio file` picker (`file_selector`) wired to editable transcript box; 24/24 Flutter tests + 4/4 server tests pass. Live microphone recording & endpoint auth/rate-limiting pending before public deploy. |
| 8 | Community trends and Discord integration | **Implemented (live Discord webhook pending)** | `TrendsEndpoint.getTrendsSummary` returns aggregated counts only from `human_review_case`; `ScamTrendsDashboard` renders honest synthetic/empty/error states. Importable `n8n/workflows/phishguard_discord_alert_v1.json` sends sanitized metadata only (`PHISHGUARD_DISCORD_WEBHOOK_URL` unset; not live-tested). |
| 9 | Testing and security review | **Pending** | Ongoing unit/integration/widget tests pass; full security audit and live browser pass remain. |
| 10 | Cloud deployment and submission | **Pending** | Requires Git repo, `serverpod cloud launch` (`scloud.yaml`), `SERVERPOD_CLOUD_TOKEN`, `config/production.yaml`, and public HTTPS n8n URL. |

## App overview

**PhishGuard** (internal package and folder names remain `phisguard`) is a Yugmora Hackathon 2026 (Problem Statement 5) application for privacy-first scam message triage.

### Phase 1 architecture (completed)

- **Frontend (`phisguard_flutter`)**: Flutter + Dart + **Riverpod** (`flutter_riverpod 3.5.0`) + `google_fonts` + `image_picker`.
  - Theme & design tokens: `lib/theme/phishguard_theme.dart` (warm off-white `#F7F6F2`, deep teal `#0F5C5C`, dark navy `#0E1F2F`).
  - Models: `lib/models/input_type.dart` (8 attachment types + screenshot constraints), `lib/models/nav_section.dart`, `lib/models/sample_message.dart` (synthetic `.example` demo data only), `lib/models/submission_state.dart`.
  - State: `lib/providers/submission_provider.dart`, `lib/providers/navigation_provider.dart`, `lib/providers/connection_provider.dart` (wraps the existing `client.greeting.hello` starter check).
  - Services: `lib/services/screenshot_picker.dart` (in-memory validation & preview, injectable for tests).
  - UI: `lib/screens/phishguard_shell.dart`, `lib/screens/home_screen.dart`, and modular widgets under `lib/widgets/` (`attachment_menu.dart`, `submission_card.dart`, `input_type_chip.dart`, `privacy_warning_banner.dart`, `sample_messages_section.dart`, `phase_placeholder_sections.dart`, `top_nav_bar.dart`, `footer.dart`, `brand_logo.dart`).
  - Preserved: `lib/client.dart`, `lib/driver.dart`, and `lib/screens/sign_in_screen.dart`.
- **Backend (`phisguard_server`)**: Serverpod 4.2.0 with built-in authentication initialized in `lib/server.dart`, PostgreSQL configured in `config/*.yaml`, and starter `GreetingEndpoint`.
### Phase 2 backend foundation (completed)

- **Contract doc**: `docs/n8n_contract.md` (Serverpod ↔ n8n JSON schema v`1.0`).
- **Serverpod models/enums/exceptions (`phisguard_server/lib/src/scans/`)**:
  - `scan_channel.spy.yaml`, `scan_status.spy.yaml`, `evidence_severity.spy.yaml`, `reputation_status.spy.yaml`, `review_status.spy.yaml`, `review_decision.spy.yaml`.
  - `scan_request.spy.yaml` (transient DTO), `evidence_item.spy.yaml`, `link_finding.spy.yaml`, `scan_analysis_result.spy.yaml` (transient DTO).
  - `human_review_case.spy.yaml` (`table: human_review_case`, persists minimal redacted excerpt + review metadata only).
  - `scan_validation_exception.spy.yaml`, `review_access_exception.spy.yaml`.
- **Serverpod services & endpoints (`phisguard_server/lib/src/scans/`)**:
  - `scan_validation.dart` (channel/size/email/URL validation, defanging, OTP/PIN redaction, `PG-XXXX-XXXX` IDs).
  - `n8n_integration_service.dart` (configurable via `PHISHGUARD_N8N_WEBHOOK_URL` / `n8nWebhookUrl`, optional bearer token, timeout, strict schema v`1.0` parsing, honest `analysisUnavailable` fallbacks).
  - `scan_endpoint.dart` (`client.scan.submitScan` — logs metadata only, never raw messages; persists minimal `HumanReviewCase` only when `reviewNeeded == true`).
  - `human_review_endpoint.dart` (`client.humanReview.{getAccessStatus, listPendingCases, submitDecision}` — locked unless caller holds `phishguard:reviewer` scope or matches `PHISHGUARD_REVIEWER_USER_IDS` / `reviewerUserIds`).
- **Flutter wiring (`phisguard_flutter`)**:
  - `lib/providers/scan_service_provider.dart` wraps `client.scan.submitScan`.
  - `lib/models/submission_state.dart`, `lib/providers/submission_provider.dart`, and `lib/widgets/submission_card.dart` render loading, `analysisCompleted`, `analysisUnavailable`, `needsHumanReview`, `reviewCompleted`, and validation error states.
  - Screenshot OCR and Gnani AI voice remain pending with manual text-entry alternatives.
- **Database/migration note**: Initial migration `phisguard_server/migrations/20261219134057898-initial` has been created and applied to the local development embedded PostgreSQL database (`phisguard`), including the `human_review_case` table. All 23 server unit + DB integration tests pass.
- **Phase 3 n8n workflow artifact (completed, not yet deployed/live-tested)**:
  - `n8n/workflows/phishguard_scan_v1.json` (importable inactive workflow implementing `docs/n8n_contract.md` schema v`1.0`, execution-data saving disabled, prompt-injection delimiter escaping, optional read-only threat intel + free-tier OpenAI-compatible AI, honest `unknown`/`analysis_unavailable` fallbacks).
  - `n8n/fixtures/synthetic_requests.json`, `n8n/verify_workflow.mjs` (Node.js contract verifier), and `n8n/README.md` (setup, env vars, timeout budget, privacy limitations).
- **Pending integrations**:
  - Install/import/activate **n8n** workflow and configure external threat-intel & free-tier AI credentials server-side (live end-to-end test still pending).
  - OCR text extraction for uploaded screenshots.
  - Voice recording/transcription via **Gnani AI**.
  - Reviewer role assignment (`phishguard:reviewer` scope or `PHISHGUARD_REVIEWER_USER_IDS`) & Reviewer UI.
  - Final deployment on **Serverpod Cloud**.
- **Security conventions**: Never store API keys in frontend/Git, never make suspicious URLs clickable or fetch them automatically, never request sensitive credentials (passwords/OTPs/PINs), and never log raw user message content.

---

## Serverpod & runner workflow

This project is a Flutter app (frontend) backed by a Serverpod server (backend). Always build the app's backend with Serverpod.
Build for multiple users, use Serverpod's built-in authentication, which is already set up in `lib/server.dart`.

The server and Flutter app run under the Serverpod runner, a background process per server package. The user attaches to it with `serverpod start`. There is no need to check if the server is running: make the changes and call the `serverpod` MCP tools as needed. If the server is not running, an informative error message will be received from the MCP server. Then call `tail_runner_logs` to learn whether it is still starting or why it stopped. If nothing is running, start it with `serverpod runner start` in `phisguard_server`, which returns once the server is up and leaves it running for the user to attach to. If it fails, fix the cause it reports (a build error, a port held by another process, Docker) instead of retrying; only a `serverpod runner start` your shell killed on a timeout is run again, since the runner keeps starting. Flutter apps declared with `auto_launch` launch once the user attaches; launch any app before that with the MCP tool `spawn_flutter_app`. Leave the runner running, and run `serverpod runner stop` only when asked.

While running, the runner watches for file changes to run incremental code generation and hot reload both the server and the Flutter app. `serverpod runner status` prints its state and the server addresses, which are not always the configured ports when another Serverpod runner on the machine holds them.

Calling `serverpod generate` directly is not needed, but might be useful to troubleshoot when an incremental generation fails.

ALWAYS use the MCP server instead of the command line for the tasks below. The `serverpod runner` commands are the exception: they manage the stack itself. Use the MCP server to:

- `create_migration` and `apply_migrations` for database (after you change data models).
- `create_repair_migration` if the database has drifted out of sync with the migrations.
- `tail_server_logs` to read logs from the server.
- `tail_runner_logs` to read the output of the runner itself (code generation, compilation, Docker, raw server output). The only tool that also works while the server is starting or after it stopped.
- `tail_flutter_logs` to read the raw stdout/stderr of the Flutter app.
- `hot_reload` / `hot_restart` to reload or restart the server and the Flutter app. ALWAYS call `hot_restart` after doing changes in the Flutter app that may not work with normal hot reload (which is automatically applied).
- `spawn_flutter_app` to start a Flutter app declared under `serverpod: flutter_apps:` in the server `pubspec.yaml`.
- `get_flutter_app_dtd` (Dart tooling daemon) for connecting to the app through the `dart` MCP.

NEVER edit generated code. The server's `lib/src/generated/` directory and the whole `phisguard_client` package are rewritten by the code generator. Change the `.spy.yaml` models, the endpoints, or `lib/server.dart` instead.

Migrations are a narrow exception: the `migration.sql` of a generated migration MAY be edited by hand when the generated SQL would lose data — to add a data transformation, or to reach a destructive change through non-destructive steps. Never touch the other files in the migration directory, and keep the schema the SQL ends up with identical to `definition.sql` — new databases are created from that file and never run `migration.sql`.

Only when the MCP is not available or `serverpod runner start` cannot bring the server up, fall back to the CLI in the server package:

- `serverpod generate` to regenerate the client and the generated server code.
- `serverpod create-migration` after changing a model with a `table` (add `--force` for destructive changes). It only writes the migration; the runner applies pending migrations when it boots the server.

Tests need no Docker. `config/test.yaml` sets `database.dataPath`, so Serverpod starts and manages the test database (an embedded PostgreSQL) itself, and the project's `docker-compose.yaml` is not used for it. Just run `dart test` in the server package.

Checklist after doing changes, in this order:

- `dart analyze` (CLI)
- `dart format` (CLI)
- `create_migration` and `apply_migrations` (MCP - only if necessary)
- Do `serverpod` MCP `hot_restart` if required (hot reload is done automatically). Will also hot restart Flutter app
- Run tests, if applicable (`dart test` in the server package)
- Check `serverpod` MCP `tail_server_logs` and `tail_flutter_logs` for any issues.

If the user asks you to test the app:

1. Use `get_flutter_app_dtd` (`serverpod` MCP) to get the Flutter app's DTD
2. Pass the DTD to `connect_dart_tooling_daemon` (`dart` MCP) to connect to the app
3. Use `flutter_driver` (`dart` MCP) to navigate through the app

The app is launched from `phisguard_flutter/lib/driver.dart`, which starts the Flutter driver extension with text entry emulation turned off so the app stays usable by hand. To let the driver type, set `enableTextEntryEmulation: true` there and `hot_restart` the app.
