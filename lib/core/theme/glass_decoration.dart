import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';

/// Multi-layered glassmorphism decorations and shadow recipes matching Stitch specs.
class GlassDecoration {
  GlassDecoration._();

  static List<BoxShadow> cardShadows(AppColors colors) {
    if (colors.isDark) {
      return const <BoxShadow>[
        BoxShadow(
          color: Color(0xA6000000),
          blurRadius: 44,
          spreadRadius: -12,
          offset: Offset(0, 20),
        ),
      ];
    }
    return const <BoxShadow>[
      BoxShadow(
        color: Color(0x0A0F172A),
        blurRadius: 6,
        offset: Offset(0, 2),
      ),
      BoxShadow(
        color: Color(0x140F172A),
        blurRadius: 40,
        spreadRadius: -12,
        offset: Offset(0, 18),
      ),
    ];
  }

  static List<BoxShadow> primaryButtonShadows(AppColors colors) {
    return <BoxShadow>[
      BoxShadow(
        color: colors.primaryAccent.withValues(alpha: colors.isDark ? 0.30 : 0.35),
        blurRadius: 25,
        spreadRadius: -5,
        offset: const Offset(0, 10),
      ),
    ];
  }

  static List<BoxShadow> sosShadows(AppColors colors) {
    return <BoxShadow>[
      BoxShadow(
        color: colors.critical.withValues(alpha: 0.32),
        blurRadius: 28,
        spreadRadius: -6,
        offset: const Offset(0, 12),
      ),
    ];
  }

  static List<BoxShadow> verifiedButtonShadows(AppColors colors) {
    return <BoxShadow>[
      BoxShadow(
        color: colors.verified.withValues(alpha: 0.30),
        blurRadius: 16,
        spreadRadius: -4,
        offset: const Offset(0, 6),
      ),
    ];
  }

  static BoxDecoration surface(
    AppColors colors, {
    double radius = 20,
    bool elevated = false,
    Color? tintColor,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: tintColor ?? (elevated ? colors.glassFillElevated : colors.glassFill),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? colors.glassBorder,
        width: 1,
      ),
    );
  }
}
