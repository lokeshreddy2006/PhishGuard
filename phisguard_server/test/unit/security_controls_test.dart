import 'package:phisguard_server/src/generated/protocol.dart';
import 'package:phisguard_server/src/scans/scan_validation.dart';
import 'package:phisguard_server/src/voice/voice_endpoint.dart';
import 'package:test/test.dart';

void main() {
  group('Enhanced PII masking', () {
    test(
      'redacts emails, formatted phones, account numbers, OTPs, and defangs URLs',
      () {
        final excerpt = ScanValidation.buildRedactedExcerpt(
          ScanRequest(
            channel: ScanChannel.email,
            messageText:
                '[DEMO] Contact user.test@demo-bank.example or +91 98765-43210. '
                'Account 123456789012 code 482910 at https://verify-demo.example/auth.',
            isSynthetic: true,
          ),
        );

        expect(excerpt, contains('[REDACTED-EMAIL]'));
        expect(excerpt, contains('[REDACTED-PHONE]'));
        expect(excerpt, contains('[REDACTED-ACCT]'));
        expect(excerpt, contains('[REDACTED-NUM]'));
        expect(excerpt, contains('hxxps://verify-demo[.]example/auth'));
        expect(excerpt, isNot(contains('user.test@demo-bank.example')));
        expect(excerpt, isNot(contains('98765-43210')));
        expect(excerpt, isNot(contains('123456789012')));
        expect(excerpt, isNot(contains('482910')));
      },
    );
  });

  group('VoiceEndpoint security controls', () {
    test(
      'VoiceRateLimiter blocks requests over window limit and resets after window',
      () {
        final limiter = VoiceRateLimiter(
          maxRequests: 2,
          window: const Duration(seconds: 60),
        );
        final t0 = DateTime.utc(2026, 12, 19, 18, 0, 0);

        expect(limiter.allow('user-a', now: t0), isTrue);
        expect(
          limiter.allow('user-a', now: t0.add(const Duration(seconds: 10))),
          isTrue,
        );
        expect(
          limiter.allow('user-a', now: t0.add(const Duration(seconds: 20))),
          isFalse,
        );
        // Separate caller is unaffected.
        expect(
          limiter.allow('user-b', now: t0.add(const Duration(seconds: 20))),
          isTrue,
        );
        // Allowed again after window expires.
        expect(
          limiter.allow('user-a', now: t0.add(const Duration(seconds: 61))),
          isTrue,
        );
      },
    );

    test('isVoiceAuthRequired locks production/staging by default', () {
      expect(
        isVoiceAuthRequired(runMode: 'development', environment: {}),
        isFalse,
      );
      expect(isVoiceAuthRequired(runMode: 'test', environment: {}), isFalse);
      expect(isVoiceAuthRequired(runMode: 'staging', environment: {}), isTrue);
      expect(
        isVoiceAuthRequired(runMode: 'production', environment: {}),
        isTrue,
      );
      expect(
        isVoiceAuthRequired(
          runMode: 'development',
          environment: {'PHISHGUARD_REQUIRE_VOICE_AUTH': 'true'},
        ),
        isTrue,
      );
    });
  });
}
