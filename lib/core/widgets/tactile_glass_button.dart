import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/animated_press_scale.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Shared responsive frosted-glass action button used in multimodal intake.
class TactileGlassButton extends StatelessWidget {
  /// Creates a tactile glass button with minimum 48x52 dp hit area.
  const TactileGlassButton({
    super.key,
    required this.icon,
    required this.label,
    this.compact = false,
    this.isLoading = false,
    this.backgroundColor,
    this.foregroundColor,
    this.iconColor,
    this.borderColor,
    this.onTap,
  });

  /// Leading icon displayed beside or above [label].
  final IconData icon;

  /// Human-readable action text.
  final String label;

  /// Stacks icon above label on narrow mobile screens (`< 520px`).
  final bool compact;

  /// Displays a reduced-motion-aware loading indicator when true.
  final bool isLoading;

  /// Optional custom surface fill color.
  final Color? backgroundColor;

  /// Optional custom text color.
  final Color? foregroundColor;

  /// Optional custom icon color.
  final Color? iconColor;

  /// Optional custom border color.
  final Color? borderColor;

  /// Callback invoked when tapped; null disables the control.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color effectiveFg = foregroundColor ?? colors.textPrimary;
    final Color effectiveIcon = iconColor ?? colors.primaryAccent;

    final Widget leading = isLoading
        ? (reduceMotion
              ? Icon(LucideIcons.hourglass, size: 18, color: effectiveIcon)
              : const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ))
        : Icon(icon, size: 19, color: effectiveIcon);

    return AnimatedPressScale(
      enabled: onTap != null,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          backgroundColor: backgroundColor ?? colors.glassFill,
          foregroundColor: effectiveFg,
          side: BorderSide(
            color: borderColor ?? colors.outline.withValues(alpha: 0.65),
          ),
          shape: compact
              ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))
              : const StadiumBorder(),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 6 : 14,
            vertical: 10,
          ),
        ),
        child: compact
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  leading,
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(color: effectiveFg),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  leading,
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelLarge?.copyWith(color: effectiveFg),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
