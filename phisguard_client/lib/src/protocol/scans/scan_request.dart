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

/// Transient scan request forwarded from Flutter to Serverpod and n8n.
/// Raw message text is not stored in PostgreSQL for standard scans.
abstract class ScanRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ScanRequest._({
    required this.channel,
    required this.messageText,
    this.senderDisplay,
    this.senderEmail,
    this.subject,
    this.targetUrl,
    required this.isSynthetic,
  });

  factory ScanRequest({
    required _ieg90w3i.ScanChannel channel,
    required String messageText,
    String? senderDisplay,
    String? senderEmail,
    String? subject,
    String? targetUrl,
    required bool isSynthetic,
  }) = _ScanRequestImpl;

  factory ScanRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return ScanRequest(
      channel: _ieg90w3i.ScanChannel.fromJson(
        (jsonSerialization['channel'] as String),
      ),
      messageText: jsonSerialization['messageText'] as String,
      senderDisplay: jsonSerialization['senderDisplay'] as String?,
      senderEmail: jsonSerialization['senderEmail'] as String?,
      subject: jsonSerialization['subject'] as String?,
      targetUrl: jsonSerialization['targetUrl'] as String?,
      isSynthetic: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isSynthetic'],
      ),
    );
  }

  _ieg90w3i.ScanChannel channel;

  String messageText;

  String? senderDisplay;

  String? senderEmail;

  String? subject;

  String? targetUrl;

  bool isSynthetic;

  /// Returns a shallow copy of this [ScanRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ScanRequest copyWith({
    _ieg90w3i.ScanChannel? channel,
    String? messageText,
    String? senderDisplay,
    String? senderEmail,
    String? subject,
    String? targetUrl,
    bool? isSynthetic,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ScanRequest',
      'channel': channel.toJson(),
      'messageText': messageText,
      if (senderDisplay != null) 'senderDisplay': senderDisplay,
      if (senderEmail != null) 'senderEmail': senderEmail,
      if (subject != null) 'subject': subject,
      if (targetUrl != null) 'targetUrl': targetUrl,
      'isSynthetic': isSynthetic,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ScanRequest',
      'channel': channel.toJson(),
      'messageText': messageText,
      if (senderDisplay != null) 'senderDisplay': senderDisplay,
      if (senderEmail != null) 'senderEmail': senderEmail,
      if (subject != null) 'subject': subject,
      if (targetUrl != null) 'targetUrl': targetUrl,
      'isSynthetic': isSynthetic,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ScanRequestImpl extends ScanRequest {
  _ScanRequestImpl({
    required _ieg90w3i.ScanChannel channel,
    required String messageText,
    String? senderDisplay,
    String? senderEmail,
    String? subject,
    String? targetUrl,
    required bool isSynthetic,
  }) : super._(
         channel: channel,
         messageText: messageText,
         senderDisplay: senderDisplay,
         senderEmail: senderEmail,
         subject: subject,
         targetUrl: targetUrl,
         isSynthetic: isSynthetic,
       );

  /// Returns a shallow copy of this [ScanRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ScanRequest copyWith({
    _ieg90w3i.ScanChannel? channel,
    String? messageText,
    Object? senderDisplay = _Undefined,
    Object? senderEmail = _Undefined,
    Object? subject = _Undefined,
    Object? targetUrl = _Undefined,
    bool? isSynthetic,
  }) {
    return ScanRequest(
      channel: channel ?? this.channel,
      messageText: messageText ?? this.messageText,
      senderDisplay: senderDisplay is String?
          ? senderDisplay
          : this.senderDisplay,
      senderEmail: senderEmail is String? ? senderEmail : this.senderEmail,
      subject: subject is String? ? subject : this.subject,
      targetUrl: targetUrl is String? ? targetUrl : this.targetUrl,
      isSynthetic: isSynthetic ?? this.isSynthetic,
    );
  }
}
