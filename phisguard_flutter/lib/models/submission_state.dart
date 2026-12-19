import 'package:phisguard_client/phisguard_client.dart';

import 'input_type.dart';

/// Complete client-side Riverpod state for the central PhishGuard input card.
class SubmissionFormState {
  const SubmissionFormState({
    this.selectedType,
    this.messageText = '',
    this.emailSender = '',
    this.emailSubject = '',
    this.emailBody = '',
    this.companyName = '',
    this.recruiterEmail = '',
    this.offerDetails = '',
    this.screenshot,
    this.screenshotManualText = '',
    this.screenshotError,
    this.isPickingScreenshot = false,
    this.suspiciousUrl = '',
    this.voiceManualTranscript = '',
    this.isTranscribingVoice = false,
    this.voiceError,
    this.voiceStatusMessage,
    this.loadedSampleTitle,
    this.isSubmitting = false,
    this.analysisResult,
    this.submissionError,
  });

  final SubmissionInputType? selectedType;

  // SMS, WhatsApp, Telegram
  final String messageText;

  // Email
  final String emailSender;
  final String emailSubject;
  final String emailBody;

  // Job Offer
  final String companyName;
  final String recruiterEmail;
  final String offerDetails;

  // Upload Screenshot
  final UploadedScreenshot? screenshot;
  final String screenshotManualText;
  final String? screenshotError;
  final bool isPickingScreenshot;

  // Suspicious Link
  final String suspiciousUrl;

  // Voice Input (Gnani AI proxy)
  final String voiceManualTranscript;
  final bool isTranscribingVoice;
  final String? voiceError;
  final String? voiceStatusMessage;

  // Tracking metadata (no raw content logged)
  final String? loadedSampleTitle;

  // Backend scan lifecycle state (Phase 2)
  final bool isSubmitting;
  final ScanAnalysisResult? analysisResult;
  final String? submissionError;

