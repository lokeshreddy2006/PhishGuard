import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Supported input channels presented in the "+" attachment menu.
enum SubmissionInputType {
  sms(
    label: 'SMS',
    shortDescription: 'Text message or OTP-style alert',
    icon: Icons.sms_outlined,
    hint: 'Paste the SMS text you received...',
  ),
  whatsapp(
    label: 'WhatsApp',
    shortDescription: 'Chat message, forward, or group alert',
    icon: Icons.chat_bubble_outline_rounded,
    hint: 'Paste the WhatsApp message...',
  ),
  telegram(
    label: 'Telegram',
    shortDescription: 'Channel post, DM, or bot message',
    icon: Icons.near_me_outlined,
    hint: 'Paste the Telegram message...',
  ),
  email(
    label: 'Email',
    shortDescription: 'Sender, subject, and message body',
    icon: Icons.mail_outline_rounded,
    hint: 'Paste the email body...',
  ),
  jobOffer(
    label: 'Job Offer',
    shortDescription: 'Company, recruiter email, and offer terms',
    icon: Icons.work_outline_rounded,
    hint: 'Paste the job offer details, pay terms, or requested steps...',
  ),
  screenshot(
    label: 'Upload Screenshot',
    shortDescription: 'Image preview (OCR coming in Phase 2)',
    icon: Icons.image_outlined,
    hint: 'Optional: manually transcribe text from the screenshot...',
    plannedBadge: 'OCR planned',
  ),
  suspiciousLink(
    label: 'Suspicious Link',
    shortDescription: 'Check a URL safely without opening it',
    icon: Icons.link_rounded,
    hint: 'https://example.invalid/path',
  ),
  voiceInput(
    label: 'Voice Input',
    shortDescription: 'Gnani AI transcription (coming soon)',
    icon: Icons.mic_none_rounded,
    hint: 'Manually type or paste what the caller or voice note said...',
    plannedBadge: 'Gnani AI planned',
  );

  const SubmissionInputType({
    required this.label,
    required this.shortDescription,
    required this.icon,
    required this.hint,
    this.plannedBadge,
  });

  final String label;
  final String shortDescription;
  final IconData icon;
  final String hint;
  final String? plannedBadge;

  /// Whether this option uses the single message text area layout.
  bool get isChatTextType =>
      this == sms || this == whatsapp || this == telegram;
}

/// Allowed image extensions and size limits for screenshot uploads.
abstract final class ScreenshotConstraints {
  static const List<String> allowedExtensions = ['png', 'jpg', 'jpeg', 'webp'];
  static const int maxBytes = 5 * 1024 * 1024; // 5 MB
  static const String maxSizeLabel = '5 MB';
}

/// Validated image payload kept strictly in memory during Phase 1.
class UploadedScreenshot {
  const UploadedScreenshot({
    required this.fileName,
    required this.bytes,
    required this.extension,
  });

  final String fileName;
  final Uint8List bytes;
  final String extension;

  int get sizeBytes => bytes.length;

  String get formattedSize {
    if (sizeBytes < 1024) {
      return '$sizeBytes B';
    }
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
