import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography scale pairing Plus Jakarta Sans / Inter with Noto Sans Devanagari fallback.
class AppTypography {
  AppTypography._();

  static List<String> get _devanagariFallback => <String>[
        GoogleFonts.notoSansDevanagari().fontFamily ?? 'Noto Sans Devanagari',
      ];

  /// Builds a dual-script [TextTheme] tailored to [localeCode] and ink colors.
  static TextTheme buildTextTheme({
    required Color primaryInk,
    required Color secondaryInk,
    required String localeCode,
  }) {
    final bool isHindi = localeCode == 'hi';
    final TextStyle displayBase = isHindi
        ? GoogleFonts.notoSansDevanagari(color: primaryInk)
        : GoogleFonts.plusJakartaSans(
            color: primaryInk,
          ).copyWith(fontFamilyFallback: _devanagariFallback);

    final TextStyle bodyBase = isHindi
        ? GoogleFonts.notoSansDevanagari(color: primaryInk)
        : GoogleFonts.inter(
            color: primaryInk,
          ).copyWith(fontFamilyFallback: _devanagariFallback);

    return TextTheme(
      headlineMedium: displayBase.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: isHindi ? 0 : -0.4,
        height: 1.25,
      ),
      titleLarge: displayBase.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: isHindi ? 0 : -0.2,
        height: 1.3,
      ),
      titleMedium: displayBase.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: isHindi ? 0 : -0.2,
        height: 1.35,
      ),
      bodyLarge: bodyBase.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodyMedium: bodyBase.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
      ),
      bodySmall: bodyBase.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: secondaryInk,
        height: 1.4,
      ),
      labelLarge: displayBase.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelSmall: displayBase.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: isHindi ? 0 : 0.6,
      ),
    );
  }
}