  /// Validates the email format conservatively without rejecting valid domains.
  static final RegExp _emailPattern = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$',
  );

  /// Returns an inline validation message for the email sender field, if invalid.
  String? get emailSenderError {
    final value = emailSender.trim();
    if (value.isEmpty) return null;
    if (!_emailPattern.hasMatch(value)) {
      return 'Enter a valid email address (for example, sender@domain.com).';
    }
    return null;
  }

  /// Returns an inline validation message for the recruiter email field, if invalid.
  String? get recruiterEmailError {
    final value = recruiterEmail.trim();
    if (value.isEmpty) return null;
    if (!_emailPattern.hasMatch(value)) {
      return 'Enter a valid recruiter email address.';
    }
    return null;
  }

  /// Returns an inline validation message for the suspicious URL field, if invalid.
  String? get suspiciousUrlError {
    final raw = suspiciousUrl.trim();
    if (raw.isEmpty) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        !uri.host.contains('.')) {
      return 'Enter a full http:// or https:// URL (it will never be opened).';
    }
    return null;
  }

  /// Produces a safe, non-clickable defanged representation of the entered URL.
  String get defangedUrlPreview {
    final raw = suspiciousUrl.trim();
    if (raw.isEmpty) return '';
    return raw
        .replaceFirst(RegExp(r'^https://', caseSensitive: false), 'hxxps://')
        .replaceFirst(RegExp(r'^http://', caseSensitive: false), 'hxxp://')
        .replaceAll('.', '[.]');
  }

  /// True only when an input type is selected and holds valid, non-empty content.
  bool get canCheckMessage {
    final type = selectedType;
    if (type == null || isSubmitting) return false;

    return switch (type) {
      SubmissionInputType.sms ||
      SubmissionInputType.whatsapp ||
      SubmissionInputType.telegram => messageText.trim().length >= 5,
      SubmissionInputType.email =>
        emailBody.trim().length >= 5 &&
            emailSenderError == null &&
            (emailSender.trim().isNotEmpty || emailSubject.trim().isNotEmpty),
      SubmissionInputType.jobOffer =>
        offerDetails.trim().length >= 10 &&
            recruiterEmailError == null &&
            (companyName.trim().isNotEmpty || recruiterEmail.trim().isNotEmpty),
      SubmissionInputType.screenshot =>
        (screenshot != null && screenshotError == null) ||
            screenshotManualText.trim().length >= 5,
      SubmissionInputType.suspiciousLink =>
        suspiciousUrl.trim().isNotEmpty && suspiciousUrlError == null,
      SubmissionInputType.voiceInput =>
        voiceManualTranscript.trim().length >= 5,
    };
  }

  /// True when the current input can be forwarded as text to the Serverpod
  /// `scan.submitScan` endpoint. Image-only screenshots await OCR integration.
  bool get canSubmitToBackend {
    final type = selectedType;
    if (type == null) return false;
    if (type == SubmissionInputType.screenshot) {
      return screenshotManualText.trim().length >= 5;
    }
    return canCheckMessage;
  }

  /// Maps the active input form to the generated Serverpod [ScanRequest] DTO.
  ScanRequest? toScanRequest() {
    final type = selectedType;
    if (type == null || !canSubmitToBackend) return null;

    final isSynthetic = loadedSampleTitle != null;

    return switch (type) {
      SubmissionInputType.sms => ScanRequest(
        channel: ScanChannel.sms,
        messageText: messageText.trim(),
        isSynthetic: isSynthetic,
      ),
      SubmissionInputType.whatsapp => ScanRequest(
        channel: ScanChannel.whatsapp,
        messageText: messageText.trim(),
        isSynthetic: isSynthetic,
      ),
      SubmissionInputType.telegram => ScanRequest(
        channel: ScanChannel.telegram,
        messageText: messageText.trim(),
        isSynthetic: isSynthetic,
      ),
      SubmissionInputType.email => ScanRequest(
        channel: ScanChannel.email,
        messageText: emailBody.trim(),
        senderEmail: _trimToNull(emailSender),
        subject: _trimToNull(emailSubject),
        isSynthetic: isSynthetic,
      ),
      SubmissionInputType.jobOffer => ScanRequest(
        channel: ScanChannel.jobOffer,
        messageText: offerDetails.trim(),
        senderDisplay: _trimToNull(companyName),
        senderEmail: _trimToNull(recruiterEmail),
        isSynthetic: isSynthetic,
      ),
      SubmissionInputType.suspiciousLink => ScanRequest(
        channel: ScanChannel.suspiciousLink,
        messageText: '',
        targetUrl: suspiciousUrl.trim(),
        isSynthetic: isSynthetic,
      ),
      SubmissionInputType.screenshot => ScanRequest(
        channel: ScanChannel.screenshotManual,
        messageText: screenshotManualText.trim(),
        isSynthetic: isSynthetic,
      ),
      SubmissionInputType.voiceInput => ScanRequest(
        channel: ScanChannel.voiceManual,
        messageText: voiceManualTranscript.trim(),
        isSynthetic: isSynthetic,
      ),
    };
  }

  /// Concise privacy-safe character count or status hint shown in the toolbar.
  String get validationHint {
    if (isSubmitting) {
      return 'Submitting to Serverpod...';
    }
    final type = selectedType;
    if (type == null) {
      return 'Select an input type using +';
    }
    if (type == SubmissionInputType.screenshot &&
        screenshot != null &&
        screenshotManualText.trim().length < 5) {
      return 'OCR pending — add manual text to scan';
    }
    if (canCheckMessage) {
      return 'Ready to submit via Serverpod';
    }

    return switch (type) {
      SubmissionInputType.sms ||
      SubmissionInputType.whatsapp ||
      SubmissionInputType.telegram => 'Enter at least 5 characters',
      SubmissionInputType.email =>
        emailSenderError != null
            ? 'Fix sender email format'
            : 'Add sender or subject and email body',
      SubmissionInputType.jobOffer =>
        recruiterEmailError != null
            ? 'Fix recruiter email format'
            : 'Add company/recruiter and offer details',
      SubmissionInputType.screenshot => 'Select an image or type text manually',
      SubmissionInputType.suspiciousLink =>
        suspiciousUrlError != null
            ? 'Enter a valid http(s) URL'
            : 'Paste a full http:// or https:// URL',
      SubmissionInputType.voiceInput =>
        'Add a manual transcript (Gnani AI pending)',
    };
  }

  /// Character count for single-text input types.
  int get activeCharacterCount {
    final type = selectedType;
    if (type == null) return 0;
    return switch (type) {
      SubmissionInputType.sms ||
      SubmissionInputType.whatsapp ||
      SubmissionInputType.telegram => messageText.length,
      SubmissionInputType.email => emailBody.length,
      SubmissionInputType.jobOffer => offerDetails.length,
      SubmissionInputType.screenshot => screenshotManualText.length,
      SubmissionInputType.suspiciousLink => suspiciousUrl.length,
      SubmissionInputType.voiceInput => voiceManualTranscript.length,
    };
  }

  static String? _trimToNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static const Object _sentinel = Object();

  SubmissionFormState copyWith({
    Object? selectedType = _sentinel,
    String? messageText,
    String? emailSender,
    String? emailSubject,
    String? emailBody,
    String? companyName,
    String? recruiterEmail,
    String? offerDetails,
    Object? screenshot = _sentinel,
    String? screenshotManualText,
    Object? screenshotError = _sentinel,
    bool? isPickingScreenshot,
    String? suspiciousUrl,
    String? voiceManualTranscript,
    bool? isTranscribingVoice,
    Object? voiceError = _sentinel,
    Object? voiceStatusMessage = _sentinel,
    Object? loadedSampleTitle = _sentinel,
    bool? isSubmitting,
    Object? analysisResult = _sentinel,
    Object? submissionError = _sentinel,
  }) {
    return SubmissionFormState(
      selectedType: identical(selectedType, _sentinel)
          ? this.selectedType
          : selectedType as SubmissionInputType?,
      messageText: messageText ?? this.messageText,
      emailSender: emailSender ?? this.emailSender,
      emailSubject: emailSubject ?? this.emailSubject,
      emailBody: emailBody ?? this.emailBody,
      companyName: companyName ?? this.companyName,
      recruiterEmail: recruiterEmail ?? this.recruiterEmail,
      offerDetails: offerDetails ?? this.offerDetails,
      screenshot: identical(screenshot, _sentinel)
          ? this.screenshot
          : screenshot as UploadedScreenshot?,
      screenshotManualText: screenshotManualText ?? this.screenshotManualText,
      screenshotError: identical(screenshotError, _sentinel)
          ? this.screenshotError
          : screenshotError as String?,
      isPickingScreenshot: isPickingScreenshot ?? this.isPickingScreenshot,
      suspiciousUrl: suspiciousUrl ?? this.suspiciousUrl,
      voiceManualTranscript:
          voiceManualTranscript ?? this.voiceManualTranscript,
      isTranscribingVoice: isTranscribingVoice ?? this.isTranscribingVoice,
      voiceError: identical(voiceError, _sentinel)
          ? this.voiceError
          : voiceError as String?,
      voiceStatusMessage: identical(voiceStatusMessage, _sentinel)
          ? this.voiceStatusMessage
          : voiceStatusMessage as String?,
      loadedSampleTitle: identical(loadedSampleTitle, _sentinel)
          ? this.loadedSampleTitle
          : loadedSampleTitle as String?,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      analysisResult: identical(analysisResult, _sentinel)
          ? this.analysisResult
          : analysisResult as ScanAnalysisResult?,
      submissionError: identical(submissionError, _sentinel)
          ? this.submissionError
          : submissionError as String?,
    );
  }
}
