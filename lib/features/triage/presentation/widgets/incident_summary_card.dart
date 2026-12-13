import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/core/widgets/urgency_badge.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Displays incident urgency, category tag, AI-Assisted Triage badge,
/// user-reported facts, and metadata footer matching the Stitch Design System.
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
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  UrgencyBadge(
                    urgencyKey: result.urgencyLevel.key,
                    strings: strings,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          LucideIcons.tag,
                          size: 13,
                          color: colors.onPrimaryContainer,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          strings.categoryLabel(result.crisisCategory.key),
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: colors.glassFillElevated,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: colors.glassBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      LucideIcons.sparkles,
                      size: 13,
                      color: colors.textMuted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      strings.aiAssistedTag,
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(result.title, style: textTheme.headlineMedium),
          ),
          const SizedBox(height: 8),
          Text(
            result.urgencyReason,
            style: textTheme.bodyLarge?.copyWith(color: colors.textMuted),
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
                Text(result.userReportedSummary, style: textTheme.bodyMedium),
              ],
            ),
          ),
          if (result.extractedEntities.primaryHazards.isNotEmpty ||
              result.extractedEntities.peopleAffected != 'Unknown') ...<Widget>[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _EntityChip(
                  icon: LucideIcons.users,
                  label:
                      '${strings.peopleLabel}: ${result.extractedEntities.peopleAffected}',
                ),
                for (final String hazard
                    in result.extractedEntities.primaryHazards)
                  _EntityChip(
                    icon: LucideIcons.triangleAlert,
                    label: hazard,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.glassBorder)),
            ),
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              children: <Widget>[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(LucideIcons.mapPin, size: 15, color: colors.textMuted),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        result.gpsCoordinates ??
                            result.extractedEntities.locationText,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(LucideIcons.clock, size: 15, color: colors.textMuted),
                    const SizedBox(width: 6),
                    Text(
                      '${result.id} • $timeStr',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: colors.moderateTint,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: colors.moderate.withValues(alpha: 0.35),
              ),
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
