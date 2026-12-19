import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phisguard_client/phisguard_client.dart';

import '../client.dart';

/// Injectable voice transcription callback backed by the generated Serverpod
/// client (`client.voice.transcribeAudio`).
///
/// Audio bytes and transcripts are never logged. Overridden in tests with
/// deterministic mocks.
final transcribeAudioProvider =
    Provider<
      Future<VoiceTranscriptionResult> Function(
        String fileName,
        String audioBase64,
        String? languageCode,
      )
    >(
      (ref) =>
          (fileName, audioBase64, languageCode) =>
              client.voice.transcribeAudio(fileName, audioBase64, languageCode),
    );
