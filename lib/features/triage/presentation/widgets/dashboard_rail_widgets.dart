import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/utils/emergency_launcher.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

/// Quick emergency dial card docked at the bottom of the desktop side rail.
class QuickSosCard extends StatelessWidget {
  /// Creates a compact verified emergency dial tile for [resource].
  const QuickSosCard({
    super.key,
    required this.resource,
    required this.strings,
    required this.localeCode,
  });

  /// Primary verified emergency resource (typically `112`).
  final VerifiedResource resource;

  /// Active localized UI strings.
  final AppStrings strings;

  /// Active locale code (`en` or `hi`).
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.glassFillElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    strings.quickSosLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.verifiedContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  strings.verifiedBadge,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onVerifiedContainer,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      resource.phoneNumber,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    Text(
                      resource.serviceName(localeCode),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => EmergencyLauncher.callOrCopy(
                  context,
                  phoneNumber: resource.phoneNumber,
                  strings: strings,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.verifiedDeep,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(68, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: Semantics(
                  label:
                      '${strings.callNow} ${resource.phoneNumber} (${resource.serviceName(localeCode)})',
                  child: ExcludeSemantics(child: Text(strings.callNow)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Interactive section navigation item inside [DashboardSidePanel].
class SideNavTile extends StatelessWidget {
  /// Creates a `48dp` reachable side-panel section tab tile.
  const SideNavTile({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  /// Leading unfilled Lucide icon.
  final IconData icon;

  /// Human-readable section title.
  final String label;

  /// Descriptive screen-reader announcement including counts.
  final String semanticLabel;

  /// Highlights the tile as active when true.
  final bool selected;

  /// Callback invoked when tapped or activated via keyboard.
  final VoidCallback onTap;

  /// Optional compact metric pill aligned on the trailing edge.
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: Material(
        color: selected
            ? colors.primaryAccent.withValues(alpha: 0.14)
            : colors.glassFillElevated,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: ExcludeSemantics(
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? colors.primaryAccent : colors.glassBorder,
                ),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    icon,
                    size: 18,
                    color: selected ? colors.primaryAccent : colors.textMuted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelLarge?.copyWith(
                        color: selected
                            ? colors.primaryAccent
                            : colors.textPrimary,
                      ),
                    ),
                  ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? colors.primaryAccent
                            : colors.glassFill,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badge!,
                        style: textTheme.labelSmall?.copyWith(
                          fontSize: 11,
                          color: selected
                              ? colors.onPrimaryAccent
                              : colors.textMuted,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
