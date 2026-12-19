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
import '../scans/scan_channel.dart' as _ieg90w3i;

/// Aggregated count of escalated review cases for a single channel.
abstract class ChannelTrendBucket
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ChannelTrendBucket._({
    required this.channel,
    required this.count,
  });

  factory ChannelTrendBucket({
    required _ieg90w3i.ScanChannel channel,
    required int count,
  }) = _ChannelTrendBucketImpl;

  factory ChannelTrendBucket.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChannelTrendBucket(
      channel: _ieg90w3i.ScanChannel.fromJson(
        (jsonSerialization['channel'] as String),
      ),
      count: jsonSerialization['count'] as int,
    );
  }

  _ieg90w3i.ScanChannel channel;

  int count;

  /// Returns a shallow copy of this [ChannelTrendBucket]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ChannelTrendBucket copyWith({
    _ieg90w3i.ScanChannel? channel,
    int? count,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChannelTrendBucket',
      'channel': channel.toJson(),
      'count': count,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChannelTrendBucket',
      'channel': channel.toJson(),
      'count': count,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ChannelTrendBucketImpl extends ChannelTrendBucket {
  _ChannelTrendBucketImpl({
    required _ieg90w3i.ScanChannel channel,
    required int count,
  }) : super._(
         channel: channel,
         count: count,
       );

  /// Returns a shallow copy of this [ChannelTrendBucket]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ChannelTrendBucket copyWith({
    _ieg90w3i.ScanChannel? channel,
    int? count,
  }) {
    return ChannelTrendBucket(
      channel: channel ?? this.channel,
      count: count ?? this.count,
    );
  }
}
