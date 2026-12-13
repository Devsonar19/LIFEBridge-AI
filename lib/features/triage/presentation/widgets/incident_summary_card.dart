import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/core/widgets/urgency_badge.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Displays incident urgency, category, user-reported facts, extracted entities,
/// and mandatory AI-assisted disclaimer pill.
class IncidentSummaryCard extends StatelessWidget {
  const IncidentSummaryCard({
    super.key,
    required this.result,
    required this.strings,
  });

  final TriageResult result;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String timeStr =
        DateFormat('dd MMM, HH:mm').format(result.createdAt);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              UrgencyBadge(
                urgencyKey: result.urgencyLevel.key,
                strings: strings,
              ),
              _MetaPill(
                icon: LucideIcons.tag,
                label: strings.categoryLabel(result.crisisCategory.key),
              ),
              _MetaPill(
                icon: LucideIcons.clock,
                label: '${result.id} • $timeStr',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(result.title, style: textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(
            result.urgencyReason,
            style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.glassFillElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.glassBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  strings.userReportedHeader,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.primaryAccent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(result.userReportedSummary, style: textTheme.bodyLarge),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _EntityChip(
                icon: LucideIcons.mapPin,
                label:
                    '${strings.locationLabel}: ${result.extractedEntities.locationText}',
              ),
              _EntityChip(
                icon: LucideIcons.users,
                label:
                    '${strings.peopleLabel}: ${result.extractedEntities.peopleAffected}',
              ),
              if (result.gpsCoordinates != null)
                _EntityChip(
                  icon: LucideIcons.navigation,
                  label: 'GPS: ${result.gpsCoordinates}',
                ),
              for (final String hazard
                  in result.extractedEntities.primaryHazards)
                _EntityChip(
                  icon: LucideIcons.triangleAlert,
                  label: hazard,
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: colors.moderateTint,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.moderate.withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(LucideIcons.shieldAlert, size: 15, color: colors.moderate),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    strings.aiDisclaimerPill,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.glassFillElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.glassBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13, color: colors.textSecondary),
          const SizedBox(width: 5),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _EntityChip extends StatelessWidget {
  const _EntityChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.glassFillElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.glassBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: colors.primaryAccent),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.textPrimary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
