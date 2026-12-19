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
import '../scans/evidence_severity.dart' as _ig5r1qkw;

/// Individual finding returned by the n8n scam-detection workflow.
abstract class EvidenceItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  EvidenceItem._({
    required this.code,
    required this.label,
    required this.detail,
    required this.severity,
    required this.source,
  });

  factory EvidenceItem({
    required String code,
    required String label,
    required String detail,
    required _ig5r1qkw.EvidenceSeverity severity,
    required String source,
  }) = _EvidenceItemImpl;

  factory EvidenceItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return EvidenceItem(
      code: jsonSerialization['code'] as String,
      label: jsonSerialization['label'] as String,
      detail: jsonSerialization['detail'] as String,
      severity: _ig5r1qkw.EvidenceSeverity.fromJson(
        (jsonSerialization['severity'] as String),
      ),
      source: jsonSerialization['source'] as String,
    );
  }

  String code;

  String label;

  String detail;

  _ig5r1qkw.EvidenceSeverity severity;

  String source;

  /// Returns a shallow copy of this [EvidenceItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  EvidenceItem copyWith({
    String? code,
    String? label,
    String? detail,
    _ig5r1qkw.EvidenceSeverity? severity,
    String? source,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EvidenceItem',
      'code': code,
      'label': label,
      'detail': detail,
      'severity': severity.toJson(),
      'source': source,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EvidenceItem',
      'code': code,
      'label': label,
      'detail': detail,
      'severity': severity.toJson(),
      'source': source,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _EvidenceItemImpl extends EvidenceItem {
  _EvidenceItemImpl({
    required String code,
    required String label,
    required String detail,
    required _ig5r1qkw.EvidenceSeverity severity,
    required String source,
  }) : super._(
         code: code,
         label: label,
         detail: detail,
         severity: severity,
         source: source,
       );

  /// Returns a shallow copy of this [EvidenceItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  EvidenceItem copyWith({
    String? code,
    String? label,
    String? detail,
    _ig5r1qkw.EvidenceSeverity? severity,
    String? source,
  }) {
    return EvidenceItem(
      code: code ?? this.code,
      label: label ?? this.label,
      detail: detail ?? this.detail,
      severity: severity ?? this.severity,
      source: source ?? this.source,
    );
  }
}
