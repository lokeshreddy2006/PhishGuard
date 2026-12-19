import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phisguard_client/phisguard_client.dart';

import '../client.dart';

/// Injectable scan submission callback backed by the generated Serverpod client.
///
/// Overridden in automated tests with clearly marked mocks; in production it
/// calls `client.scan.submitScan(request)` directly.
final submitScanProvider =
    Provider<Future<ScanAnalysisResult> Function(ScanRequest request)>(
      (ref) =>
          (request) => client.scan.submitScan(request),
    );
