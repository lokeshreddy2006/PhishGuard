import 'dart:typed_data';

/// Client-side audio constraints matching `GnaniSttService` on the server.
abstract final class AudioConstraints {
  static const List<String> allowedExtensions = [
    'wav',
    'mp3',
    'm4a',
    'ogg',
    'webm',
    'flac',
  ];
  static const int maxBytes = 5 * 1024 * 1024; // 5 MB
  static const String maxSizeLabel = '5 MB';
}

/// Validates an audio clip before sending it to the Serverpod voice proxy.
///
/// Returns an error message when invalid, or `null` when valid.
String? validateAudioCandidate({
  required String fileName,
  required Uint8List bytes,
}) {
  final dot = fileName.lastIndexOf('.');
  final ext = dot >= 0 && dot < fileName.length - 1
      ? fileName.substring(dot + 1).toLowerCase()
      : '';

  if (!AudioConstraints.allowedExtensions.contains(ext)) {
    return 'Unsupported audio format. Allowed: '
        '${AudioConstraints.allowedExtensions.map((e) => e.toUpperCase()).join(', ')}.';
  }

  if (bytes.isEmpty) {
    return 'The selected audio file is empty. Please choose another clip.';
  }

  if (bytes.length > AudioConstraints.maxBytes) {
    return 'Audio file exceeds the ${AudioConstraints.maxSizeLabel} limit. '
        'Use a shorter clip or type the transcript manually.';
  }

  return null;
}
