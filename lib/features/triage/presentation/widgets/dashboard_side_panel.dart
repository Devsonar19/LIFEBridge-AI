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
enum DashboardTab {
  /// Incident summary, entities, visual observations, and clarifiers.
  overview,

  /// Checkable "Do Immediately" and "Avoid" safety checklist.
  actionPlan,

  /// Audited Indian emergency helplines and Google Maps lookup queries.
  helplines,

  /// Context-aware step-by-step AI follow-up chat assistant.
  chat,

  /// Embedded shareable Situation Report preview and export tools.
  sitRep,
}

/// Docked frosted glass navigation rail for desktop/tablet viewports (`>= 640px`).
/// Uses explicit [FocusTraversalOrder] so keyboard Tab moves from navigation tabs
/// (`1.0`) to the active main content pane (`2.0`) before secondary actions (`3.0`).
class DashboardSidePanel extends StatelessWidget {
  /// Creates the docked triage navigation rail.
  const DashboardSidePanel({
    super.key,
    required this.result,
    required this.strings,
    required this.localeCode,
    required this.activeTab,
    required this.onSelectTab,
    this.chatCount = 0,
  });

  /// Current triaged incident displayed across dashboard tabs.
  final TriageResult result;

  /// Active localized UI strings.
  final AppStrings strings;

  /// Active locale code (`en` or `hi`).
  final String localeCode;

  /// Currently selected section tab.
  final DashboardTab activeTab;

  /// Callback invoked when the user switches dashboard sections.
  final void Function(DashboardTab tab) onSelectTab;

  /// Number of conversation turns in the active AI step-by-step chat.
  final int chatCount;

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
                      icon: LucideIcons.messagesSquare,
                      label: strings.navChat,
                      badge: chatCount > 0 ? '$chatCount' : null,
                      semanticLabel: chatCount > 0
                          ? '${strings.navChat}, $chatCount'
                          : strings.navChat,
                      selected: activeTab == DashboardTab.chat,
                      onTap: () => onSelectTab(DashboardTab.chat),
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
                  _QuickSosCard(
                    resource: primaryRes,
                    strings: strings,
                    localeCode: localeCode,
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

class _QuickSosCard extends StatelessWidget {
  const _QuickSosCard({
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
