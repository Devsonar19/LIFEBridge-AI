import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/app_typography.dart';

/// Builds accessible Clean White (Light) and Deep Dark [ThemeData].
class AppTheme {
  AppTheme._();

  static ThemeData light({String localeCode = 'en'}) {
    return _build(colors: AppColors.light, localeCode: localeCode);
  }

  static ThemeData dark({String localeCode = 'en'}) {
    return _build(colors: AppColors.dark, localeCode: localeCode);
  }

  static ThemeData _build({
    required AppColors colors,
    required String localeCode,
  }) {
    final Brightness brightness =
        colors.isDark ? Brightness.dark : Brightness.light;
    final TextTheme textTheme = AppTypography.buildTextTheme(
      primaryInk: colors.textPrimary,
      secondaryInk: colors.textSecondary,
      localeCode: localeCode,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.canvas,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.primaryAccent,
        onPrimary: colors.onPrimaryAccent,
        secondary: colors.verified,
        onSecondary: Colors.white,
        error: colors.critical,
        onError: Colors.white,
        surface: colors.glassFillElevated,
        onSurface: colors.textPrimary,
      ),
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[colors],
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: colors.primaryAccent,
          foregroundColor: colors.onPrimaryAccent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: colors.textPrimary,
          side: BorderSide(color: colors.glassBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: colors.textPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        border: InputBorder.none,
        hintStyle: textTheme.bodyLarge?.copyWith(color: colors.textMuted),
      ),
      dividerColor: colors.glassBorder,
    );
  }
}
