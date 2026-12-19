import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../generated/protocol.dart';
import 'scan_validation.dart';

/// Current Serverpod ↔ n8n JSON payload schema version.
const String kN8nSchemaVersion = '1.0';

/// Runtime configuration for connecting Serverpod to the n8n detection workflow.
class N8nConfig {
  const N8nConfig({
    this.webhookUrl,
    this.authToken,
    this.timeout = const Duration(milliseconds: 8000),
  });

  final String? webhookUrl;
  final String? authToken;
  final Duration timeout;

  /// True only when a valid http(s) webhook URL is present.
  bool get isConfigured {
    final raw = webhookUrl?.trim();
    if (raw == null || raw.isEmpty) return false;
    final uri = Uri.tryParse(raw);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  /// Loads configuration strictly from server-side environment variables or
  /// Serverpod password keys (never hardcoded in source control).
  factory N8nConfig.fromServer({
    Map<String, String>? environment,
    String? Function(String key)? passwordLookup,
  }) {
    final env = environment ?? Platform.environment;

    String? pick(String envKey, String passwordKey) {
      final fromEnv = env[envKey]?.trim();
      if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
      final fromPasswords = passwordLookup?.call(passwordKey)?.trim();
      if (fromPasswords != null && fromPasswords.isNotEmpty) {
        return fromPasswords;
      }
      return null;
    }

    final rawTimeout = int.tryParse(env['PHISHGUARD_N8N_TIMEOUT_MS'] ?? '');
    final clampedMs = (rawTimeout ?? 8000).clamp(1000, 30000);

    return N8nConfig(
      webhookUrl: pick('PHISHGUARD_N8N_WEBHOOK_URL', 'n8nWebhookUrl'),
      authToken: pick('PHISHGUARD_N8N_AUTH_TOKEN', 'n8nAuthToken'),
      timeout: Duration(milliseconds: clampedMs),
    );
  }
}

/// Minimal HTTP response wrapper so transports can be mocked in unit tests.
class N8nHttpResponse {
  const N8nHttpResponse({
    required this.statusCode,
    required this.body,
  });

  final int statusCode;
  final String body;
}

/// Abstract HTTP transport for forwarding JSON requests to n8n.
abstract interface class N8nHttpTransport {
  Future<N8nHttpResponse> postJson({
    required Uri uri,
    required Map<String, String> headers,
    required String body,
    required Duration timeout,
  });
}

/// Default `dart:io` HTTP transport (zero external package additions needed).
class IoN8nHttpTransport implements N8nHttpTransport {
  const IoN8nHttpTransport();

  @override
  Future<N8nHttpResponse> postJson({
    required Uri uri,
    required Map<String, String> headers,
    required String body,
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.postUrl(uri).timeout(timeout);
      for (final entry in headers.entries) {
        request.headers.set(entry.key, entry.value);
      }
      final encoded = utf8.encode(body);
      request.contentLength = encoded.length;
      request.add(encoded);

      final response = await request.close().timeout(timeout);
      final responseBody = await utf8.decoder
          .bind(response)
          .join()
          .timeout(timeout);

      return N8nHttpResponse(
        statusCode: response.statusCode,
        body: responseBody,
      );
    } finally {
      client.close(force: true);
    }
  }
}

/// Outcome returned by [N8nIntegrationService.analyze] including an optional
/// workflow-provided review reason when escalation is required.
class N8nAnalysisOutcome {
  const N8nAnalysisOutcome({
    required this.result,
    this.reviewReason,
  });

  final ScanAnalysisResult result;
  final String? reviewReason;
}

/// Forwards validated scan requests to n8n and strictly parses responses.
///
/// Never runs local AI/threat-intelligence heuristics and never fabricates
/// risk scores or safety verdicts when n8n is unconfigured or fails.
class N8nIntegrationService {
  const N8nIntegrationService({
    required this.config,
    this.transport = const IoN8nHttpTransport(),
  });

  final N8nConfig config;
  final N8nHttpTransport transport;

