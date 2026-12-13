import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/glass_decoration.dart';
import 'package:lifebridge_ai/core/utils/emergency_launcher.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/core/widgets/urgency_badge.dart';
import 'package:lifebridge_ai/features/report/presentation/sitrep_sheet.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_bloc.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Sections displayed in the single-viewport triage dashboard.
enum DashboardTab { overview, actionPlan, helplines, sitRep }

/// Docked frosted glass navigation rail for desktop/tablet viewports (`>= 640px`).
/// Uses explicit [FocusTraversalOrder] so keyboard Tab moves from navigation tabs
/// (`1.0`) to the active main content pane (`2.0`) before secondary actions (`3.0`).
class DashboardSidePanel extends StatelessWidget {
  const DashboardSidePanel({
    super.key,
    required this.result,
    required this.strings,
    required this.localeCode,
    required this.activeTab,
    required this.onSelectTab,
  });

  final TriageResult result;
  final AppStrings strings;
  final String localeCode;
  final DashboardTab activeTab;
  final void Function(DashboardTab tab) onSelectTab;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final VerifiedResource? primaryRes = result.verifiedResources.isNotEmpty
        ? result.verifiedResources.first
        : null;
    final int doneCount = result.checkedDoIndices.length;
    final int totalDo = result.doNowSteps.length;

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: <Widget>[
              UrgencyBadge(
                urgencyKey: result.urgencyLevel.key,
                strings: strings,
              ),
              Text(
                result.id,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: FocusTraversalOrder(
              order: const NumericFocusOrder(1.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _SideNavTile(
                      icon: LucideIcons.layoutDashboard,
                      label: strings.navOverview,
                      badge: result.visualObservations.isNotEmpty
                          ? '${result.visualObservations.length}'
                          : null,
                      semanticLabel: result.visualObservations.isNotEmpty
                          ? '${strings.navOverview}, ${strings.hazardsCount(result.visualObservations.length)}'
                          : strings.navOverview,
                      selected: activeTab == DashboardTab.overview,
                      onTap: () => onSelectTab(DashboardTab.overview),
                    ),
                    const SizedBox(height: 8),
                    _SideNavTile(
                      icon: LucideIcons.listChecks,
                      label: strings.navActionPlan,
                      badge: '$doneCount/$totalDo',
                      semanticLabel:
                          '${strings.navActionPlan}, $doneCount of $totalDo',
                      selected: activeTab == DashboardTab.actionPlan,
                      onTap: () => onSelectTab(DashboardTab.actionPlan),
                    ),
                    const SizedBox(height: 8),
                    _SideNavTile(
                      icon: LucideIcons.phoneCall,
                      label: strings.navHelplines,
                      badge: '${result.verifiedResources.length}',
                      semanticLabel:
                          '${strings.navHelplines}, ${result.verifiedResources.length} ${strings.verifiedBadge}',
                      selected: activeTab == DashboardTab.helplines,
                      onTap: () => onSelectTab(DashboardTab.helplines),
                    ),
                    const SizedBox(height: 8),
                    _SideNavTile(
                      icon: LucideIcons.fileText,
                      label: strings.navSitRep,
                      semanticLabel: strings.navSitRep,
                      selected: activeTab == DashboardTab.sitRep,
                      onTap: () => onSelectTab(DashboardTab.sitRep),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FocusTraversalOrder(
            order: const NumericFocusOrder(3.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (primaryRes != null) ...<Widget>[
                  Container(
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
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
                                    primaryRes.phoneNumber,
                                    style: textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: const <FontFeature>[
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    primaryRes.serviceName(localeCode),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Semantics(
                              button: true,
                              label:
                                  '${strings.callNow} ${primaryRes.phoneNumber} (${primaryRes.serviceName(localeCode)})',
                              excludeSemantics: true,
                              child: ElevatedButton(
                                onPressed: () => EmergencyLauncher.callOrCopy(
                                  context,
                                  phoneNumber: primaryRes.phoneNumber,
                                  strings: strings,
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colors.verifiedDeep,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(68, 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                ),
                                child: Text(strings.callNow),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: GlassDecoration.primaryButtonShadows(colors),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => SitRepSheet.show(
                      context,
                      result: result,
                      strings: strings,
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(LucideIcons.share, size: 17),
                    label: Text(strings.generateSitRep),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () =>
                      context.read<TriageBloc>().add(const TriageReset()),
                  icon: const Icon(LucideIcons.rotateCcw, size: 16),
                  label: Text(strings.newReport),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal tab strip for narrow mobile screens (`< 640px`).
class MobileDashboardTabStrip extends StatelessWidget {
  const MobileDashboardTabStrip({
    super.key,
    required this.result,
    required this.strings,
    required this.activeTab,
    required this.onSelectTab,
  });

  final TriageResult result;
  final AppStrings strings;
  final DashboardTab activeTab;
  final void Function(DashboardTab tab) onSelectTab;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          _MobileTabChip(
            label: strings.navOverview,
            selected: activeTab == DashboardTab.overview,
            onTap: () => onSelectTab(DashboardTab.overview),
          ),
          const SizedBox(width: 8),
          _MobileTabChip(
            label:
                '${strings.navActionPlan} (${result.checkedDoIndices.length}/${result.doNowSteps.length})',
            selected: activeTab == DashboardTab.actionPlan,
            onTap: () => onSelectTab(DashboardTab.actionPlan),
          ),
          const SizedBox(width: 8),
          _MobileTabChip(
            label:
                '${strings.navHelplines} (${result.verifiedResources.length})',
            selected: activeTab == DashboardTab.helplines,
            onTap: () => onSelectTab(DashboardTab.helplines),
          ),
          const SizedBox(width: 8),
          _MobileTabChip(
            label: strings.navSitRep,
            selected: activeTab == DashboardTab.sitRep,
            onTap: () => onSelectTab(DashboardTab.sitRep),
          ),
        ],
      ),
    );
  }
}

class _SideNavTile extends StatelessWidget {
  const _SideNavTile({
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final String semanticLabel;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: true,
      child: Material(
        color: selected
            ? colors.primaryAccent.withValues(alpha: 0.14)
            : colors.glassFillElevated,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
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
                      color:
                          selected ? colors.primaryAccent : colors.textPrimary,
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
                      color: selected ? colors.primaryAccent : colors.glassFill,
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
    );
  }
}

class _MobileTabChip extends StatelessWidget {
  const _MobileTabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Semantics(
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? colors.primaryAccent : colors.glassFill,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? colors.primaryAccent
                  : colors.outline.withValues(alpha: 0.55),
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? colors.onPrimaryAccent : colors.textPrimary,
                ),
          ),
        ),
      ),
    );
  }
}
