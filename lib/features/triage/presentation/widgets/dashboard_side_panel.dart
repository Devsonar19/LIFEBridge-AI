import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/glass_decoration.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/core/widgets/urgency_badge.dart';
import 'package:lifebridge_ai/features/report/presentation/sitrep_sheet.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_bloc.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/dashboard_rail_widgets.dart';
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
///
/// Uses explicit [FocusTraversalOrder] so keyboard Tab moves from navigation
/// tabs (`1.0`) to the active content pane (`2.0`) before secondary actions (`3.0`).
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
    final VerifiedResource? primaryRes = result.verifiedResources.isNotEmpty
        ? result.verifiedResources.first
        : null;

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _RailStatusHeader(result: result, strings: strings),
          const SizedBox(height: 14),
          Expanded(
            child: FocusTraversalOrder(
              order: const NumericFocusOrder(1.0),
              child: _RailNavigationList(
                result: result,
                strings: strings,
                activeTab: activeTab,
                chatCount: chatCount,
                onSelectTab: onSelectTab,
              ),
            ),
          ),
          const SizedBox(height: 12),
          FocusTraversalOrder(
            order: const NumericFocusOrder(3.0),
            child: _RailFooterActions(
              result: result,
              primaryResource: primaryRes,
              strings: strings,
              localeCode: localeCode,
            ),
          ),
        ],
      ),
    );
  }
}

class _RailStatusHeader extends StatelessWidget {
  const _RailStatusHeader({required this.result, required this.strings});

  final TriageResult result;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: <Widget>[
        UrgencyBadge(urgencyKey: result.urgencyLevel.key, strings: strings),
        Text(
          result.id,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colors.textMuted,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _RailNavigationList extends StatelessWidget {
  const _RailNavigationList({
    required this.result,
    required this.strings,
    required this.activeTab,
    required this.chatCount,
    required this.onSelectTab,
  });

  final TriageResult result;
  final AppStrings strings;
  final DashboardTab activeTab;
  final int chatCount;
  final void Function(DashboardTab tab) onSelectTab;

  @override
  Widget build(BuildContext context) {
    final int doneCount = result.checkedDoIndices.length;
    final int totalDo = result.doNowSteps.length;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SideNavTile(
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
          SideNavTile(
            icon: LucideIcons.listChecks,
            label: strings.navActionPlan,
            badge: '$doneCount/$totalDo',
            semanticLabel: '${strings.navActionPlan}, $doneCount of $totalDo',
            selected: activeTab == DashboardTab.actionPlan,
            onTap: () => onSelectTab(DashboardTab.actionPlan),
          ),
          const SizedBox(height: 8),
          SideNavTile(
            icon: LucideIcons.phoneCall,
            label: strings.navHelplines,
            badge: '${result.verifiedResources.length}',
            semanticLabel:
                '${strings.navHelplines}, ${result.verifiedResources.length} ${strings.verifiedBadge}',
            selected: activeTab == DashboardTab.helplines,
            onTap: () => onSelectTab(DashboardTab.helplines),
          ),
          const SizedBox(height: 8),
          SideNavTile(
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
          SideNavTile(
            icon: LucideIcons.fileText,
            label: strings.navSitRep,
            semanticLabel: strings.navSitRep,
            selected: activeTab == DashboardTab.sitRep,
            onTap: () => onSelectTab(DashboardTab.sitRep),
          ),
        ],
      ),
    );
  }
}

class _RailFooterActions extends StatelessWidget {
  const _RailFooterActions({
    required this.result,
    required this.primaryResource,
    required this.strings,
    required this.localeCode,
  });

  final TriageResult result;
  final VerifiedResource? primaryResource;
  final AppStrings strings;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (primaryResource != null) ...<Widget>[
          QuickSosCard(
            resource: primaryResource!,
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
            onPressed: () =>
                SitRepSheet.show(context, result: result, strings: strings),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            icon: const Icon(LucideIcons.share, size: 17),
            label: Text(strings.generateSitRep),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => context.read<TriageBloc>().add(const TriageReset()),
          icon: const Icon(LucideIcons.rotateCcw, size: 16),
          label: Text(strings.newReport),
        ),
      ],
    );
  }
}
