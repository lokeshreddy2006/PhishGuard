import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phisguard_client/phisguard_client.dart';

import '../client.dart';

/// Injectable aggregated trends fetcher (overridden in tests).
final fetchTrendsSummaryProvider =
    Provider<Future<ScamTrendSummary> Function()>(
      (ref) =>
          () => client.trends.getTrendsSummary(),
    );

enum TrendsPhase { idle, loading, ready, error }

class TrendsState {
  const TrendsState({
    this.phase = TrendsPhase.idle,
    this.summary,
    this.errorMessage,
  });

  final TrendsPhase phase;
  final ScamTrendSummary? summary;
  final String? errorMessage;
}

class TrendsController extends Notifier<TrendsState> {
  @override
  TrendsState build() => const TrendsState();

  Future<void> refreshTrends() async {
    state = const TrendsState(phase: TrendsPhase.loading);
    try {
      final fetch = ref.read(fetchTrendsSummaryProvider);
      final summary = await fetch();
      if (!ref.mounted) return;
      state = TrendsState(phase: TrendsPhase.ready, summary: summary);
    } catch (_) {
      if (!ref.mounted) return;
      state = const TrendsState(
        phase: TrendsPhase.error,
        errorMessage:
            'Could not load aggregated trends from Serverpod. '
            'No counts are fabricated when the server is unavailable.',
      );
    }
  }
}

final trendsControllerProvider =
    NotifierProvider<TrendsController, TrendsState>(TrendsController.new);
