import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/glass_decoration.dart';
import 'package:lifebridge_ai/core/utils/emergency_launcher.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Displays audited Indian official emergency helplines & Google Maps search links.
class VerifiedResourcesCard extends StatelessWidget {
  const VerifiedResourcesCard({
    super.key,
    required this.resources,
    required this.mapsQueries,
    required this.strings,
    required this.localeCode,
  });

  final List<VerifiedResource> resources;
  final List<String> mapsQueries;
  final AppStrings strings;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return GlassCard(
      enableBlur: false,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    strings.verifiedResourcesTitle,
                    style: textTheme.titleLarge,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.verifiedContainer,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: colors.verified.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      LucideIcons.badgeCheck,
                      size: 14,
                      color: colors.verifiedDeep,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      strings.verifiedBadge,
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.onVerifiedContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final VerifiedResource res in resources)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.glassFillElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.glassBorder),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              SelectableText(
                                res.secondaryNumber != null
                                    ? '${res.phoneNumber} / ${res.secondaryNumber}'
                                    : res.phoneNumber,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              Text(
                                res.serviceName(localeCode),
                                style: textTheme.labelLarge,
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            res.description(localeCode),
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        boxShadow:
                            GlassDecoration.verifiedButtonShadows(colors),
                      ),
                      child: Semantics(
                        button: true,
                        label:
                            '${strings.callNow} ${res.phoneNumber} (${res.serviceName(localeCode)})',
                        excludeSemantics: true,
                        child: ElevatedButton.icon(
                          onPressed: () => EmergencyLauncher.callOrCopy(
                            context,
                            phoneNumber: res.phoneNumber,
                            strings: strings,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.verifiedDeep,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(86, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          icon: const Icon(LucideIcons.phone, size: 16),
                          label: Text(strings.callNow),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (mapsQueries.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                strings.nearbyMapsTitle,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: mapsQueries
                  .map(
                    (String query) => Semantics(
                      button: true,
                      label: strings.findOnMapsLabel(query),
                      excludeSemantics: true,
                      child: OutlinedButton.icon(
                        onPressed: () => EmergencyLauncher.openMapsSearch(
                          context,
                          query: query,
                        ),
                        icon: Icon(
                          LucideIcons.mapPinned,
                          size: 16,
                          color: colors.primaryAccent,
                        ),
                        label: Text(query),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
