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

/// Transient result returned by the Serverpod Gnani AI voice proxy.
abstract class VoiceTranscriptionResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  VoiceTranscriptionResult._({
    required this.status,
    required this.transcript,
    this.languageCode,
    this.errorCode,
    required this.message,
    required this.providerConfigured,
  });

  factory VoiceTranscriptionResult({
    required String status,
    required String transcript,
    String? languageCode,
    String? errorCode,
    required String message,
    required bool providerConfigured,
  }) = _VoiceTranscriptionResultImpl;

  factory VoiceTranscriptionResult.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return VoiceTranscriptionResult(
      status: jsonSerialization['status'] as String,
      transcript: jsonSerialization['transcript'] as String,
      languageCode: jsonSerialization['languageCode'] as String?,
      errorCode: jsonSerialization['errorCode'] as String?,
      message: jsonSerialization['message'] as String,
      providerConfigured: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['providerConfigured'],
      ),
    );
  }

  String status;

  String transcript;

  String? languageCode;

  String? errorCode;

  String message;

  bool providerConfigured;

  /// Returns a shallow copy of this [VoiceTranscriptionResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  VoiceTranscriptionResult copyWith({
    String? status,
    String? transcript,
    String? languageCode,
    String? errorCode,
    String? message,
    bool? providerConfigured,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VoiceTranscriptionResult',
      'status': status,
      'transcript': transcript,
      if (languageCode != null) 'languageCode': languageCode,
      if (errorCode != null) 'errorCode': errorCode,
      'message': message,
      'providerConfigured': providerConfigured,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VoiceTranscriptionResult',
      'status': status,
      'transcript': transcript,
      if (languageCode != null) 'languageCode': languageCode,
      if (errorCode != null) 'errorCode': errorCode,
      'message': message,
      'providerConfigured': providerConfigured,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VoiceTranscriptionResultImpl extends VoiceTranscriptionResult {
  _VoiceTranscriptionResultImpl({
    required String status,
    required String transcript,
    String? languageCode,
    String? errorCode,
    required String message,
    required bool providerConfigured,
  }) : super._(
         status: status,
         transcript: transcript,
         languageCode: languageCode,
         errorCode: errorCode,
         message: message,
         providerConfigured: providerConfigured,
       );

  /// Returns a shallow copy of this [VoiceTranscriptionResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  VoiceTranscriptionResult copyWith({
    String? status,
    String? transcript,
    Object? languageCode = _Undefined,
    Object? errorCode = _Undefined,
    String? message,
    bool? providerConfigured,
  }) {
    return VoiceTranscriptionResult(
      status: status ?? this.status,
      transcript: transcript ?? this.transcript,
      languageCode: languageCode is String? ? languageCode : this.languageCode,
      errorCode: errorCode is String? ? errorCode : this.errorCode,
      message: message ?? this.message,
      providerConfigured: providerConfigured ?? this.providerConfigured,
    );
  }
}
