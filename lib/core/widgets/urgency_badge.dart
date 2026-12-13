import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';

/// High-contrast semantic dot badge (`CRITICAL`, `HIGH`, `MODERATE`, `LOW`).
class UrgencyBadge extends StatelessWidget {
  const UrgencyBadge({
    super.key,
    required this.urgencyKey,
    required this.strings,
  });

  final String urgencyKey;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final String normalized = urgencyKey.toUpperCase();

    late final Color dotColor;
    late final Color textColor;
    late final Color bgColor;
    late final Color borderColor;

    switch (normalized) {
      case 'CRITICAL':
        dotColor = colors.critical;
        textColor = colors.onCriticalContainer;
        bgColor = colors.criticalContainer;
        borderColor = colors.critical.withValues(alpha: 0.35);
      case 'HIGH':
        dotColor = colors.highUrgency;
        textColor = colors.onHighUrgencyContainer;
        bgColor = colors.highUrgencyContainer;
        borderColor = colors.highUrgency.withValues(alpha: 0.35);
      case 'MODERATE':
        dotColor = colors.moderate;
        textColor = colors.textPrimary;
        bgColor = colors.moderateTint;
        borderColor = colors.moderate.withValues(alpha: 0.45);
      default:
        dotColor = colors.verified;
        textColor = colors.onVerifiedContainer;
        bgColor = colors.verifiedContainer;
        borderColor = colors.verified.withValues(alpha: 0.35);
    }

    final String label = strings.urgencyLabel(normalized);

    return Semantics(
      label: strings.urgencySemantic(label),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: textColor,
                    letterSpacing: 0.6,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
