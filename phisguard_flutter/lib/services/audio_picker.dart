import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';

import 'audio_validator.dart';

/// Outcome returned when selecting a local audio file for transcription.
sealed class AudioPickResult {
  const AudioPickResult();
}

class AudioPickSuccess extends AudioPickResult {
  const AudioPickSuccess({
    required this.fileName,
    required this.bytes,
  });

  final String fileName;
  final Uint8List bytes;
}

class AudioPickCancelled extends AudioPickResult {
  const AudioPickCancelled();
}

class AudioPickFailure extends AudioPickResult {
  const AudioPickFailure(this.message);

  final String message;
}

/// Abstract audio-file picker so tests can inject deterministic behavior.
abstract interface class AudioPickerService {
  Future<AudioPickResult> pickAudioFile();
}

/// Platform audio picker backed by `package:file_selector`.
class FileSelectorAudioPickerService implements AudioPickerService {
  const FileSelectorAudioPickerService();

  @override
  Future<AudioPickResult> pickAudioFile() async {
    try {
      const typeGroup = XTypeGroup(
        label: 'Audio files',
        extensions: AudioConstraints.allowedExtensions,
      );
      final file = await openFile(acceptedTypeGroups: const [typeGroup]);
      if (file == null) {
        return const AudioPickCancelled();
      }
      final bytes = await file.readAsBytes();
      final name = file.name.isNotEmpty ? file.name : 'audio.wav';
      final validationError = validateAudioCandidate(
        fileName: name,
        bytes: bytes,
      );
      if (validationError != null) {
        return AudioPickFailure(validationError);
      }
      return AudioPickSuccess(fileName: name, bytes: bytes);
    } catch (_) {
      return const AudioPickFailure(
        'Could not open the audio file selector on this device. '
        'You can type the transcript manually below.',
      );
    }
  }
}
