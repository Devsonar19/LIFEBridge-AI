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
  /// Creates a verified resources card displaying [resources] and [mapsQueries].
  const VerifiedResourcesCard({
    super.key,
    required this.resources,
    required this.mapsQueries,
    required this.strings,
    required this.localeCode,
  });

  /// Audited static helplines matched from schema enum categories.
  final List<VerifiedResource> resources;

  /// Safe Google Maps facility queries (never AI-invented addresses).
  final List<String> mapsQueries;

  /// Active localized UI strings.
  final AppStrings strings;

  /// Active locale code (`en` or `hi`).
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      enableBlur: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _VerifiedResourcesHeader(strings: strings),
          const SizedBox(height: 14),
          for (final VerifiedResource res in resources)
            _VerifiedHelplineRow(
              resource: res,
              strings: strings,
              localeCode: localeCode,
            ),
          if (mapsQueries.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            _NearbyMapsSection(mapsQueries: mapsQueries, strings: strings),
          ],
        ],
      ),
    );
  }
}

class _VerifiedResourcesHeader extends StatelessWidget {
  const _VerifiedResourcesHeader({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: colors.verifiedContainer,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: colors.verified.withValues(alpha: 0.35)),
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
    );
  }
}

class _VerifiedHelplineRow extends StatelessWidget {
  const _VerifiedHelplineRow({
    required this.resource,
    required this.strings,
    required this.localeCode,
  });

  final VerifiedResource resource;
  final AppStrings strings;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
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
                        resource.secondaryNumber != null
                            ? '${resource.phoneNumber} / ${resource.secondaryNumber}'
                            : resource.phoneNumber,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      Text(
                        resource.serviceName(localeCode),
                        style: textTheme.labelLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    resource.description(localeCode),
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
                boxShadow: GlassDecoration.verifiedButtonShadows(colors),
              ),
              child: ElevatedButton.icon(
                onPressed: () => EmergencyLauncher.callOrCopy(
                  context,
                  phoneNumber: resource.phoneNumber,
                  strings: strings,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.verifiedDeep,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(86, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: const Icon(LucideIcons.phone, size: 16),
                label: Semantics(
                  label:
                      '${strings.callNow} ${resource.phoneNumber} (${resource.serviceName(localeCode)})',
                  child: ExcludeSemantics(child: Text(strings.callNow)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NearbyMapsSection extends StatelessWidget {
  const _NearbyMapsSection({required this.mapsQueries, required this.strings});

  final List<String> mapsQueries;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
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
                (String query) => OutlinedButton.icon(
                  onPressed: () =>
                      EmergencyLauncher.openMapsSearch(context, query: query),
                  icon: Icon(
                    LucideIcons.mapPinned,
                    size: 16,
                    color: colors.primaryAccent,
                  ),
                  label: Semantics(
                    label: strings.findOnMapsLabel(query),
                    child: ExcludeSemantics(child: Text(query)),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
