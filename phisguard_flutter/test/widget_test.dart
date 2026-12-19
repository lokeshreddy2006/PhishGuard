import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phisguard/main.dart';
import 'package:phisguard/models/input_type.dart';
import 'package:phisguard/providers/connection_provider.dart';
import 'package:phisguard/providers/human_review_provider.dart';
import 'package:phisguard/providers/scan_service_provider.dart';
import 'package:phisguard/providers/submission_provider.dart';
import 'package:phisguard/providers/trends_provider.dart';
import 'package:phisguard/services/screenshot_picker.dart';
import 'package:phisguard_client/phisguard_client.dart';

/// Valid 1x1 transparent PNG bytes for deterministic image preview tests.
final Uint8List _kValidPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
);

class _FakeScreenshotPicker implements ScreenshotPickerService {
  _FakeScreenshotPicker(this.nextResult);

  ScreenshotPickResult nextResult;

  @override
  Future<ScreenshotPickResult> pickScreenshot() async => nextResult;
}

Widget _buildTestApp({
  ScreenshotPickerService? picker,
  Future<String> Function()? starterPing,
  Future<ScanAnalysisResult> Function(ScanRequest)? submitScanMock,
}) {
  return ProviderScope(
    overrides: [
      if (picker != null)
        screenshotPickerServiceProvider.overrideWithValue(picker),
      if (starterPing != null)
        starterPingProvider.overrideWithValue(starterPing),
      if (submitScanMock != null)
        submitScanProvider.overrideWithValue(submitScanMock),
      reviewAccessStatusProvider.overrideWithValue(
        () async => 'unauthenticated',
      ),
      fetchTrendsSummaryProvider.overrideWithValue(
        () async => ScamTrendSummary(
          totalEscalatedCases: 0,
          syntheticCases: 0,
          realCases: 0,
          pendingCases: 0,
          completedCases: 0,
          confirmedScamCases: 0,
          inconclusiveCases: 0,
          noThreatObservedCases: 0,
          channelBuckets: const [],
          dataNotice: 'No escalated cases recorded yet.',
          generatedAt: DateTime.utc(2026, 12, 19),
        ),
      ),
    ],
    child: const PhishGuardApp(useGoogleFonts: false),
  );
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

bool _isCheckButtonEnabled(WidgetTester tester) {
  final button = tester.widget<FilledButton>(
    find.byKey(const ValueKey('check_message_button')),
  );
  return button.onPressed != null;
}

void main() {
  group('PhishGuard Phase 1 UI', () {
    testWidgets(
      'renders desktop layout with navigation, hero, warning, and samples',
      (
        tester,
      ) async {
        _setViewport(tester, const Size(1280, 900));
        await tester.pumpWidget(_buildTestApp());
        await tester.pumpAndSettle();

        expect(find.text('PhishGuard'), findsWidgets);
        expect(find.text('Is this message a scam?'), findsOneWidget);
        expect(find.text('Check'), findsWidgets);
        expect(find.text('Job Offers'), findsWidgets);
        expect(find.text('Human Review'), findsWidgets);
        expect(find.text('Scam Trends'), findsWidgets);
        expect(find.text('How It Works'), findsWidgets);
        expect(find.text('Privacy & security reminder'), findsOneWidget);
        expect(find.text('DEMO DATA ONLY'), findsOneWidget);
        expect(_isCheckButtonEnabled(tester), isFalse);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders mobile layout with drawer menu and bottom sheet + menu',
      (
        tester,
      ) async {
        _setViewport(tester, const Size(390, 844));
        await tester.pumpWidget(_buildTestApp());
        await tester.pumpAndSettle();

        expect(find.text('Is this message a scam?'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('mobile_nav_menu_button')),
          findsOneWidget,
        );

        // Open drawer and verify navigation entries.
        await tester.tap(find.byKey(const ValueKey('mobile_nav_menu_button')));
        await tester.pumpAndSettle();
        for (final label in [
          'Check',
          'Job Offers',
          'Human Review',
          'Scam Trends',
          'How It Works',
        ]) {
          expect(find.text(label), findsWidgets);
        }
        // Close drawer by tapping Check.
        await tester.tap(find.byKey(const ValueKey('drawer_item_check')));
        await tester.pumpAndSettle();

        // Open "+" bottom sheet and confirm all 8 options appear.
        await tester.tap(find.byKey(const ValueKey('plus_attachment_button')));
        await tester.pumpAndSettle();
        for (final type in SubmissionInputType.values) {
          expect(
            find.byKey(ValueKey('attachment_option_${type.name}')),
            findsOneWidget,
          );
        }
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'every "+" menu option appears and switches cleanly on desktop',
      (
        tester,
      ) async {
        _setViewport(tester, const Size(1280, 900));
        await tester.pumpWidget(_buildTestApp());
        await tester.pumpAndSettle();

        for (final type in SubmissionInputType.values) {
          final plusButton = find.byKey(
            const ValueKey('plus_attachment_button'),
          );
          await tester.ensureVisible(plusButton);
          await tester.pumpAndSettle();
          await tester.tap(plusButton);
          await tester.pumpAndSettle();
          final option = find.byKey(ValueKey('attachment_option_${type.name}'));
          expect(option, findsOneWidget);
          await tester.tap(option);
          await tester.pumpAndSettle();

          expect(find.text(type.label), findsWidgets);
          expect(
            find.byKey(const ValueKey('remove_input_type_button')),
            findsOneWidget,
          );
        }
      },
    );

    testWidgets(
      'SMS, WhatsApp, and Telegram validate text and support switching/removing',
      (
        tester,
      ) async {
        _setViewport(tester, const Size(1280, 900));
        await tester.pumpWidget(_buildTestApp());
        await tester.pumpAndSettle();

        // Select SMS
        await tester.tap(find.byKey(const ValueKey('plus_attachment_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('attachment_option_sms')));
        await tester.pumpAndSettle();

        expect(_isCheckButtonEnabled(tester), isFalse);
        await tester.enterText(
          find.byKey(const ValueKey('text_input_sms')),
          'hi',
        );
        await tester.pump();
        expect(_isCheckButtonEnabled(tester), isFalse);

        await tester.enterText(
          find.byKey(const ValueKey('text_input_sms')),
          'Synthetic urgent parcel alert message.',
        );
        await tester.pump();
        expect(_isCheckButtonEnabled(tester), isTrue);

        // Switch to WhatsApp and verify text is preserved.
        await tester.tap(
          find.byKey(const ValueKey('change_input_type_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('attachment_option_whatsapp')),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Synthetic urgent parcel alert message.'),
          findsOneWidget,
        );
        expect(_isCheckButtonEnabled(tester), isTrue);

        // Clear fields and verify button disables.
        await tester.tap(find.byKey(const ValueKey('clear_fields_button')));
        await tester.pump();
        expect(_isCheckButtonEnabled(tester), isFalse);

        // Remove input type and confirm empty prompt returns.
        await tester.tap(
          find.byKey(const ValueKey('remove_input_type_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('composer_empty')), findsOneWidget);
      },
    );

    testWidgets('Email validates sender format, subject, and body', (
      tester,
    ) async {
      _setViewport(tester, const Size(1280, 900));
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('plus_attachment_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('attachment_option_email')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('email_sender_field')),
        'invalid-email',
      );
      await tester.enterText(
        find.byKey(const ValueKey('email_body_field')),
        'Synthetic body text for testing validation.',
      );
      await tester.pump();
      expect(
        find.textContaining('Enter a valid email address'),
        findsOneWidget,
      );
      expect(_isCheckButtonEnabled(tester), isFalse);

      await tester.enterText(
        find.byKey(const ValueKey('email_sender_field')),
        'alerts@demo-mail.example',
      );
      await tester.pump();
      expect(_isCheckButtonEnabled(tester), isTrue);
    });

    testWidgets('Job Offer validates company, recruiter email, and details', (
      tester,
    ) async {
      _setViewport(tester, const Size(1280, 900));
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('plus_attachment_button')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('attachment_option_jobOffer')),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('job_company_field')),
        'Northstar Synthetic Co',
      );
      await tester.enterText(
        find.byKey(const ValueKey('job_recruiter_email_field')),
        'bad-email',
      );
      await tester.enterText(
        find.byKey(const ValueKey('job_offer_details_field')),
        'Remote analyst role requesting refundable deposit.',
      );
      await tester.pump();
      expect(_isCheckButtonEnabled(tester), isFalse);

      await tester.enterText(
        find.byKey(const ValueKey('job_recruiter_email_field')),
        'hr@northstar-demo.example',
      );
      await tester.pump();
      expect(_isCheckButtonEnabled(tester), isTrue);
    });

    testWidgets(
      'Screenshot validates format, size, preview, and manual fallback',
      (
        tester,
      ) async {
        final picker = _FakeScreenshotPicker(
          ScreenshotPickSuccess(
            UploadedScreenshot(
              fileName: 'sample_chat.png',
              bytes: _kValidPngBytes,
              extension: 'png',
            ),
          ),
        );

        _setViewport(tester, const Size(1280, 900));
        await tester.pumpWidget(_buildTestApp(picker: picker));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('plus_attachment_button')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('attachment_option_screenshot')),
        );
        await tester.pumpAndSettle();

        expect(
          find.textContaining('OCR extraction is not configured yet'),
          findsOneWidget,
        );
        expect(_isCheckButtonEnabled(tester), isFalse);

        // Valid PNG upload enables Check and shows preview.
        await tester.tap(find.byKey(const ValueKey('pick_screenshot_button')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('screenshot_preview_image')),
          findsOneWidget,
        );
        expect(find.textContaining('sample_chat.png'), findsOneWidget);
        expect(_isCheckButtonEnabled(tester), isTrue);

        // Remove screenshot -> disabled again.
        await tester.tap(
          find.byKey(const ValueKey('remove_screenshot_button')),
        );
        await tester.pumpAndSettle();
        expect(_isCheckButtonEnabled(tester), isFalse);

        // Invalid file format displays error banner.
        picker.nextResult = const ScreenshotPickFailure(
          'Unsupported file format. Please choose a PNG, JPG, JPEG, WEBP image.',
        );
        await tester.tap(find.byKey(const ValueKey('pick_screenshot_button')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('screenshot_error_banner')),
          findsOneWidget,
        );
        expect(_isCheckButtonEnabled(tester), isFalse);

        // Manual text alternative still enables Check.
        await tester.enterText(
          find.byKey(const ValueKey('screenshot_manual_text_field')),
          'Text transcribed manually from screenshot.',
        );
        await tester.pump();
        expect(_isCheckButtonEnabled(tester), isTrue);
      },
    );

    testWidgets(
      'Suspicious Link validates URL and renders non-clickable defanged preview',
      (
        tester,
      ) async {
        _setViewport(tester, const Size(1280, 900));
        await tester.pumpWidget(_buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('plus_attachment_button')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('attachment_option_suspiciousLink')),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('suspicious_url_field')),
          'not-a-url',
        );
        await tester.pump();
        expect(_isCheckButtonEnabled(tester), isFalse);
        expect(find.textContaining('Enter a full http://'), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('suspicious_url_field')),
          'https://portal-demo.example/verify',
        );
        await tester.pump();
        expect(_isCheckButtonEnabled(tester), isTrue);
        expect(
          find.byKey(const ValueKey('defanged_url_preview')),
          findsOneWidget,
        );
        expect(
          find.text('hxxps://portal-demo[.]example/verify'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Voice Input clearly indicates Gnani AI pending and accepts manual transcript',
      (
        tester,
      ) async {
        _setViewport(tester, const Size(1280, 900));
        await tester.pumpWidget(_buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('plus_attachment_button')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('attachment_option_voiceInput')),
        );
        await tester.pumpAndSettle();

        expect(
          find.textContaining(
            'Gnani AI voice integration is not configured yet',
          ),
          findsOneWidget,
        );
        final recordButton = tester.widget<OutlinedButton>(
          find.byKey(const ValueKey('voice_record_placeholder_button')),
        );
        expect(recordButton.onPressed, isNull);
        expect(_isCheckButtonEnabled(tester), isFalse);

        await tester.enterText(
          find.byKey(const ValueKey('voice_manual_transcript_field')),
          'Caller claimed a parcel fee was overdue.',
        );
        await tester.pump();
        expect(_isCheckButtonEnabled(tester), isTrue);
      },
    );

    testWidgets(
      'loading a synthetic sample submits to backend and shows honest unavailable state',
      (
        tester,
      ) async {
        // TEST MOCK: simulates Serverpod returning n8n_not_configured.
        final completer = Completer<ScanAnalysisResult>();
        _setViewport(tester, const Size(1280, 900));
        await tester.pumpWidget(
          _buildTestApp(
            submitScanMock: (request) {
              expect(request.channel, ScanChannel.sms);
              expect(request.isSynthetic, isTrue);
              return completer.future;
            },
          ),
        );
        await tester.pumpAndSettle();

        final sampleCard = find.byKey(const ValueKey('sample_card_sample_sms'));
        await tester.ensureVisible(sampleCard);
        await tester.tap(sampleCard);
        await tester.pumpAndSettle();

        expect(find.text('SYNTHETIC SAMPLE'), findsOneWidget);
        expect(_isCheckButtonEnabled(tester), isTrue);

        final checkButton = find.byKey(const ValueKey('check_message_button'));
        await tester.ensureVisible(checkButton);
        await tester.tap(checkButton);
        await tester.pump();

        // Loading state disables the button and shows progress copy.
        expect(find.text('Checking...'), findsOneWidget);
        expect(_isCheckButtonEnabled(tester), isFalse);

        completer.complete(
          ScanAnalysisResult(
            schemaVersion: '1.0',
            status: ScanStatus.analysisUnavailable,
            summary:
                'Automated analysis is unavailable because n8n is not configured.',
            evidenceItems: const [],
            linkFindings: const [],
            reviewNeeded: false,
            reviewQueueStatus: 'not_needed',
            analyzedAt: DateTime.utc(2026, 12, 19),
            n8nConfigured: false,
            errorCode: 'n8n_not_configured',
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('analysis_unavailable_card')),
          findsOneWidget,
        );
        expect(find.textContaining('n8n_not_configured'), findsOneWidget);
      },
    );

    testWidgets(
      'displays distinct completed, needs-review, and validation error states (TEST MOCK)',
      (tester) async {
        // TEST MOCK: verifies UI rendering for structured backend responses.
        var mode = 'completed';
        _setViewport(tester, const Size(1280, 900));
        await tester.pumpWidget(
          _buildTestApp(
            submitScanMock: (request) async {
              if (mode == 'validation') {
                throw ScanValidationException(
                  code: 'invalid_url',
                  message: 'Server rejected URL format.',
                );
              }
              if (mode == 'review') {
                return ScanAnalysisResult(
                  schemaVersion: '1.0',
                  status: ScanStatus.needsHumanReview,
                  summary: 'Signals are unclear; queued for human review.',
                  evidenceItems: const [],
                  linkFindings: const [],
                  reviewNeeded: true,
                  reviewCaseId: 'PG-TEST-1234',
                  reviewQueueStatus: 'queued',
                  analyzedAt: DateTime.utc(2026, 12, 19),
                  n8nConfigured: true,
                );
              }
              return ScanAnalysisResult(
                schemaVersion: '1.0',
                status: ScanStatus.analysisCompleted,
                summary:
                    '[MOCK] Urgency wording found; link reputation unknown.',
                evidenceItems: [
                  EvidenceItem(
                    code: 'urgency',
                    label: 'Urgent wording',
                    detail: 'Pressures quick action.',
                    severity: EvidenceSeverity.caution,
                    source: 'mock_n8n',
                  ),
                ],
                linkFindings: [
                  LinkFinding(
                    defangedUrl: 'hxxps://portal-demo[.]example/auth',
                    reputationStatus: ReputationStatus.unknown,
                    source: 'mock_threat_intel',
                    detail: 'Threat intel unavailable.',
                  ),
                ],
                reviewNeeded: false,
                reviewQueueStatus: 'not_needed',
                analyzedAt: DateTime.utc(2026, 12, 19),
                n8nConfigured: true,
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        final sampleCard = find.byKey(const ValueKey('sample_card_sample_sms'));
        await tester.ensureVisible(sampleCard);
        await tester.tap(sampleCard);
        await tester.pumpAndSettle();

        final checkButton = find.byKey(const ValueKey('check_message_button'));
        await tester.ensureVisible(checkButton);
        await tester.tap(checkButton);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('analysis_completed_card')),
          findsOneWidget,
        );
        expect(
          find.text('hxxps://portal-demo[.]example/auth'),
          findsOneWidget,
        );

        mode = 'review';
        await tester.ensureVisible(checkButton);
        await tester.tap(checkButton);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('analysis_needs_review_card')),
          findsOneWidget,
        );
        expect(find.textContaining('PG-TEST-1234'), findsOneWidget);

        mode = 'validation';
        await tester.ensureVisible(checkButton);
        await tester.tap(checkButton);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('submission_error_banner')),
          findsOneWidget,
        );
        expect(find.text('Server rejected URL format.'), findsOneWidget);
      },
    );

    testWidgets(
      'image-only screenshot keeps OCR pending without calling backend',
      (tester) async {
        var backendCalled = false;
        final picker = _FakeScreenshotPicker(
          ScreenshotPickSuccess(
            UploadedScreenshot(
              fileName: 'only_image.png',
              bytes: _kValidPngBytes,
              extension: 'png',
            ),
          ),
        );
        _setViewport(tester, const Size(1280, 900));
        await tester.pumpWidget(
          _buildTestApp(
            picker: picker,
            submitScanMock: (_) async {
              backendCalled = true;
              throw StateError('Should not be called for image-only upload');
            },
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('plus_attachment_button')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('attachment_option_screenshot')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('pick_screenshot_button')));
        await tester.pumpAndSettle();

        final checkButton = find.byKey(const ValueKey('check_message_button'));
        await tester.ensureVisible(checkButton);
        await tester.tap(checkButton);
        await tester.pumpAndSettle();

        expect(backendCalled, isFalse);
        expect(
          find.byKey(const ValueKey('analysis_unavailable_card')),
          findsOneWidget,
        );
        expect(find.textContaining('ocr_pending'), findsOneWidget);
      },
    );

    testWidgets(
      'navigation switches across all sections and starter server check handles responses',
      (
        tester,
      ) async {
        _setViewport(tester, const Size(1280, 900));
        await tester.pumpWidget(
          _buildTestApp(starterPing: () async => 'Hello PhishGuard'),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('nav_item_jobOffers')));
        await tester.pumpAndSettle();
        expect(
          find.text('Screen suspicious job offers safely'),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const ValueKey('nav_item_humanReview')));
        await tester.pumpAndSettle();
        expect(find.text('Human Review Queue'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('nav_item_scamTrends')));
        await tester.pumpAndSettle();
        expect(find.text('Community Scam Trends'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('nav_item_howItWorks')));
        await tester.pumpAndSettle();
        expect(find.text('How PhishGuard is built to work'), findsOneWidget);

        final pingButton = find.byKey(
          const ValueKey('verify_server_connection_button'),
        );
        await tester.ensureVisible(pingButton);
        await tester.tap(pingButton);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Starter server responded: Hello PhishGuard'),
          findsOneWidget,
        );
      },
    );
  });

  group('validateScreenshotBytes', () {
    test('rejects invalid extensions and oversized payloads', () {
      final invalidExt = validateScreenshotBytes(
        fileName: 'notes.txt',
        bytes: Uint8List.fromList([1, 2, 3]),
      );
      expect(invalidExt, isA<ScreenshotPickFailure>());

      final empty = validateScreenshotBytes(
        fileName: 'blank.png',
        bytes: Uint8List(0),
      );
      expect(empty, isA<ScreenshotPickFailure>());

      final oversize = validateScreenshotBytes(
        fileName: 'huge.png',
        bytes: Uint8List(ScreenshotConstraints.maxBytes + 1),
      );
      expect(oversize, isA<ScreenshotPickFailure>());

      final valid = validateScreenshotBytes(
        fileName: 'chat.JPG',
        bytes: _kValidPngBytes,
      );
      expect(valid, isA<ScreenshotPickSuccess>());
    });
  });
}
