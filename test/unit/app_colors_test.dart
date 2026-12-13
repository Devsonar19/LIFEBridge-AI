import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';

double _contrastRatio(Color foreground, Color background) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();

  double luminance(Color c) {
    final Color opaque = c.a < 1.0 ? Color.alphaBlend(c, background) : c;
    return 0.2126 * channel(opaque.r) +
        0.7152 * channel(opaque.g) +
        0.0722 * channel(opaque.b);
  }

  final double l1 = luminance(foreground);
  final double l2 = luminance(background);
  final double bright = math.max(l1, l2);
  final double dark = math.min(l1, l2);
  return (bright + 0.05) / (dark + 0.05);
}

void main() {
  group('AppColors WCAG contrast & theme extension', () {
    test('light palette satisfies WCAG AA/AAA contrast ratios', () {
      const AppColors c = AppColors.light;
      final Color glassOverCanvas = Color.alphaBlend(c.glassFill, c.canvas);

      expect(_contrastRatio(c.textPrimary, glassOverCanvas), greaterThan(7.0));
      expect(
        _contrastRatio(c.textSecondary, glassOverCanvas),
        greaterThan(7.0),
      );
      expect(_contrastRatio(c.textMuted, glassOverCanvas), greaterThan(4.5));
      expect(
        _contrastRatio(c.onPrimaryAccent, c.primaryAccent),
        greaterThan(4.5),
      );
      expect(
        _contrastRatio(Colors.white, c.criticalDeep),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(Colors.white, c.verifiedDeep),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(c.onVerifiedContainer, c.verifiedContainer),
        greaterThan(7.0),
      );
      expect(
        _contrastRatio(c.onCriticalContainer, c.criticalContainer),
        greaterThan(7.0),
      );
    });

    test('dark palette satisfies WCAG AA/AAA contrast ratios', () {
      const AppColors c = AppColors.dark;
      final Color glassOverCanvas = Color.alphaBlend(c.glassFill, c.canvas);

      expect(_contrastRatio(c.textPrimary, glassOverCanvas), greaterThan(7.0));
      expect(
        _contrastRatio(c.textSecondary, glassOverCanvas),
        greaterThan(7.0),
      );
      expect(_contrastRatio(c.textMuted, glassOverCanvas), greaterThan(4.5));
      expect(
        _contrastRatio(c.onPrimaryAccent, c.primaryAccent),
        greaterThan(4.5),
      );
      expect(
        _contrastRatio(Colors.white, c.criticalDeep),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(Colors.white, c.verifiedDeep),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('copyWith and lerp interpolate cleanly', () {
      final AppColors copied = AppColors.light.copyWith(canvas: Colors.white);
      expect(copied.canvas, Colors.white);
      expect(copied.primaryAccent, AppColors.light.primaryAccent);

      final AppColors early = AppColors.light.lerp(AppColors.dark, 0.4);
      expect(early.isDark, isFalse);
      final AppColors end = AppColors.light.lerp(AppColors.dark, 1.0);
      expect(end.isDark, isTrue);
    });
  });
}