  Future<N8nAnalysisOutcome> analyze({
    required ScanRequest request,
    required String requestId,
    DateTime? now,
  }) async {
    final timestamp = (now ?? DateTime.now()).toUtc();

    if (!config.isConfigured) {
      return N8nAnalysisOutcome(
        result: _unavailable(
          now: timestamp,
          n8nConfigured: false,
          errorCode: 'n8n_not_configured',
          summary:
              'Automated analysis is unavailable because the n8n detection '
              'workflow URL is not configured on the server yet. No threat '
              'checks were performed and this message has not been verified '
              'as safe.',
        ),
      );
    }

    final uri = Uri.parse(config.webhookUrl!.trim());
    final headers = <String, String>{
      HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8',
      HttpHeaders.acceptHeader: 'application/json',
      'X-PhishGuard-Schema-Version': kN8nSchemaVersion,
      if (config.authToken != null && config.authToken!.trim().isNotEmpty)
        HttpHeaders.authorizationHeader: 'Bearer ${config.authToken!.trim()}',
    };

    final payload = <String, Object?>{
      'schemaVersion': kN8nSchemaVersion,
      'requestId': requestId,
      'requestedAt': timestamp.toIso8601String(),
      'isSynthetic': request.isSynthetic,
      'channel': request.channel.name,
      'messageText': request.messageText,
      'sender': <String, Object?>{
        'display': request.senderDisplay,
        'email': request.senderEmail,
      },
      'subject': request.subject,
      'targetUrl': request.targetUrl,
    };

    N8nHttpResponse response;
    try {
      response = await transport.postJson(
        uri: uri,
        headers: headers,
        body: jsonEncode(payload),
        timeout: config.timeout,
      );
    } on TimeoutException {
      return N8nAnalysisOutcome(
        result: _unavailable(
          now: timestamp,
          n8nConfigured: true,
          errorCode: 'n8n_timeout',
          summary:
              'The n8n analysis workflow timed out before returning a result. '
              'No threat score was generated; please try again later.',
        ),
      );
    } on SocketException {
      return N8nAnalysisOutcome(
        result: _unavailable(
          now: timestamp,
          n8nConfigured: true,
          errorCode: 'n8n_network_error',
          summary:
              'Could not reach the configured n8n analysis workflow. '
              'Threat-intelligence and AI checks remain unknown.',
        ),
      );
    } on HttpException {
      return N8nAnalysisOutcome(
        result: _unavailable(
          now: timestamp,
          n8nConfigured: true,
          errorCode: 'n8n_network_error',
          summary:
              'A network error occurred while contacting the n8n workflow. '
              'No safety conclusion can be made.',
        ),
      );
    } catch (_) {
      return N8nAnalysisOutcome(
        result: _unavailable(
          now: timestamp,
          n8nConfigured: true,
          errorCode: 'n8n_network_error',
          summary:
              'Unexpected transport error while calling the n8n workflow. '
              'No analysis result was produced.',
        ),
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      return N8nAnalysisOutcome(
        result: _unavailable(
          now: timestamp,
          n8nConfigured: true,
          errorCode: 'n8n_http_error',
          summary:
              'The n8n analysis workflow returned an error response '
              '(HTTP ${response.statusCode}). No threat checks could be '
              'completed.',
        ),
      );
    }

    return parseResponse(response.body, now: timestamp);
  }

  /// Strictly validates and parses the JSON body returned by n8n.
  N8nAnalysisOutcome parseResponse(String rawBody, {required DateTime now}) {
    Object? decoded;
    try {
      decoded = jsonDecode(rawBody);
    } catch (_) {
      return N8nAnalysisOutcome(
        result: _unavailable(
          now: now,
          n8nConfigured: true,
          errorCode: 'n8n_invalid_response',
          summary:
              'The n8n workflow returned invalid JSON. Analysis could not be '
              'completed.',
        ),
      );
    }

    if (decoded is! Map) {
      return N8nAnalysisOutcome(
        result: _unavailable(
          now: now,
          n8nConfigured: true,
          errorCode: 'n8n_invalid_response',
          summary:
              'The n8n workflow returned an unexpected response format. '
              'Analysis could not be completed.',
        ),
      );
    }

    final map = Map<String, Object?>.from(decoded);
    final schemaVersion = map['schemaVersion'];
    if (schemaVersion != kN8nSchemaVersion) {
      return N8nAnalysisOutcome(
        result: _unavailable(
          now: now,
          n8nConfigured: true,
          errorCode: 'n8n_schema_mismatch',
          summary:
              'The n8n workflow returned an unsupported schema version. '
              'Expected "$kN8nSchemaVersion".',
        ),
      );
    }

    final rawStatus = map['status'];
    final status = _parseStatus(rawStatus);
    if (status == null) {
      return N8nAnalysisOutcome(
        result: _unavailable(
          now: now,
          n8nConfigured: true,
          errorCode: 'n8n_schema_mismatch',
          summary:
              'The n8n workflow returned an unrecognized analysis status. '
              'Results cannot be trusted until the workflow matches schema '
              'v$kN8nSchemaVersion.',
        ),
      );
    }

    final summary = map['summary'];
    final reviewNeeded = map['reviewNeeded'];
    if (summary is! String || summary.trim().isEmpty || reviewNeeded is! bool) {
      return N8nAnalysisOutcome(
        result: _unavailable(
          now: now,
          n8nConfigured: true,
          errorCode: 'n8n_schema_mismatch',
          summary:
              'The n8n workflow response is missing required fields '
              '(summary or reviewNeeded).',
        ),
      );
    }

    final evidenceItems = _parseEvidenceItems(map['evidenceItems']);
    final linkFindings = _parseLinkFindings(map['linkFindings']);
    final effectiveReviewNeeded =
        reviewNeeded || status == ScanStatus.needsHumanReview;
    final effectiveStatus = status == ScanStatus.analysisUnavailable
        ? ScanStatus.analysisUnavailable
        : (effectiveReviewNeeded
              ? ScanStatus.needsHumanReview
              : ScanStatus.analysisCompleted);

    final rawReason = map['reviewReason'];
    final reviewReason = rawReason is String && rawReason.trim().isNotEmpty
        ? ScanValidation.clampText(
            rawReason,
            ScanValidation.maxReviewReasonLength,
          )
        : (effectiveReviewNeeded
              ? 'Flagged as unclear by the n8n workflow; human review requested.'
              : null);

    return N8nAnalysisOutcome(
      reviewReason: reviewReason,
      result: ScanAnalysisResult(
        schemaVersion: kN8nSchemaVersion,
        status: effectiveStatus,
        summary: ScanValidation.clampText(summary, 1500),
        evidenceItems: evidenceItems,
        linkFindings: linkFindings,
        reviewNeeded: effectiveStatus == ScanStatus.needsHumanReview,
        reviewCaseId: null,
        reviewQueueStatus: effectiveStatus == ScanStatus.needsHumanReview
            ? 'pending_persistence'
            : 'not_needed',
        analyzedAt: now,
        n8nConfigured: true,
        errorCode: effectiveStatus == ScanStatus.analysisUnavailable
            ? 'n8n_workflow_unavailable'
            : null,
      ),
    );
  }

  static ScanStatus? _parseStatus(Object? raw) {
    return switch (raw) {
      'analysis_completed' => ScanStatus.analysisCompleted,
      'needs_human_review' => ScanStatus.needsHumanReview,
      'analysis_unavailable' => ScanStatus.analysisUnavailable,
      _ => null,
    };
  }

  static List<EvidenceItem> _parseEvidenceItems(Object? raw) {
    if (raw is! List) return const [];
    final items = <EvidenceItem>[];
    for (final entry in raw.take(30)) {
      if (entry is! Map) continue;
      final map = Map<String, Object?>.from(entry);
      final label = map['label'];
      final detail = map['detail'];
      if (label is! String || detail is! String) continue;
      items.add(
        EvidenceItem(
          code: _stringOr(map['code'], 'finding'),
          label: ScanValidation.clampText(label, 120),
          detail: ScanValidation.clampText(detail, 500),
          severity: _parseSeverity(map['severity']),
          source: _stringOr(map['source'], 'unknown'),
        ),
      );
    }
    return items;
  }

  static List<LinkFinding> _parseLinkFindings(Object? raw) {
    if (raw is! List) return const [];
    final findings = <LinkFinding>[];
    for (final entry in raw.take(25)) {
      if (entry is! Map) continue;
      final map = Map<String, Object?>.from(entry);
      final rawUrl = map['url'] ?? map['defangedUrl'];
      if (rawUrl is! String || rawUrl.trim().isEmpty) continue;
      findings.add(
        LinkFinding(
          defangedUrl: ScanValidation.defangUrl(
            ScanValidation.clampText(rawUrl, ScanValidation.maxUrlLength),
          ),
          reputationStatus: _parseReputation(map['reputationStatus']),
          source: _stringOr(map['source'], 'unknown'),
          detail: ScanValidation.clampText(
            _stringOr(
              map['detail'],
              'Threat-intelligence reputation data is unknown.',
            ),
            400,
          ),
        ),
      );
    }
    return findings;
  }

  static EvidenceSeverity _parseSeverity(Object? raw) {
    return switch (raw) {
      'info' => EvidenceSeverity.info,
      'caution' => EvidenceSeverity.caution,
      'warning' => EvidenceSeverity.warning,
      _ => EvidenceSeverity.unknown,
    };
  }

  static ReputationStatus _parseReputation(Object? raw) {
    return switch (raw) {
      'flagged' => ReputationStatus.flagged,
      'suspicious' => ReputationStatus.suspicious,
      'no_known_issue' || 'noKnownIssue' => ReputationStatus.noKnownIssue,
      _ => ReputationStatus.unknown,
    };
  }

  static String _stringOr(Object? value, String fallback) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return fallback;
  }

  static ScanAnalysisResult _unavailable({
    required DateTime now,
    required bool n8nConfigured,
    required String errorCode,
    required String summary,
  }) {
    return ScanAnalysisResult(
      schemaVersion: kN8nSchemaVersion,
      status: ScanStatus.analysisUnavailable,
      summary: summary,
      evidenceItems: const [],
      linkFindings: const [],
      reviewNeeded: false,
      reviewCaseId: null,
      reviewQueueStatus: 'not_needed',
      analyzedAt: now,
      n8nConfigured: n8nConfigured,
      errorCode: errorCode,
    );
  }
}
