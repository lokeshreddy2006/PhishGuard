import 'dart:math';

import '../generated/protocol.dart';

/// Shared validation, defanging, and redaction utilities for PhishGuard scans.
///
/// Raw message content is never logged by any helper in this file.
abstract final class ScanValidation {
  static const int minMessageLength = 5;
  static const int maxMessageLength = 5000;
  static const int maxJobOfferLength = 10;
  static const int maxSenderDisplayLength = 200;
  static const int maxEmailLength = 254;
  static const int maxSubjectLength = 200;
  static const int maxUrlLength = 2048;
  static const int maxRedactedExcerptLength = 200;
  static const int maxReviewNoteLength = 500;
  static const int maxReviewReasonLength = 400;

  static final RegExp _emailPattern = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$',
  );
  static final RegExp _inlineEmailPattern = RegExp(
    r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
  );
  static final RegExp _phonePattern = RegExp(
    r'(?:\+?\d{1,3}[\s.-]?)?(?:\(\d{2,4}\)[\s.-]?)?\d{3,4}[\s.-]\d{3,4}(?:[\s.-]\d{2,4})?',
  );
  static final RegExp _longNumberPattern = RegExp(r'\b\d{9,18}\b');
  static final RegExp _inlineUrlPattern = RegExp(
    r'https?://[^\s<>"\x27)\]]+',
    caseSensitive: false,
  );
  static final RegExp _numericCodePattern = RegExp(r'\b\d{4,8}\b');
  static final RegExp _caseIdPattern = RegExp(r'^PG-[A-Z0-9]{4}-[A-Z0-9]{4}$');

  static const String _idAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static final Random _random = Random.secure();

  /// Generates a non-sequential case/request identifier (`PG-XXXX-XXXX`).
  static String generateCaseId() {
    String chunk() => List.generate(
      4,
      (_) => _idAlphabet[_random.nextInt(_idAlphabet.length)],
    ).join();
    return 'PG-${chunk()}-${chunk()}';
  }

  /// Validates a [ScanRequest] and throws [ScanValidationException] on invalid input.
  static ScanRequest validateRequest(ScanRequest request) {
    final trimmedMessage = request.messageText.trim();
    final trimmedSenderDisplay = _trimToNull(request.senderDisplay);
    final trimmedSenderEmail = _trimToNull(request.senderEmail);
    final trimmedSubject = _trimToNull(request.subject);
    final trimmedUrl = _trimToNull(request.targetUrl);

    if (trimmedMessage.length > maxMessageLength) {
      throw ScanValidationException(
        code: 'message_too_long',
        message: 'Message exceeds the $maxMessageLength character limit.',
      );
    }

    if (trimmedSenderDisplay != null &&
        trimmedSenderDisplay.length > maxSenderDisplayLength) {
      throw ScanValidationException(
        code: 'sender_too_long',
        message:
            'Sender or company name exceeds $maxSenderDisplayLength characters.',
      );
    }

    if (trimmedSubject != null && trimmedSubject.length > maxSubjectLength) {
      throw ScanValidationException(
        code: 'subject_too_long',
        message: 'Subject exceeds $maxSubjectLength characters.',
      );
    }

    if (trimmedSenderEmail != null) {
      if (trimmedSenderEmail.length > maxEmailLength ||
          !_emailPattern.hasMatch(trimmedSenderEmail)) {
        throw ScanValidationException(
          code: 'invalid_sender_email',
          message: 'Enter a valid email address for the sender or recruiter.',
        );
      }
    }

    if (trimmedUrl != null) {
      validateHttpUrl(trimmedUrl);
    }

    switch (request.channel) {
      case ScanChannel.suspiciousLink:
        if (trimmedUrl == null) {
          throw ScanValidationException(
            code: 'missing_url',
            message: 'Provide a full http:// or https:// URL to inspect.',
          );
        }
      case ScanChannel.email:
        if (trimmedMessage.length < minMessageLength) {
          throw ScanValidationException(
            code: 'message_too_short',
            message:
                'Email body must be at least $minMessageLength characters.',
          );
        }
        if (trimmedSenderEmail == null && trimmedSubject == null) {
          throw ScanValidationException(
            code: 'missing_email_metadata',
            message: 'Provide a sender email or subject alongside the email.',
          );
        }
      case ScanChannel.jobOffer:
        if (trimmedMessage.length < maxJobOfferLength) {
          throw ScanValidationException(
            code: 'message_too_short',
            message:
                'Job offer details must be at least $maxJobOfferLength characters.',
          );
        }
        if (trimmedSenderDisplay == null && trimmedSenderEmail == null) {
          throw ScanValidationException(
            code: 'missing_job_metadata',
            message: 'Provide a company name or recruiter email.',
          );
        }
      case ScanChannel.sms:
      case ScanChannel.whatsapp:
      case ScanChannel.telegram:
      case ScanChannel.screenshotManual:
      case ScanChannel.voiceManual:
        if (trimmedMessage.length < minMessageLength) {
          throw ScanValidationException(
            code: 'message_too_short',
            message: 'Message must be at least $minMessageLength characters.',
          );
        }
    }

    return ScanRequest(
      channel: request.channel,
      messageText: trimmedMessage,
      senderDisplay: trimmedSenderDisplay,
      senderEmail: trimmedSenderEmail,
      subject: trimmedSubject,
      targetUrl: trimmedUrl,
      isSynthetic: request.isSynthetic,
    );
  }

  /// Validates that [rawUrl] is a full http(s) URL without exceeding max length.
  static void validateHttpUrl(String rawUrl) {
    if (rawUrl.length > maxUrlLength) {
      throw ScanValidationException(
        code: 'url_too_long',
        message: 'URL exceeds the $maxUrlLength character limit.',
      );
    }
    final uri = Uri.tryParse(rawUrl);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        !uri.host.contains('.')) {
      throw ScanValidationException(
        code: 'invalid_url',
        message: 'Enter a valid http:// or https:// URL.',
      );
    }
  }

  /// Converts a URL into a non-clickable defanged representation.
  static String defangUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';
    return trimmed
        .replaceFirst(RegExp(r'^https://', caseSensitive: false), 'hxxps://')
        .replaceFirst(RegExp(r'^http://', caseSensitive: false), 'hxxp://')
        .replaceAll('.', '[.]');
  }

  /// Best-effort PII masking for excerpts, review reasons, and reviewer notes.
  ///
  /// Replaces emails, formatted phone numbers, long account-like digit strings,
  /// standalone 4–8 digit OTP/PIN-like codes, and defangs inline URLs.
  /// NOTE: Regex masking is imperfect (may miss names, addresses, URL query
  /// parameters, or obfuscated identifiers) and is not complete anonymization.
  static String maskPiiText(String input) {
    final collapsed = input.replaceAll(RegExp(r'\s+'), ' ').trim();
    return collapsed
        .replaceAllMapped(_inlineUrlPattern, (m) => defangUrl(m.group(0)!))
        .replaceAll(_inlineEmailPattern, '[REDACTED-EMAIL]')
        .replaceAll(_phonePattern, '[REDACTED-PHONE]')
        .replaceAll(_longNumberPattern, '[REDACTED-ACCT]')
        .replaceAll(_numericCodePattern, '[REDACTED-NUM]');
  }

  /// Builds a minimal redacted excerpt for the human review queue.
  static String buildRedactedExcerpt(ScanRequest request) {
    final source =
        request.channel == ScanChannel.suspiciousLink &&
            request.targetUrl != null
        ? defangUrl(request.targetUrl!)
        : request.messageText;

    final masked = maskPiiText(source);
    if (masked.length <= maxRedactedExcerptLength) {
      return masked;
    }
    return '${masked.substring(0, maxRedactedExcerptLength - 3)}...';
  }

  /// Validates review case identifier format.
  static bool isValidCaseId(String caseId) =>
      _caseIdPattern.hasMatch(caseId.trim());

  /// Sanitizes optional free-text reason or note lengths for persistence.
  static String clampText(String value, int maxLength) {
    final trimmed = value.trim();
    if (trimmed.length <= maxLength) return trimmed;
    return '${trimmed.substring(0, maxLength - 3)}...';
  }

  static String? _trimToNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
