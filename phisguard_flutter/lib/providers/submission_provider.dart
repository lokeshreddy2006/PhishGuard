import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phisguard_client/phisguard_client.dart';

import '../models/input_type.dart';
import '../models/sample_message.dart';
import '../models/submission_state.dart';
import '../services/audio_picker.dart';
import '../services/audio_validator.dart';
import '../services/screenshot_picker.dart';
import 'scan_service_provider.dart';
import 'voice_service_provider.dart';

/// Injectable screenshot picker service (overridden in tests as needed).
final screenshotPickerServiceProvider = Provider<ScreenshotPickerService>(
  (ref) => ImagePickerScreenshotService(),
);

/// Injectable audio picker service (overridden in tests as needed).
final audioPickerServiceProvider = Provider<AudioPickerService>(
  (ref) => const FileSelectorAudioPickerService(),
);

/// Manages all client-side form state for the PhishGuard submission card and
/// submits validated text requests to the Serverpod `scan.submitScan` endpoint.
///
/// Raw user message content is never printed or sent to logs.
class SubmissionController extends Notifier<SubmissionFormState> {
  @override
  SubmissionFormState build() => const SubmissionFormState();

  /// Selects or switches the active input type while preserving entered text
  /// when switching between chat-style text channels (SMS, WhatsApp, Telegram).
  void selectInputType(SubmissionInputType type) {
    state = state.copyWith(
      selectedType: type,
      screenshotError: null,
      loadedSampleTitle: null,
      analysisResult: null,
      submissionError: null,
    );
  }

  /// Removes the active input selection and resets scan status.
  void clearSelectedInput() {
    state = const SubmissionFormState();
  }

  /// Clears fields for the currently selected input type while keeping it active.
  void clearCurrentInputFields() {
    final current = state.selectedType;
    if (current == null) {
      state = const SubmissionFormState();
      return;
    }
    state = SubmissionFormState(selectedType: current);
  }

  void updateMessageText(String value) {
    state = state.copyWith(
      messageText: value,
      loadedSampleTitle: null,
      analysisResult: null,
      submissionError: null,
    );
  }

  void updateEmailSender(String value) {
    state = state.copyWith(
      emailSender: value,
      loadedSampleTitle: null,
      analysisResult: null,
      submissionError: null,
    );
  }

  void updateEmailSubject(String value) {
    state = state.copyWith(
      emailSubject: value,
      loadedSampleTitle: null,
      analysisResult: null,
      submissionError: null,
    );
  }

  void updateEmailBody(String value) {
    state = state.copyWith(
      emailBody: value,
      loadedSampleTitle: null,
      analysisResult: null,
      submissionError: null,
    );
  }

  void updateCompanyName(String value) {
    state = state.copyWith(
      companyName: value,
      loadedSampleTitle: null,
      analysisResult: null,
      submissionError: null,
    );
  }

  void updateRecruiterEmail(String value) {
    state = state.copyWith(
      recruiterEmail: value,
      loadedSampleTitle: null,
      analysisResult: null,
      submissionError: null,
    );
  }

  void updateOfferDetails(String value) {
    state = state.copyWith(
      offerDetails: value,
      loadedSampleTitle: null,
      analysisResult: null,
      submissionError: null,
    );
  }

  void updateScreenshotManualText(String value) {
    state = state.copyWith(
      screenshotManualText: value,
      loadedSampleTitle: null,
      analysisResult: null,
      submissionError: null,
    );
  }

  void removeScreenshot() {
    state = state.copyWith(
      screenshot: null,
      screenshotError: null,
      analysisResult: null,
      submissionError: null,
    );
  }

  Future<void> pickScreenshot() async {
    state = state.copyWith(
      isPickingScreenshot: true,
      screenshotError: null,
      analysisResult: null,
      submissionError: null,
    );

    final picker = ref.read(screenshotPickerServiceProvider);
    final result = await picker.pickScreenshot();

    if (!ref.mounted) return;

    switch (result) {
      case ScreenshotPickSuccess(:final screenshot):
        state = state.copyWith(
          screenshot: screenshot,
          screenshotError: null,
          isPickingScreenshot: false,
          loadedSampleTitle: null,
        );
      case ScreenshotPickCancelled():
        state = state.copyWith(isPickingScreenshot: false);
      case ScreenshotPickFailure(:final message):
        state = state.copyWith(
          screenshot: null,
          screenshotError: message,
          isPickingScreenshot: false,
        );
    }
  }

  void updateSuspiciousUrl(String value) {
    state = state.copyWith(
      suspiciousUrl: value,
      loadedSampleTitle: null,
      analysisResult: null,
      submissionError: null,
    );
  }

  void updateVoiceManualTranscript(String value) {
    state = state.copyWith(
      voiceManualTranscript: value,
      voiceError: null,
      loadedSampleTitle: null,
      analysisResult: null,
      submissionError: null,
    );
  }

