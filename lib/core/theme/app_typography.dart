import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography scale pairing Inter with Noto Sans Devanagari fallback & tabular numbers.
class AppTypography {
  AppTypography._();

  static List<String> get _devanagariFallback => <String>[
    GoogleFonts.notoSansDevanagari().fontFamily ?? 'Noto Sans Devanagari',
  ];

  static TextTheme buildTextTheme({
    required Color primaryInk,
    required Color secondaryInk,
    required String localeCode,
  }) {
    final bool isHindi = localeCode == 'hi';
    final TextStyle base = isHindi
        ? GoogleFonts.notoSansDevanagari(color: primaryInk)
        : GoogleFonts.inter(
            color: primaryInk,
          ).copyWith(fontFamilyFallback: _devanagariFallback);

    return TextTheme(
      displaySmall: base.copyWith(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: isHindi ? 0 : -0.75,
        height: 1.22,
      ),
      headlineMedium: base.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: isHindi ? 0 : -0.4,
        height: 1.33,
      ),
      titleLarge: base.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: isHindi ? 0 : -0.2,
        height: 1.4,
      ),
      titleMedium: base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: isHindi ? 0 : -0.1,
        height: 1.45,
      ),
      bodyLarge: base.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.55,
      ),
      bodyMedium: base.copyWith(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.48,
      ),
      bodySmall: base.copyWith(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        color: secondaryInk,
        height: 1.45,
      ),
      labelLarge: base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      labelSmall: base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: isHindi ? 0 : 0.2,
      ),
    );
  }
}
