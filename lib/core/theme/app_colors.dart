import 'package:flutter/material.dart';

/// Semantic and glassmorphism color palette meeting WCAG AA/AAA contrast targets.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.ambientGlow1,
    required this.ambientGlow2,
    required this.ambientGlow3,
    required this.glassFill,
    required this.glassFillElevated,
    required this.glassBorder,
    required this.outline,
    required this.glassHighlight,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primaryAccent,
    required this.onPrimaryAccent,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.critical,
    required this.criticalDeep,
    required this.criticalContainer,
    required this.onCriticalContainer,
    required this.highUrgency,
    required this.highUrgencyContainer,
    required this.onHighUrgencyContainer,
    required this.moderate,
    required this.moderateTint,
    required this.verified,
    required this.verifiedDeep,
    required this.verifiedContainer,
    required this.onVerifiedContainer,
    required this.isDark,
  });

  final Color canvas;
  final Color ambientGlow1;
  final Color ambientGlow2;
  final Color ambientGlow3;
  final Color glassFill;
  final Color glassFillElevated;
  final Color glassBorder;
  final Color outline;
  final Color glassHighlight;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primaryAccent;
  final Color onPrimaryAccent;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color critical;
  final Color criticalDeep;
  final Color criticalContainer;
  final Color onCriticalContainer;
  final Color highUrgency;
  final Color highUrgencyContainer;
  final Color onHighUrgencyContainer;
  final Color moderate;
  final Color moderateTint;
  final Color verified;
  final Color verifiedDeep;
  final Color verifiedContainer;
  final Color onVerifiedContainer;
  final bool isDark;

  /// Clean White (Light Mode — AAA text & >= 3:1 UI component boundaries).
  static const AppColors light = AppColors(
    canvas: Color(0xFFF8FAFC),
    ambientGlow1: Color(0x0D2563EB),
    ambientGlow2: Color(0x0C64748B),
    ambientGlow3: Color(0x0A10B981),
    glassFill: Color(0xCCFFFFFF), // high-opacity frosted white for AAA contrast
    glassFillElevated: Color(0xD9F8FAFC),
    glassBorder: Color(0x2E0F172A),
    outline: Color(0xFF64748B), // >= 4.5:1 UI border contrast on light glass
    glassHighlight: Color(0xE6FFFFFF),
    textPrimary: Color(0xFF0F172A), // ~17.5:1 AAA
    textSecondary: Color(0xFF334155), // ~10.2:1 AAA
    textMuted: Color(0xFF475569), // ~7.4:1 AAA
    primaryAccent: Color(0xFF1E40AF), // ~8.59:1 AAA with white
    onPrimaryAccent: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFEEF0FF),
    onPrimaryContainer: Color(0xFF002A78),
    critical: Color(0xFFB91C1C), // >= 6.4:1 on light glass
    criticalDeep: Color(0xFF991B1B), // ~8.2:1 AAA with white
    criticalContainer: Color(0xFFFFEDEB),
    onCriticalContainer: Color(0xFF68000A),
    highUrgency: Color(0xFFC2410C), // ~5.1:1 AA on light glass
    highUrgencyContainer: Color(0xFFFFEDE6),
    onHighUrgencyContainer: Color(0xFF552100),
    moderate: Color(0xFF92400E), // ~7.0:1 AAA on light glass
    moderateTint: Color(0x24EAB308),
    verified: Color(0xFF047857), // ~5.4:1 AA on light glass
    verifiedDeep: Color(0xFF065F46), // ~7.7:1 AAA with white
    verifiedContainer: Color(0xFFBEFFDB),
    onVerifiedContainer: Color(0xFF002113),
    isDark: false,
  );

  /// Deep Dark Mode (obsidian canvas for low-light / power-outage scenarios).
  static const AppColors dark = AppColors(
    canvas: Color(0xFF090D12),
    ambientGlow1: Color(0x1238BDF8),
    ambientGlow2: Color(0x0D94A3B8),
    ambientGlow3: Color(0x12EF4444),
    glassFill: Color(0xBA141B24),
    glassFillElevated: Color(0xCC090D12),
    glassBorder: Color(0x33FFFFFF),
    outline: Color(0xFF94A3B8), // >= 6.5:1 UI border contrast on dark glass
    glassHighlight: Color(0x1FFFFFFF),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    primaryAccent: Color(0xFF38BDF8),
    onPrimaryAccent: Color(0xFF090D12),
    primaryContainer: Color(0xFF00354A),
    onPrimaryContainer: Color(0xFFC4E7FF),
    critical: Color(0xFFF87171),
    criticalDeep: Color(0xFF991B1B),
    criticalContainer: Color(0xFFFFEDEB),
    onCriticalContainer: Color(0xFF68000A),
    highUrgency: Color(0xFFFB923C),
    highUrgencyContainer: Color(0xFFFFEDE6),
    onHighUrgencyContainer: Color(0xFF552100),
    moderate: Color(0xFFFACC15),
    moderateTint: Color(0x33EAB308),
    verified: Color(0xFF34D399),
    verifiedDeep: Color(0xFF065F46),
    verifiedContainer: Color(0xFFBEFFDB),
    onVerifiedContainer: Color(0xFF002113),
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
    Color? ambientGlow3,
    Color? glassFill,
    Color? glassFillElevated,
    Color? glassBorder,
    Color? outline,
    Color? glassHighlight,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primaryAccent,
    Color? onPrimaryAccent,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? critical,
    Color? criticalDeep,
    Color? criticalContainer,
    Color? onCriticalContainer,
    Color? highUrgency,
    Color? highUrgencyContainer,
    Color? onHighUrgencyContainer,
    Color? moderate,
    Color? moderateTint,
    Color? verified,
    Color? verifiedDeep,
    Color? verifiedContainer,
    Color? onVerifiedContainer,
    bool? isDark,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      ambientGlow1: ambientGlow1 ?? this.ambientGlow1,
      ambientGlow2: ambientGlow2 ?? this.ambientGlow2,
      ambientGlow3: ambientGlow3 ?? this.ambientGlow3,
      glassFill: glassFill ?? this.glassFill,
      glassFillElevated: glassFillElevated ?? this.glassFillElevated,
      glassBorder: glassBorder ?? this.glassBorder,
      outline: outline ?? this.outline,
      glassHighlight: glassHighlight ?? this.glassHighlight,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primaryAccent: primaryAccent ?? this.primaryAccent,
      onPrimaryAccent: onPrimaryAccent ?? this.onPrimaryAccent,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      critical: critical ?? this.critical,
      criticalDeep: criticalDeep ?? this.criticalDeep,
      criticalContainer: criticalContainer ?? this.criticalContainer,
      onCriticalContainer: onCriticalContainer ?? this.onCriticalContainer,
      highUrgency: highUrgency ?? this.highUrgency,
      highUrgencyContainer: highUrgencyContainer ?? this.highUrgencyContainer,
      onHighUrgencyContainer:
          onHighUrgencyContainer ?? this.onHighUrgencyContainer,
      moderate: moderate ?? this.moderate,
      moderateTint: moderateTint ?? this.moderateTint,
      verified: verified ?? this.verified,
      verifiedDeep: verifiedDeep ?? this.verifiedDeep,
      verifiedContainer: verifiedContainer ?? this.verifiedContainer,
      onVerifiedContainer: onVerifiedContainer ?? this.onVerifiedContainer,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      ambientGlow1:
          Color.lerp(ambientGlow1, other.ambientGlow1, t) ?? ambientGlow1,
      ambientGlow2:
          Color.lerp(ambientGlow2, other.ambientGlow2, t) ?? ambientGlow2,
      ambientGlow3:
          Color.lerp(ambientGlow3, other.ambientGlow3, t) ?? ambientGlow3,
      glassFill: Color.lerp(glassFill, other.glassFill, t) ?? glassFill,
      glassFillElevated:
          Color.lerp(glassFillElevated, other.glassFillElevated, t) ??
              glassFillElevated,
      glassBorder:
          Color.lerp(glassBorder, other.glassBorder, t) ?? glassBorder,
      outline: Color.lerp(outline, other.outline, t) ?? outline,
      glassHighlight:
          Color.lerp(glassHighlight, other.glassHighlight, t) ?? glassHighlight,
      textPrimary:
          Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      primaryAccent:
          Color.lerp(primaryAccent, other.primaryAccent, t) ?? primaryAccent,
      onPrimaryAccent:
          Color.lerp(onPrimaryAccent, other.onPrimaryAccent, t) ??
              onPrimaryAccent,
      primaryContainer:
          Color.lerp(primaryContainer, other.primaryContainer, t) ??
              primaryContainer,
      onPrimaryContainer:
          Color.lerp(onPrimaryContainer, other.onPrimaryContainer, t) ??
              onPrimaryContainer,
      critical: Color.lerp(critical, other.critical, t) ?? critical,
      criticalDeep:
          Color.lerp(criticalDeep, other.criticalDeep, t) ?? criticalDeep,
      criticalContainer:
          Color.lerp(criticalContainer, other.criticalContainer, t) ??
              criticalContainer,
      onCriticalContainer:
          Color.lerp(onCriticalContainer, other.onCriticalContainer, t) ??
              onCriticalContainer,
      highUrgency:
          Color.lerp(highUrgency, other.highUrgency, t) ?? highUrgency,
      highUrgencyContainer:
          Color.lerp(highUrgencyContainer, other.highUrgencyContainer, t) ??
              highUrgencyContainer,
      onHighUrgencyContainer:
          Color.lerp(onHighUrgencyContainer, other.onHighUrgencyContainer, t) ??
              onHighUrgencyContainer,
      moderate: Color.lerp(moderate, other.moderate, t) ?? moderate,
      moderateTint:
          Color.lerp(moderateTint, other.moderateTint, t) ?? moderateTint,
      verified: Color.lerp(verified, other.verified, t) ?? verified,
      verifiedDeep:
          Color.lerp(verifiedDeep, other.verifiedDeep, t) ?? verifiedDeep,
      verifiedContainer:
          Color.lerp(verifiedContainer, other.verifiedContainer, t) ??
              verifiedContainer,
      onVerifiedContainer:
          Color.lerp(onVerifiedContainer, other.onVerifiedContainer, t) ??
              onVerifiedContainer,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}
