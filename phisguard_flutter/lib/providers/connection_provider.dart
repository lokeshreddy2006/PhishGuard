import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../client.dart';

enum StarterConnectionStatus { idle, checking, connected, unreachable }

/// Represents the health of the existing Serverpod starter `greeting.hello`
/// endpoint only. This is not a scam analysis endpoint.
class StarterConnectionState {
  const StarterConnectionState({
    this.status = StarterConnectionStatus.idle,
    this.detail,
  });

  final StarterConnectionStatus status;
  final String? detail;
}

/// Optional connectivity check callback (overridden in tests).
final starterPingProvider = Provider<Future<String> Function()>(
  (ref) => () async {
    final greeting = await client.greeting.hello('PhishGuard');
    return greeting.message;
  },
);

class ConnectionController extends Notifier<StarterConnectionState> {
  @override
  StarterConnectionState build() => const StarterConnectionState();

  /// Verifies the existing Serverpod starter endpoint without sending any user
  /// message content.
  Future<void> verifyStarterConnection() async {
    state = const StarterConnectionState(
      status: StarterConnectionStatus.checking,
      detail: 'Checking Serverpod starter endpoint...',
    );
    try {
      final ping = ref.read(starterPingProvider);
      final response = await ping();
      if (!ref.mounted) return;
      state = StarterConnectionState(
        status: StarterConnectionStatus.connected,
        detail: 'Starter server responded: $response',
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = const StarterConnectionState(
        status: StarterConnectionStatus.unreachable,
        detail:
            'Serverpod backend is not currently reachable. UI preview still '
            'works offline in Phase 1.',
      );
    }
  }
}

final connectionControllerProvider =
    NotifierProvider<ConnectionController, StarterConnectionState>(
      ConnectionController.new,
    );
