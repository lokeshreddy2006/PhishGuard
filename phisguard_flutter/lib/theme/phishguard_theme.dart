// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for PhishGuard.
///
/// Palette direction: warm off-white canvas, deep teal primary accent,
/// dark navy typography, crisp neutral borders, and accessible status colors.
abstract final class PhishGuardColors {
  // Surfaces & canvas
  static const Color background = Color(0xFFF7F6F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF1EFE9);
  static const Color surfaceElevated = Color(0xFFFCFBF8);

  // Borders
  static const Color border = Color(0xFFDFDDD5);
  static const Color borderStrong = Color(0xFFC8C4B9);

  // Brand accents (deep teal)
  static const Color primary = Color(0xFF0F5C5C);
  static const Color primaryDark = Color(0xFF0A4343);
  static const Color primaryLight = Color(0xFF197573);
  static const Color primarySoft = Color(0xFFE6F1F0);
  static const Color primaryBorder = Color(0xFFB6D4D2);

  // Typography (dark navy)
  static const Color navy = Color(0xFF0E1F2F);
  static const Color textSecondary = Color(0xFF3E5163);
  static const Color textMuted = Color(0xFF5E7080);

  // Privacy / warning (warm amber, high contrast)
  static const Color warningBg = Color(0xFFFDF5E6);
  static const Color warningBorder = Color(0xFFE7CA8C);
  static const Color warningText = Color(0xFF724900);
  static const Color warningIcon = Color(0xFF9C6400);

  // Error / validation
  static const Color error = Color(0xFF9E2A2B);
  static const Color errorBg = Color(0xFFFCEEEE);
  static const Color errorBorder = Color(0xFFE6BABA);

  // Info / neutral notice
  static const Color infoBg = Color(0xFFEEF4F7);
  static const Color infoBorder = Color(0xFFC6D8E0);
  static const Color infoText = Color(0xFF1C4658);

  // Subtle status success (for starter server connectivity verification only)
  static const Color success = Color(0xFF1B6B4D);
  static const Color successBg = Color(0xFFE8F4EE);
  static const Color successBorder = Color(0xFFB3DAC7);
}

/// Consistent spacing scale for PhishGuard layouts.
abstract final class PhishGuardSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;

  static const double maxContentWidth = 1120;
  static const double maxHeroCardWidth = 760;
}

/// Consistent border radii across PhishGuard components.
abstract final class PhishGuardRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 22;
  static const double pill = 999;
}

/// Breakpoints for responsive layouts.
abstract final class PhishGuardBreakpoints {
  static const double mobile = 640;
  static const double tablet = 900;
}

/// Builds the Material 3 light theme for PhishGuard.
abstract final class PhishGuardTheme {
  static ThemeData light({bool useGoogleFonts = true}) {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: PhishGuardColors.primary,
      onPrimary: Colors.white,
      primaryContainer: PhishGuardColors.primarySoft,
      onPrimaryContainer: PhishGuardColors.primaryDark,
      secondary: PhishGuardColors.navy,
      onSecondary: Colors.white,
      secondaryContainer: PhishGuardColors.surfaceSubtle,
      onSecondaryContainer: PhishGuardColors.navy,
      tertiary: PhishGuardColors.primaryLight,
      onTertiary: Colors.white,
      error: PhishGuardColors.error,
      onError: Colors.white,
      errorContainer: PhishGuardColors.errorBg,
      onErrorContainer: PhishGuardColors.error,
      surface: PhishGuardColors.surface,
      onSurface: PhishGuardColors.navy,
      onSurfaceVariant: PhishGuardColors.textSecondary,
      outline: PhishGuardColors.borderStrong,
      outlineVariant: PhishGuardColors.border,
      shadow: Color(0x140E1F2F),
    );

    final baseText = ThemeData.light(useMaterial3: true).textTheme;
    final bodyTheme = useGoogleFonts
        ? GoogleFonts.interTextTheme(baseText)
        : baseText;
    final displayFont = useGoogleFonts
        ? GoogleFonts.plusJakartaSans
        : ({
            double? fontSize,
            FontWeight? fontWeight,
            double? height,
            double? letterSpacing,
            Color? color,
          }) => TextStyle(
            fontSize: fontSize,
            fontWeight: fontWeight,
            height: height,
            letterSpacing: letterSpacing,
            color: color,
          );

    final textTheme = bodyTheme.copyWith(
      displaySmall: displayFont(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -0.9,
        color: PhishGuardColors.navy,
      ),
      headlineLarge: displayFont(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.18,
        letterSpacing: -0.6,
        color: PhishGuardColors.navy,
      ),
      headlineMedium: displayFont(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.24,
        letterSpacing: -0.35,
        color: PhishGuardColors.navy,
      ),
      titleLarge: displayFont(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.2,
        color: PhishGuardColors.navy,
      ),
      titleMedium: bodyTheme.titleMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: PhishGuardColors.navy,
      ),
      titleSmall: bodyTheme.titleSmall?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: PhishGuardColors.navy,
      ),
      bodyLarge: bodyTheme.bodyLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: PhishGuardColors.textSecondary,
      ),
      bodyMedium: bodyTheme.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: PhishGuardColors.textSecondary,
      ),
      bodySmall: bodyTheme.bodySmall?.copyWith(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: PhishGuardColors.textMuted,
      ),
      labelLarge: bodyTheme.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelMedium: bodyTheme.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.25,
      ),
      labelSmall: bodyTheme.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: PhishGuardColors.background,
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: PhishGuardColors.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PhishGuardColors.surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: PhishGuardColors.textMuted,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: PhishGuardColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
        floatingLabelStyle: textTheme.labelMedium?.copyWith(
          color: PhishGuardColors.primary,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PhishGuardRadii.md),
          borderSide: const BorderSide(color: PhishGuardColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PhishGuardRadii.md),
          borderSide: const BorderSide(color: PhishGuardColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PhishGuardRadii.md),
          borderSide: const BorderSide(
            color: PhishGuardColors.primary,
            width: 1.6,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PhishGuardRadii.md),
          borderSide: const BorderSide(
            color: PhishGuardColors.error,
            width: 1.2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PhishGuardRadii.md),
          borderSide: const BorderSide(
            color: PhishGuardColors.error,
            width: 1.6,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: PhishGuardColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: PhishGuardColors.surfaceSubtle,
          disabledForegroundColor: PhishGuardColors.textMuted,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PhishGuardRadii.md),
          ),
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PhishGuardColors.navy,
          side: const BorderSide(color: PhishGuardColors.borderStrong),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PhishGuardRadii.md),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PhishGuardColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: PhishGuardColors.navy,
          borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
        ),
        textStyle: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        waitDuration: const Duration(milliseconds: 350),
      ),
      focusColor: PhishGuardColors.primarySoft,
      hoverColor: PhishGuardColors.surfaceSubtle.withValues(alpha: 0.7),
    );
  }
}