  /// Opens the platform audio selector, validates the chosen file, and sends it
  /// to `voice.transcribeAudio`. Audio bytes and transcripts are never logged.
  Future<void> pickAndTranscribeVoiceAudio({String? languageCode}) async {
    if (state.isTranscribingVoice) return;

    final picker = ref.read(audioPickerServiceProvider);
    final result = await picker.pickAudioFile();
    if (!ref.mounted) return;

    switch (result) {
      case AudioPickCancelled():
        return;
      case AudioPickFailure(:final message):
        state = state.copyWith(
          isTranscribingVoice: false,
          voiceError: message,
          voiceStatusMessage: null,
        );
        return;
      case AudioPickSuccess(:final fileName, :final bytes):
        await transcribeVoiceClip(
          fileName: fileName,
          bytes: bytes,
          languageCode: languageCode,
        );
    }
  }

  /// Validates an audio clip client-side and sends it to the Serverpod
  /// `voice.transcribeAudio` proxy. Audio bytes and transcripts are never logged.
  Future<void> transcribeVoiceClip({
    required String fileName,
    required Uint8List bytes,
    String? languageCode,
  }) async {
    final validationError = validateAudioCandidate(
      fileName: fileName,
      bytes: bytes,
    );
    if (validationError != null) {
      state = state.copyWith(
        isTranscribingVoice: false,
        voiceError: validationError,
        voiceStatusMessage: null,
      );
      return;
    }

    state = state.copyWith(
      isTranscribingVoice: true,
      voiceError: null,
      voiceStatusMessage: 'Transcribing audio via Serverpod...',
      analysisResult: null,
      submissionError: null,
    );

    try {
      final transcribe = ref.read(transcribeAudioProvider);
      final result = await transcribe(
        fileName,
        base64Encode(bytes),
        languageCode,
      );
      if (!ref.mounted) return;

      if (result.status == 'completed' && result.transcript.trim().isNotEmpty) {
        state = state.copyWith(
          isTranscribingVoice: false,
          voiceManualTranscript: result.transcript.trim(),
          voiceError: null,
          voiceStatusMessage: result.message,
        );
      } else {
        state = state.copyWith(
          isTranscribingVoice: false,
          voiceError: result.message,
          voiceStatusMessage: null,
        );
      }
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isTranscribingVoice: false,
        voiceError:
            'Could not reach the Serverpod voice transcription endpoint. '
            'You can still type the transcript manually below.',
        voiceStatusMessage: null,
      );
    }
  }

  /// Loads a clearly labeled synthetic demo sample into the central card.
  void loadSyntheticSample(SampleMessage sample) {
    state = SubmissionFormState(
      selectedType: sample.inputType,
      messageText: sample.text,
      emailSender: sample.emailSender,
      emailSubject: sample.emailSubject,
      emailBody: sample.emailBody,
      companyName: sample.companyName,
      recruiterEmail: sample.recruiterEmail,
      offerDetails: sample.offerDetails,
      suspiciousUrl: sample.suspiciousUrl,
      loadedSampleTitle: sample.title,
    );
  }

  /// Submits the validated input to Serverpod's `scan.submitScan` endpoint.
  ///
  /// For image-only screenshots (no manual text), honestly reports that OCR
  /// extraction is still pending rather than sending image bytes or faking results.
  Future<void> submitScan() async {
    final type = state.selectedType;
    if (type == null || !state.canCheckMessage || state.isSubmitting) return;

    if (type == SubmissionInputType.screenshot && !state.canSubmitToBackend) {
      state = state.copyWith(
        submissionError: null,
        analysisResult: ScanAnalysisResult(
          schemaVersion: '1.0',
          status: ScanStatus.analysisUnavailable,
          summary:
              'Screenshot OCR extraction is not configured yet. Please type '
              'the message text visible in the screenshot into the manual text '
              'field below to submit it to Serverpod.',
          evidenceItems: const [],
          linkFindings: const [],
          reviewNeeded: false,
          reviewQueueStatus: 'not_needed',
          analyzedAt: DateTime.now().toUtc(),
          n8nConfigured: false,
          errorCode: 'ocr_pending',
        ),
      );
      return;
    }

    final request = state.toScanRequest();
    if (request == null) return;

    state = state.copyWith(
      isSubmitting: true,
      analysisResult: null,
      submissionError: null,
    );

    try {
      final submit = ref.read(submitScanProvider);
      final result = await submit(request);
      if (!ref.mounted) return;
      state = state.copyWith(
        isSubmitting: false,
        analysisResult: result,
        submissionError: null,
      );
    } on ScanValidationException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isSubmitting: false,
        submissionError: e.message,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isSubmitting: false,
        analysisResult: ScanAnalysisResult(
          schemaVersion: '1.0',
          status: ScanStatus.analysisUnavailable,
          summary:
              'Could not reach the PhishGuard Serverpod backend right now. '
              'No threat checks were performed and this message has not been '
              'verified as safe.',
          evidenceItems: const [],
          linkFindings: const [],
          reviewNeeded: false,
          reviewQueueStatus: 'not_needed',
          analyzedAt: DateTime.now().toUtc(),
          n8nConfigured: false,
          errorCode: 'server_unreachable',
        ),
      );
    }
  }

  void dismissAnalysisResult() {
    state = state.copyWith(
      analysisResult: null,
      submissionError: null,
    );
  }
}

final submissionControllerProvider =
    NotifierProvider<SubmissionController, SubmissionFormState>(
      SubmissionController.new,
    );
