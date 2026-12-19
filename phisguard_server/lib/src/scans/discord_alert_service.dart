import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../generated/protocol.dart';

/// Configuration for forwarding sanitized review-escalation metadata to the
/// n8n Discord alert workflow (`n8n/workflows/phishguard_discord_alert_v1.json`).
class DiscordAlertConfig {
  const DiscordAlertConfig({
    this.webhookUrl,
    this.authToken,
    this.timeout = const Duration(seconds: 3),
  });

  final String? webhookUrl;
  final String? authToken;
  final Duration timeout;

  bool get isConfigured {
    final raw = webhookUrl?.trim();
    if (raw == null || raw.isEmpty) return false;
    final uri = Uri.tryParse(raw);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  factory DiscordAlertConfig.fromServer({
    Map<String, String>? environment,
    String? Function(String key)? passwordLookup,
  }) {
    final env = environment ?? Platform.environment;

    String? pick(String envKey, String passwordKey) {
      final fromEnv = env[envKey]?.trim();
      if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
      final fromPw = passwordLookup?.call(passwordKey)?.trim();
      if (fromPw != null && fromPw.isNotEmpty) return fromPw;
      return null;
    }

    return DiscordAlertConfig(
      webhookUrl: pick(
        'PHISHGUARD_DISCORD_ALERT_WEBHOOK_URL',
        'discordAlertWebhookUrl',
      ),
      authToken: pick('PHISHGUARD_N8N_AUTH_TOKEN', 'n8nAuthToken'),
    );
  }
}

class DiscordAlertResult {
  const DiscordAlertResult({
    required this.sent,
    this.reason,
  });

  final bool sent;
  final String? reason;
}

abstract interface class DiscordHttpTransport {
  Future<int> postJson({
    required Uri uri,
    required Map<String, String> headers,
    required String body,
    required Duration timeout,
  });
}

class IoDiscordHttpTransport implements DiscordHttpTransport {
  const IoDiscordHttpTransport();

  @override
  Future<int> postJson({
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
      await response.drain<void>().timeout(timeout);
      return response.statusCode;
    } finally {
      client.close(force: true);
    }
  }
}

/// Best-effort Discord escalation notifier.
///
/// Sends ONLY allowlisted metadata (`caseId`, `channel`, `status`,
/// `isSynthetic`). Never throws or breaks the scan/queue operation.
class DiscordAlertService {
  const DiscordAlertService({
    required this.config,
    this.transport = const IoDiscordHttpTransport(),
  });

  final DiscordAlertConfig config;
  final DiscordHttpTransport transport;

  Future<DiscordAlertResult> notifyReviewQueued({
    required String caseId,
    required ScanChannel channel,
    required bool isSynthetic,
  }) async {
    if (!config.isConfigured) {
      return const DiscordAlertResult(
        sent: false,
        reason: 'discord_alert_not_configured',
      );
    }

    final payload = <String, Object>{
      'caseId': caseId,
      'channel': channel.name,
      'status': 'needs_human_review',
      'isSynthetic': isSynthetic,
    };

    final headers = <String, String>{
      HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8',
      if (config.authToken != null && config.authToken!.trim().isNotEmpty)
        HttpHeaders.authorizationHeader: 'Bearer ${config.authToken!.trim()}',
    };

    try {
      final status = await transport.postJson(
        uri: Uri.parse(config.webhookUrl!.trim()),
        headers: headers,
        body: jsonEncode(payload),
        timeout: config.timeout,
      );
      if (status >= 200 && status < 300) {
        return const DiscordAlertResult(sent: true);
      }
      return DiscordAlertResult(sent: false, reason: 'http_$status');
    } on TimeoutException {
      return const DiscordAlertResult(sent: false, reason: 'timeout');
    } catch (_) {
      return const DiscordAlertResult(sent: false, reason: 'network_error');
    }
  }
}
