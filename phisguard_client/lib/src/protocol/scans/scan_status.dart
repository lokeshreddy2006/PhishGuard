/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Lifecycle status for a PhishGuard message scan or review case.
enum ScanStatus implements _isc.SerializableModel {
  /// n8n returned a valid schema v1 analysis result.
  analysisCompleted,

  /// n8n is not configured, unreachable, timed out, or returned invalid output.
  analysisUnavailable,

  /// n8n flagged the message as ambiguous and requiring human review.
  needsHumanReview,

  /// An authorized reviewer recorded a final decision for the queued case.
  reviewCompleted;

  static ScanStatus fromJson(String name) {
    switch (name) {
      case 'analysisCompleted':
        return ScanStatus.analysisCompleted;
      case 'analysisUnavailable':
        return ScanStatus.analysisUnavailable;
      case 'needsHumanReview':
        return ScanStatus.needsHumanReview;
      case 'reviewCompleted':
        return ScanStatus.reviewCompleted;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "ScanStatus"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
