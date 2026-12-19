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

/// Supported message channels accepted by the PhishGuard scan endpoint.
enum ScanChannel implements _isc.SerializableModel {
  sms,
  whatsapp,
  telegram,
  email,
  jobOffer,
  suspiciousLink,
  screenshotManual,
  voiceManual;

  static ScanChannel fromJson(String name) {
    switch (name) {
      case 'sms':
        return ScanChannel.sms;
      case 'whatsapp':
        return ScanChannel.whatsapp;
      case 'telegram':
        return ScanChannel.telegram;
      case 'email':
        return ScanChannel.email;
      case 'jobOffer':
        return ScanChannel.jobOffer;
      case 'suspiciousLink':
        return ScanChannel.suspiciousLink;
      case 'screenshotManual':
        return ScanChannel.screenshotManual;
      case 'voiceManual':
        return ScanChannel.voiceManual;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "ScanChannel"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
