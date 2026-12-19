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
import '../trends/channel_trend_bucket.dart' as _ipehrb6w;

/// Aggregated, privacy-safe community trend counts derived from `human_review_case`.
/// Contains counts only — never raw messages, excerpts, URLs, or user IDs.
abstract class ScamTrendSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ScamTrendSummary._({
    required this.totalEscalatedCases,
    required this.syntheticCases,
    required this.realCases,
    required this.pendingCases,
    required this.completedCases,
    required this.confirmedScamCases,
    required this.inconclusiveCases,
    required this.noThreatObservedCases,
    required this.channelBuckets,
    required this.dataNotice,
    required this.generatedAt,
  });

  factory ScamTrendSummary({
    required int totalEscalatedCases,
    required int syntheticCases,
    required int realCases,
    required int pendingCases,
    required int completedCases,
    required int confirmedScamCases,
    required int inconclusiveCases,
    required int noThreatObservedCases,
    required List<_ipehrb6w.ChannelTrendBucket> channelBuckets,
    required String dataNotice,
    required DateTime generatedAt,
  }) = _ScamTrendSummaryImpl;

  factory ScamTrendSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return ScamTrendSummary(
      totalEscalatedCases: jsonSerialization['totalEscalatedCases'] as int,
      syntheticCases: jsonSerialization['syntheticCases'] as int,
      realCases: jsonSerialization['realCases'] as int,
      pendingCases: jsonSerialization['pendingCases'] as int,
      completedCases: jsonSerialization['completedCases'] as int,
      confirmedScamCases: jsonSerialization['confirmedScamCases'] as int,
      inconclusiveCases: jsonSerialization['inconclusiveCases'] as int,
      noThreatObservedCases: jsonSerialization['noThreatObservedCases'] as int,
      channelBuckets: _iozkx9ip.Protocol()
          .deserialize<List<_ipehrb6w.ChannelTrendBucket>>(
            jsonSerialization['channelBuckets'],
          ),
      dataNotice: jsonSerialization['dataNotice'] as String,
      generatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['generatedAt'],
      ),
    );
  }

  int totalEscalatedCases;

  int syntheticCases;

  int realCases;

  int pendingCases;

  int completedCases;

  int confirmedScamCases;

  int inconclusiveCases;

  int noThreatObservedCases;

  List<_ipehrb6w.ChannelTrendBucket> channelBuckets;

  String dataNotice;

  DateTime generatedAt;

  /// Returns a shallow copy of this [ScamTrendSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ScamTrendSummary copyWith({
    int? totalEscalatedCases,
    int? syntheticCases,
    int? realCases,
    int? pendingCases,
    int? completedCases,
    int? confirmedScamCases,
    int? inconclusiveCases,
    int? noThreatObservedCases,
    List<_ipehrb6w.ChannelTrendBucket>? channelBuckets,
    String? dataNotice,
    DateTime? generatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ScamTrendSummary',
      'totalEscalatedCases': totalEscalatedCases,
      'syntheticCases': syntheticCases,
      'realCases': realCases,
      'pendingCases': pendingCases,
      'completedCases': completedCases,
      'confirmedScamCases': confirmedScamCases,
      'inconclusiveCases': inconclusiveCases,
      'noThreatObservedCases': noThreatObservedCases,
      'channelBuckets': channelBuckets.toJson(valueToJson: (v) => v.toJson()),
      'dataNotice': dataNotice,
      'generatedAt': generatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ScamTrendSummary',
      'totalEscalatedCases': totalEscalatedCases,
      'syntheticCases': syntheticCases,
      'realCases': realCases,
      'pendingCases': pendingCases,
      'completedCases': completedCases,
      'confirmedScamCases': confirmedScamCases,
      'inconclusiveCases': inconclusiveCases,
      'noThreatObservedCases': noThreatObservedCases,
      'channelBuckets': channelBuckets.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'dataNotice': dataNotice,
      'generatedAt': generatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ScamTrendSummaryImpl extends ScamTrendSummary {
  _ScamTrendSummaryImpl({
    required int totalEscalatedCases,
    required int syntheticCases,
    required int realCases,
    required int pendingCases,
    required int completedCases,
    required int confirmedScamCases,
    required int inconclusiveCases,
    required int noThreatObservedCases,
    required List<_ipehrb6w.ChannelTrendBucket> channelBuckets,
    required String dataNotice,
    required DateTime generatedAt,
  }) : super._(
         totalEscalatedCases: totalEscalatedCases,
         syntheticCases: syntheticCases,
         realCases: realCases,
         pendingCases: pendingCases,
         completedCases: completedCases,
         confirmedScamCases: confirmedScamCases,
         inconclusiveCases: inconclusiveCases,
         noThreatObservedCases: noThreatObservedCases,
         channelBuckets: channelBuckets,
         dataNotice: dataNotice,
         generatedAt: generatedAt,
       );

  /// Returns a shallow copy of this [ScamTrendSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ScamTrendSummary copyWith({
    int? totalEscalatedCases,
    int? syntheticCases,
    int? realCases,
    int? pendingCases,
    int? completedCases,
    int? confirmedScamCases,
    int? inconclusiveCases,
    int? noThreatObservedCases,
    List<_ipehrb6w.ChannelTrendBucket>? channelBuckets,
    String? dataNotice,
    DateTime? generatedAt,
  }) {
    return ScamTrendSummary(
      totalEscalatedCases: totalEscalatedCases ?? this.totalEscalatedCases,
      syntheticCases: syntheticCases ?? this.syntheticCases,
      realCases: realCases ?? this.realCases,
      pendingCases: pendingCases ?? this.pendingCases,
      completedCases: completedCases ?? this.completedCases,
      confirmedScamCases: confirmedScamCases ?? this.confirmedScamCases,
      inconclusiveCases: inconclusiveCases ?? this.inconclusiveCases,
      noThreatObservedCases:
          noThreatObservedCases ?? this.noThreatObservedCases,
      channelBuckets:
          channelBuckets ??
          this.channelBuckets.map((e0) => e0.copyWith()).toList(),
      dataNotice: dataNotice ?? this.dataNotice,
      generatedAt: generatedAt ?? this.generatedAt,
    );
  }
}
