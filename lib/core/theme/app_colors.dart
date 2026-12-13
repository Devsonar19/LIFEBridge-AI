import 'package:flutter/material.dart';

/// Semantic and glassmorphism color palette supporting Clean White and Deep Dark modes.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.ambientGlow1,
    required this.ambientGlow2,
    required this.glassFill,
    required this.glassFillElevated,
    required this.glassBorder,
    required this.glassHighlight,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primaryAccent,
    required this.onPrimaryAccent,
    required this.critical,
    required this.criticalTint,
    required this.highUrgency,
    required this.highUrgencyTint,
    required this.moderate,
    required this.moderateTint,
    required this.verified,
    required this.verifiedTint,
    required this.isDark,
  });

  final Color canvas;
  final Color ambientGlow1;
  final Color ambientGlow2;
  final Color glassFill;
  final Color glassFillElevated;
  final Color glassBorder;
  final Color glassHighlight;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primaryAccent;
  final Color onPrimaryAccent;
  final Color critical;
  final Color criticalTint;
  final Color highUrgency;
  final Color highUrgencyTint;
  final Color moderate;
  final Color moderateTint;
  final Color verified;
  final Color verifiedTint;
  final bool isDark;

  /// Clean White (Light Mode) palette.
  static const AppColors light = AppColors(
    canvas: Color(0xFFF8FAFC),
    ambientGlow1: Color(0x2438BDF8),
    ambientGlow2: Color(0x146366F1),
    glassFill: Color(0xB8FFFFFF),
    glassFillElevated: Color(0xDBFFFFFF),
    glassBorder: Color(0x140F172A),
    glassHighlight: Color(0xE6FFFFFF),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    primaryAccent: Color(0xFF2563EB),
    onPrimaryAccent: Color(0xFFFFFFFF),
    critical: Color(0xFFDC2626),
    criticalTint: Color(0x1FEF4444),
    highUrgency: Color(0xFFEA580C),
    highUrgencyTint: Color(0x1FF97316),
    moderate: Color(0xFFCA8A04),
    moderateTint: Color(0x24EAB308),
    verified: Color(0xFF059669),
    verifiedTint: Color(0x1F10B981),
    isDark: false,
  );

  /// Deep Dark Mode palette.
  static const AppColors dark = AppColors(
    canvas: Color(0xFF090D12),
    ambientGlow1: Color(0x1F38BDF8),
    ambientGlow2: Color(0x12EF4444),
    glassFill: Color(0xAD141B24),
    glassFillElevated: Color(0xC71E293B),
    glassBorder: Color(0x1FFFFFFF),
    glassHighlight: Color(0x29FFFFFF),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    primaryAccent: Color(0xFF38BDF8),
    onPrimaryAccent: Color(0xFF082F49),
    critical: Color(0xFFEF4444),
    criticalTint: Color(0x33EF4444),
    highUrgency: Color(0xFFF97316),
    highUrgencyTint: Color(0x33F97316),
    moderate: Color(0xFFEAB308),
    moderateTint: Color(0x33EAB308),
    verified: Color(0xFF10B981),
    verifiedTint: Color(0x3310B981),
    isDark: true,
  );

  /// Convenience accessor from [BuildContext].
  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ?? light;
  }

  @override
  AppColors copyWith({
    Color? canvas,
    Color? ambientGlow1,
    Color? ambientGlow2,
    Color? glassFill,
    Color? glassFillElevated,
    Color? glassBorder,
    Color? glassHighlight,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primaryAccent,
    Color? onPrimaryAccent,
    Color? critical,
    Color? criticalTint,
    Color? highUrgency,
    Color? highUrgencyTint,
    Color? moderate,
    Color? moderateTint,
    Color? verified,
    Color? verifiedTint,
    bool? isDark,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      ambientGlow1: ambientGlow1 ?? this.ambientGlow1,
      ambientGlow2: ambientGlow2 ?? this.ambientGlow2,
      glassFill: glassFill ?? this.glassFill,
      glassFillElevated: glassFillElevated ?? this.glassFillElevated,
      glassBorder: glassBorder ?? this.glassBorder,
      glassHighlight: glassHighlight ?? this.glassHighlight,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primaryAccent: primaryAccent ?? this.primaryAccent,
      onPrimaryAccent: onPrimaryAccent ?? this.onPrimaryAccent,
      critical: critical ?? this.critical,
      criticalTint: criticalTint ?? this.criticalTint,
      highUrgency: highUrgency ?? this.highUrgency,
      highUrgencyTint: highUrgencyTint ?? this.highUrgencyTint,
      moderate: moderate ?? this.moderate,
      moderateTint: moderateTint ?? this.moderateTint,
      verified: verified ?? this.verified,
      verifiedTint: verifiedTint ?? this.verifiedTint,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      ambientGlow1: Color.lerp(ambientGlow1, other.ambientGlow1, t) ?? ambientGlow1,
      ambientGlow2: Color.lerp(ambientGlow2, other.ambientGlow2, t) ?? ambientGlow2,
      glassFill: Color.lerp(glassFill, other.glassFill, t) ?? glassFill,
      glassFillElevated: Color.lerp(glassFillElevated, other.glassFillElevated, t) ?? glassFillElevated,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t) ?? glassBorder,
      glassHighlight: Color.lerp(glassHighlight, other.glassHighlight, t) ?? glassHighlight,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      primaryAccent: Color.lerp(primaryAccent, other.primaryAccent, t) ?? primaryAccent,
      onPrimaryAccent: Color.lerp(onPrimaryAccent, other.onPrimaryAccent, t) ?? onPrimaryAccent,
      critical: Color.lerp(critical, other.critical, t) ?? critical,
      criticalTint: Color.lerp(criticalTint, other.criticalTint, t) ?? criticalTint,
      highUrgency: Color.lerp(highUrgency, other.highUrgency, t) ?? highUrgency,
      highUrgencyTint: Color.lerp(highUrgencyTint, other.highUrgencyTint, t) ?? highUrgencyTint,
      moderate: Color.lerp(moderate, other.moderate, t) ?? moderate,
      moderateTint: Color.lerp(moderateTint, other.moderateTint, t) ?? moderateTint,
      verified: Color.lerp(verified, other.verified, t) ?? verified,
      verifiedTint: Color.lerp(verifiedTint, other.verifiedTint, t) ?? verifiedTint,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}
