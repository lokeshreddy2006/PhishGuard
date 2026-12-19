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
import 'package:phisguard_client/src/protocol/protocol.dart' as _iozkx9ip;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../scans/evidence_item.dart' as _ih3b7w0q;
import '../scans/link_finding.dart' as _isli39he;
import '../scans/scan_status.dart' as _izgxg8c9;

/// Structured response returned to Flutter by the Serverpod scan endpoint.
abstract class ScanAnalysisResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ScanAnalysisResult._({
    required this.schemaVersion,
    required this.status,
    required this.summary,
    required this.evidenceItems,
    required this.linkFindings,
    required this.reviewNeeded,
    this.reviewCaseId,
    this.reviewQueueStatus,
    required this.analyzedAt,
    required this.n8nConfigured,
    this.errorCode,
  });

  factory ScanAnalysisResult({
    required String schemaVersion,
    required _izgxg8c9.ScanStatus status,
    required String summary,
    required List<_ih3b7w0q.EvidenceItem> evidenceItems,
    required List<_isli39he.LinkFinding> linkFindings,
    required bool reviewNeeded,
    String? reviewCaseId,
    String? reviewQueueStatus,
    required DateTime analyzedAt,
    required bool n8nConfigured,
    String? errorCode,
  }) = _ScanAnalysisResultImpl;

  factory ScanAnalysisResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return ScanAnalysisResult(
      schemaVersion: jsonSerialization['schemaVersion'] as String,
      status: _izgxg8c9.ScanStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      summary: jsonSerialization['summary'] as String,
      evidenceItems: _iozkx9ip.Protocol()
          .deserialize<List<_ih3b7w0q.EvidenceItem>>(
            jsonSerialization['evidenceItems'],
          ),
      linkFindings: _iozkx9ip.Protocol()
          .deserialize<List<_isli39he.LinkFinding>>(
            jsonSerialization['linkFindings'],
          ),
      reviewNeeded: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['reviewNeeded'],
      ),
      reviewCaseId: jsonSerialization['reviewCaseId'] as String?,
      reviewQueueStatus: jsonSerialization['reviewQueueStatus'] as String?,
      analyzedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['analyzedAt'],
      ),
      n8nConfigured: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['n8nConfigured'],
      ),
      errorCode: jsonSerialization['errorCode'] as String?,
    );
  }

  String schemaVersion;

  _izgxg8c9.ScanStatus status;

  String summary;

  List<_ih3b7w0q.EvidenceItem> evidenceItems;

  List<_isli39he.LinkFinding> linkFindings;

  bool reviewNeeded;

  String? reviewCaseId;

  String? reviewQueueStatus;

  DateTime analyzedAt;

  bool n8nConfigured;

  String? errorCode;

  /// Returns a shallow copy of this [ScanAnalysisResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ScanAnalysisResult copyWith({
    String? schemaVersion,
    _izgxg8c9.ScanStatus? status,
    String? summary,
    List<_ih3b7w0q.EvidenceItem>? evidenceItems,
    List<_isli39he.LinkFinding>? linkFindings,
    bool? reviewNeeded,
    String? reviewCaseId,
    String? reviewQueueStatus,
    DateTime? analyzedAt,
    bool? n8nConfigured,
    String? errorCode,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ScanAnalysisResult',
      'schemaVersion': schemaVersion,
      'status': status.toJson(),
      'summary': summary,
      'evidenceItems': evidenceItems.toJson(valueToJson: (v) => v.toJson()),
      'linkFindings': linkFindings.toJson(valueToJson: (v) => v.toJson()),
      'reviewNeeded': reviewNeeded,
      if (reviewCaseId != null) 'reviewCaseId': reviewCaseId,
      if (reviewQueueStatus != null) 'reviewQueueStatus': reviewQueueStatus,
      'analyzedAt': analyzedAt.toJson(),
      'n8nConfigured': n8nConfigured,
      if (errorCode != null) 'errorCode': errorCode,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ScanAnalysisResult',
      'schemaVersion': schemaVersion,
      'status': status.toJson(),
      'summary': summary,
      'evidenceItems': evidenceItems.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'linkFindings': linkFindings.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'reviewNeeded': reviewNeeded,
      if (reviewCaseId != null) 'reviewCaseId': reviewCaseId,
      if (reviewQueueStatus != null) 'reviewQueueStatus': reviewQueueStatus,
      'analyzedAt': analyzedAt.toJson(),
      'n8nConfigured': n8nConfigured,
      if (errorCode != null) 'errorCode': errorCode,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ScanAnalysisResultImpl extends ScanAnalysisResult {
  _ScanAnalysisResultImpl({
    required String schemaVersion,
    required _izgxg8c9.ScanStatus status,
    required String summary,
    required List<_ih3b7w0q.EvidenceItem> evidenceItems,
    required List<_isli39he.LinkFinding> linkFindings,
    required bool reviewNeeded,
    String? reviewCaseId,
    String? reviewQueueStatus,
    required DateTime analyzedAt,
    required bool n8nConfigured,
    String? errorCode,
  }) : super._(
         schemaVersion: schemaVersion,
         status: status,
         summary: summary,
         evidenceItems: evidenceItems,
         linkFindings: linkFindings,
         reviewNeeded: reviewNeeded,
         reviewCaseId: reviewCaseId,
         reviewQueueStatus: reviewQueueStatus,
         analyzedAt: analyzedAt,
         n8nConfigured: n8nConfigured,
         errorCode: errorCode,
       );

  /// Returns a shallow copy of this [ScanAnalysisResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ScanAnalysisResult copyWith({
    String? schemaVersion,
    _izgxg8c9.ScanStatus? status,
    String? summary,
    List<_ih3b7w0q.EvidenceItem>? evidenceItems,
    List<_isli39he.LinkFinding>? linkFindings,
    bool? reviewNeeded,
    Object? reviewCaseId = _Undefined,
    Object? reviewQueueStatus = _Undefined,
    DateTime? analyzedAt,
    bool? n8nConfigured,
    Object? errorCode = _Undefined,
  }) {
    return ScanAnalysisResult(
      schemaVersion: schemaVersion ?? this.schemaVersion,
      status: status ?? this.status,
      summary: summary ?? this.summary,
      evidenceItems:
          evidenceItems ??
          this.evidenceItems.map((e0) => e0.copyWith()).toList(),
      linkFindings:
          linkFindings ?? this.linkFindings.map((e0) => e0.copyWith()).toList(),
      reviewNeeded: reviewNeeded ?? this.reviewNeeded,
      reviewCaseId: reviewCaseId is String? ? reviewCaseId : this.reviewCaseId,
      reviewQueueStatus: reviewQueueStatus is String?
          ? reviewQueueStatus
          : this.reviewQueueStatus,
      analyzedAt: analyzedAt ?? this.analyzedAt,
      n8nConfigured: n8nConfigured ?? this.n8nConfigured,
      errorCode: errorCode is String? ? errorCode : this.errorCode,
    );
  }
}
