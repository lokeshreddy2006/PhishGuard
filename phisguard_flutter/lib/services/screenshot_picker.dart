import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../models/input_type.dart';

/// Outcome returned when attempting to select a screenshot image.
sealed class ScreenshotPickResult {
  const ScreenshotPickResult();
}

class ScreenshotPickSuccess extends ScreenshotPickResult {
  const ScreenshotPickSuccess(this.screenshot);

  final UploadedScreenshot screenshot;
}

class ScreenshotPickCancelled extends ScreenshotPickResult {
  const ScreenshotPickCancelled();
}

class ScreenshotPickFailure extends ScreenshotPickResult {
  const ScreenshotPickFailure(this.message);

  final String message;
}

/// Validates screenshot metadata and raw byte length strictly in memory.
ScreenshotPickResult validateScreenshotBytes({
  required String fileName,
  required Uint8List bytes,
}) {
  final dotIndex = fileName.lastIndexOf('.');
  final extension = dotIndex >= 0 && dotIndex < fileName.length - 1
      ? fileName.substring(dotIndex + 1).toLowerCase()
      : '';

  if (!ScreenshotConstraints.allowedExtensions.contains(extension)) {
    return ScreenshotPickFailure(
      'Unsupported file format. Please choose a '
      '${ScreenshotConstraints.allowedExtensions.map((e) => e.toUpperCase()).join(', ')} image.',
    );
  }

  if (bytes.isEmpty) {
    return const ScreenshotPickFailure(
      'The selected file appears to be empty. Please choose another screenshot.',
    );
  }

  if (bytes.length > ScreenshotConstraints.maxBytes) {
    return const ScreenshotPickFailure(
      'Image exceeds the ${ScreenshotConstraints.maxSizeLabel} limit. '
      'Please select a smaller screenshot.',
    );
  }

  return ScreenshotPickSuccess(
    UploadedScreenshot(
      fileName: fileName,
      bytes: bytes,
      extension: extension,
    ),
  );
}

/// Abstract image picker interface so tests can inject deterministic behavior.
abstract interface class ScreenshotPickerService {
  Future<ScreenshotPickResult> pickScreenshot();
}

/// Default platform image picker backed by `package:image_picker`.
class ImagePickerScreenshotService implements ScreenshotPickerService {
  ImagePickerScreenshotService([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<ScreenshotPickResult> pickScreenshot() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        requestFullMetadata: false,
      );
      if (picked == null) {
        return const ScreenshotPickCancelled();
      }
      final bytes = await picked.readAsBytes();
      final name = picked.name.isNotEmpty ? picked.name : 'screenshot.png';
      return validateScreenshotBytes(fileName: name, bytes: bytes);
    } catch (_) {
      return const ScreenshotPickFailure(
        'Could not open the image selector on this device. You can paste '
        'the screenshot text manually below.',
      );
    }
  }
}
