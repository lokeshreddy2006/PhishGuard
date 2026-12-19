// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'client.dart';
import 'screens/phishguard_shell.dart';
import 'theme/phishguard_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const ProviderScope(child: PhishGuardApp()));
}

/// Root widget for PhishGuard (internal package name remains `phisguard`).
class PhishGuardApp extends StatelessWidget {
  const PhishGuardApp({
    super.key,
    this.useGoogleFonts = true,
  });

  /// Can be disabled in automated widget tests that run without network access.
  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PhishGuard',
      debugShowCheckedModeBanner: false,
      theme: PhishGuardTheme.light(useGoogleFonts: useGoogleFonts),
      themeMode: ThemeMode.light,
      home: const PhishGuardShell(),
    );
  }
}
