import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phisguard/models/input_type.dart';
import 'package:phisguard/providers/submission_provider.dart';
import 'package:phisguard/providers/voice_service_provider.dart';
import 'package:phisguard/services/audio_validator.dart';
import 'package:phisguard_client/phisguard_client.dart';

void main() {
  final sampleWav = Uint8List.fromList([82, 73, 70, 70, 1, 2, 3, 4]);

  group('validateAudioCandidate', () {
    test('accepts supported formats within 5 MB and rejects invalid files', () {
      expect(
        validateAudioCandidate(fileName: 'clip.wav', bytes: sampleWav),
        isNull,
      );
      expect(
        validateAudioCandidate(fileName: 'notes.txt', bytes: sampleWav),
        contains('Unsupported audio format'),
      );
      expect(
        validateAudioCandidate(fileName: 'empty.mp3', bytes: Uint8List(0)),
        contains('empty'),
      );
      expect(
        validateAudioCandidate(
          fileName: 'big.wav',
          bytes: Uint8List(AudioConstraints.maxBytes + 1),
        ),
        contains('5 MB'),
      );
    });
  });

  group('SubmissionController.transcribeVoiceClip', () {
    test(
      'rejects invalid format client-side without calling backend',
      () async {
        var called = false;
        final container = ProviderContainer(
          overrides: [
            transcribeAudioProvider.overrideWithValue(
              (_, _, _) async {
                called = true;
                throw StateError('Backend should not be called');
              },
            ),
          ],
        );
        addTearDown(container.dispose);

        final controller = container.read(
          submissionControllerProvider.notifier,
        );
        controller.selectInputType(SubmissionInputType.voiceInput);
        await controller.transcribeVoiceClip(
          fileName: 'bad.pdf',
          bytes: sampleWav,
        );

        final state = container.read(submissionControllerProvider);
        expect(called, isFalse);
        expect(state.voiceError, contains('Unsupported audio format'));
        expect(state.canCheckMessage, isFalse);
      },
    );

    test('surfaces gnani_not_configured error honestly', () async {
      final container = ProviderContainer(
        overrides: [
          transcribeAudioProvider.overrideWithValue(
            (_, _, _) async => VoiceTranscriptionResult(
              status: 'unavailable',
              transcript: '',
              errorCode: 'gnani_not_configured',
              message: 'Gnani AI voice transcription is not configured.',
              providerConfigured: false,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(submissionControllerProvider.notifier);
      controller.selectInputType(SubmissionInputType.voiceInput);
      await controller.transcribeVoiceClip(
        fileName: 'synthetic.wav',
        bytes: sampleWav,
      );

      final state = container.read(submissionControllerProvider);
      expect(state.voiceError, contains('not configured'));
      expect(state.voiceManualTranscript, isEmpty);
      expect(state.canCheckMessage, isFalse);
    });

    test(
      'populates editable transcript and enables scan submission (TEST MOCK)',
      () async {
        final container = ProviderContainer(
          overrides: [
            transcribeAudioProvider.overrideWithValue(
              (fileName, base64Audio, lang) async {
                expect(fileName, 'synthetic.wav');
                expect(base64Audio, isNotEmpty);
                return VoiceTranscriptionResult(
                  status: 'completed',
                  transcript: '[DEMO] Caller requested urgent verification.',
                  languageCode: 'en-IN',
                  message:
                      'Transcript ready. Review and edit before submitting.',
                  providerConfigured: true,
                );
              },
            ),
          ],
        );
        addTearDown(container.dispose);

        final controller = container.read(
          submissionControllerProvider.notifier,
        );
        controller.selectInputType(SubmissionInputType.voiceInput);
        await controller.transcribeVoiceClip(
          fileName: 'synthetic.wav',
          bytes: sampleWav,
          languageCode: 'en-IN',
        );

        var state = container.read(submissionControllerProvider);
        expect(
          state.voiceManualTranscript,
          '[DEMO] Caller requested urgent verification.',
        );
        expect(state.canCheckMessage, isTrue);

        // User edits transcript before submitting.
        controller.updateVoiceManualTranscript(
          '[DEMO] Caller requested urgent verification at verify-demo.example.',
        );
        state = container.read(submissionControllerProvider);
        expect(
          state.toScanRequest()?.channel,
          ScanChannel.voiceManual,
        );
        expect(
          state.toScanRequest()?.messageText,
          contains('verify-demo.example'),
        );
      },
    );
  });
}
