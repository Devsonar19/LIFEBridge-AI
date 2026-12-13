import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// High-contrast semantic urgency badge (`CRITICAL`, `HIGH`, `MODERATE`, `LOW`).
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

    late final Color fg;
    late final Color bg;
    late final IconData icon;

    switch (normalized) {
      case 'CRITICAL':
        fg = colors.critical;
        bg = colors.criticalTint;
        icon = LucideIcons.siren;
      case 'HIGH':
        fg = colors.highUrgency;
        bg = colors.highUrgencyTint;
        icon = LucideIcons.triangleAlert;
      case 'MODERATE':
        fg = colors.moderate;
        bg = colors.moderateTint;
        icon = LucideIcons.circleAlert;
      default:
        fg = colors.verified;
        bg = colors.verifiedTint;
        icon = LucideIcons.info;
    }

    final String label = strings.urgencyLabel(normalized);

    return Semantics(
      label: 'Urgency level: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: fg.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
