import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/dashboard_side_panel.dart';

/// Horizontal scrollable tab strip used on narrow mobile screens (`< 640px`).
class MobileDashboardTabStrip extends StatelessWidget {
  /// Creates a mobile section selector for the triage dashboard.
  const MobileDashboardTabStrip({
    super.key,
    required this.result,
    required this.strings,
    required this.activeTab,
    required this.onSelectTab,
    this.chatCount = 0,
  });

  /// Active triage result providing step and helpline counts.
  final TriageResult result;

  /// Active localized UI strings.
  final AppStrings strings;

  /// Currently selected dashboard tab.
  final DashboardTab activeTab;

  /// Callback triggered when a tab chip is tapped.
  final void Function(DashboardTab tab) onSelectTab;

  /// Count of user/AI messages in the active step-by-step chat session.
  final int chatCount;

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
            label: chatCount > 0
                ? '${strings.navChat} ($chatCount)'
                : strings.navChat,
            selected: activeTab == DashboardTab.chat,
            onTap: () => onSelectTab(DashboardTab.chat),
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
      button: true,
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
