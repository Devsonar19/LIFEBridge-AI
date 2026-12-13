import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';

/// Multi-layered glassmorphism decorations and shadow recipes.
class GlassDecoration {
  GlassDecoration._();

  static List<BoxShadow> cardShadows(AppColors colors) {
    if (colors.isDark) {
      return const <BoxShadow>[
        BoxShadow(
          color: Color(0x66000000),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
        BoxShadow(
          color: Color(0x80000000),
          blurRadius: 28,
          spreadRadius: -4,
          offset: Offset(0, 14),
        ),
      ];
    }
    return const <BoxShadow>[
      BoxShadow(
        color: Color(0x0F0F172A),
        blurRadius: 4,
        offset: Offset(0, 2),
      ),
      BoxShadow(
        color: Color(0x120F172A),
        blurRadius: 16,
        spreadRadius: -2,
        offset: Offset(0, 8),
      ),
      BoxShadow(
        color: Color(0x0D1E293B),
        blurRadius: 36,
        spreadRadius: -4,
        offset: Offset(0, 20),
      ),
    ];
  }

  static List<BoxShadow> primaryButtonShadows(AppColors colors) {
    return <BoxShadow>[
      BoxShadow(
        color: colors.primaryAccent.withValues(alpha: 0.32),
        blurRadius: 20,
        spreadRadius: -2,
        offset: const Offset(0, 10),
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
      gradient: tintColor == null
          ? LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                (elevated ? colors.glassFillElevated : colors.glassFill),
                (elevated ? colors.glassFillElevated : colors.glassFill)
                    .withValues(alpha: colors.isDark ? 0.85 : 0.92),
              ],
            )
          : null,
    );
  }
}
