import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/glass_decoration.dart';

/// Single-blur frosted glass container matching the Stitch Design System.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.borderRadius = 20,
    this.elevated = false,
    this.tintColor,
    this.borderColor,
    this.enableBlur = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool elevated;
  final Color? tintColor;
  final Color? borderColor;
  final bool enableBlur;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final BorderRadius radius = BorderRadius.circular(borderRadius);

    final Widget surface = Container(
      padding: padding,
      decoration: GlassDecoration.surface(
        colors,
        radius: borderRadius,
        elevated: elevated,
        tintColor: tintColor,
        borderColor: borderColor,
      ),
      child: child,
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: GlassDecoration.cardShadows(colors),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: enableBlur
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: surface,
              )
            : surface,
      ),
    );
  }
}
