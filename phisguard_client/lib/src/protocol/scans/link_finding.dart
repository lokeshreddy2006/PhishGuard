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
import '../scans/reputation_status.dart' as _iurrx5cg;

/// Safe, non-clickable link reputation finding.
abstract class LinkFinding
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LinkFinding._({
    required this.defangedUrl,
    required this.reputationStatus,
    required this.source,
    required this.detail,
  });

  factory LinkFinding({
    required String defangedUrl,
    required _iurrx5cg.ReputationStatus reputationStatus,
    required String source,
    required String detail,
  }) = _LinkFindingImpl;

  factory LinkFinding.fromJson(Map<String, dynamic> jsonSerialization) {
    return LinkFinding(
      defangedUrl: jsonSerialization['defangedUrl'] as String,
      reputationStatus: _iurrx5cg.ReputationStatus.fromJson(
        (jsonSerialization['reputationStatus'] as String),
      ),
      source: jsonSerialization['source'] as String,
      detail: jsonSerialization['detail'] as String,
    );
  }

  String defangedUrl;

  _iurrx5cg.ReputationStatus reputationStatus;

  String source;

  String detail;

  /// Returns a shallow copy of this [LinkFinding]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LinkFinding copyWith({
    String? defangedUrl,
    _iurrx5cg.ReputationStatus? reputationStatus,
    String? source,
    String? detail,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LinkFinding',
      'defangedUrl': defangedUrl,
      'reputationStatus': reputationStatus.toJson(),
      'source': source,
      'detail': detail,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LinkFinding',
      'defangedUrl': defangedUrl,
      'reputationStatus': reputationStatus.toJson(),
      'source': source,
      'detail': detail,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _LinkFindingImpl extends LinkFinding {
  _LinkFindingImpl({
    required String defangedUrl,
    required _iurrx5cg.ReputationStatus reputationStatus,
    required String source,
    required String detail,
  }) : super._(
         defangedUrl: defangedUrl,
         reputationStatus: reputationStatus,
         source: source,
         detail: detail,
       );

  /// Returns a shallow copy of this [LinkFinding]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LinkFinding copyWith({
    String? defangedUrl,
    _iurrx5cg.ReputationStatus? reputationStatus,
    String? source,
    String? detail,
  }) {
    return LinkFinding(
      defangedUrl: defangedUrl ?? this.defangedUrl,
      reputationStatus: reputationStatus ?? this.reputationStatus,
      source: source ?? this.source,
      detail: detail ?? this.detail,
    );
  }
}
