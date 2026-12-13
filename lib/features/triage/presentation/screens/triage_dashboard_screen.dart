import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/glass_decoration.dart';
import 'package:lifebridge_ai/core/utils/accessibility_helpers.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/core/widgets/pinned_sos_banner.dart';
import 'package:lifebridge_ai/core/widgets/urgency_badge.dart';
import 'package:lifebridge_ai/features/report/presentation/sitrep_sheet.dart';
import 'package:lifebridge_ai/features/report/services/pdf_export_service.dart';
import 'package:lifebridge_ai/features/report/services/sitrep_formatter.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_bloc.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_state.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/action_plan_card.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/clarifier_chips_bar.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/incident_summary_card.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/verified_resources_card.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/visual_findings_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

enum _DashboardTab { overview, actionPlan, helplines, sitRep }

/// Screen 2: Side-Panel Triage & Action Dashboard (zero page scrolling) + Offline Fallback.
class TriageDashboardScreen extends StatelessWidget {
  const TriageDashboardScreen({
    super.key,
    required this.strings,
    required this.localeCode,
  });

  final AppStrings strings;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TriageBloc, TriageState>(
      builder: (BuildContext context, TriageState state) {
        if (state is TriageLoading) {
          return _LoadingDashboard(
            stageIndex: state.stageIndex,
            strings: strings,
          );
        }
        if (state is TriageError) {
          return _OfflineEmergencyFallback(
            message: state.message,
            resources: state.fallbackResources,
            strings: strings,
            localeCode: localeCode,
          );
        }
        if (state is TriageLoaded) {
          return _LoadedDashboard(
            result: state.result,
            imageBytes: state.input.imageBytes,
            isRefreshing: state.isRefreshing,
            strings: strings,
            localeCode: localeCode,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _LoadingDashboard extends StatelessWidget {
  const _LoadingDashboard({
    required this.stageIndex,
    required this.strings,
  });

  final int stageIndex;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final String status = switch (stageIndex) {
      0 => strings.analyzingStep1,
      1 => strings.analyzingStep2,
      _ => strings.analyzingStep3,
    };

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: GlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                CircularProgressIndicator(color: colors.primaryAccent),
                const SizedBox(height: 18),
                Text(
                  status,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  strings.safetyFooter,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadedDashboard extends StatefulWidget {
  const _LoadedDashboard({
    required this.result,
    required this.imageBytes,
    required this.isRefreshing,
    required this.strings,
    required this.localeCode,
  });

  final TriageResult result;
  final Uint8List? imageBytes;
  final bool isRefreshing;
  final AppStrings strings;
  final String localeCode;

  @override
  State<_LoadedDashboard> createState() => _LoadedDashboardState();
}

class _LoadedDashboardState extends State<_LoadedDashboard> {
  _DashboardTab _activeTab = _DashboardTab.overview;

  Widget _buildActivePane() {
    final TriageResult result = widget.result;
    final AppStrings strings = widget.strings;
    final Duration anim =
        effectiveAnimationDuration(context, const Duration(milliseconds: 180));

    switch (_activeTab) {
      case _DashboardTab.overview:
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              IncidentSummaryCard(result: result, strings: strings)
                  .animate()
                  .fadeIn(duration: anim)
                  .slideY(begin: 0.03, duration: anim),
              if (result.visualObservations.isNotEmpty ||
                  widget.imageBytes != null) ...<Widget>[
                const SizedBox(height: 16),
                VisualFindingsCard(
                  observations: result.visualObservations,
                  imageBytes: widget.imageBytes,
                  strings: strings,
                ),
              ],
              if (result.missingInfoPrompts.isNotEmpty) ...<Widget>[
                const SizedBox(height: 16),
                ClarifierChipsBar(
                  prompts: result.missingInfoPrompts,
                  strings: strings,
                  isRefreshing: widget.isRefreshing,
                  onSubmitClarification: (String text) => context
                      .read<TriageBloc>()
                      .add(TriageClarificationSubmitted(text)),
                ),
              ],
            ],
          ),
        );
      case _DashboardTab.actionPlan:
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: ActionPlanCard(
            doSteps: result.doNowSteps,
            avoidSteps: result.avoidSteps,
            checkedDoIndices: result.checkedDoIndices,
            checkedAvoidIndices: result.checkedAvoidIndices,
            strings: strings,
            onToggleDo: (int index) =>
                context.read<TriageBloc>().add(TriageDoStepToggled(index)),
            onToggleAvoid: (int index) =>
                context.read<TriageBloc>().add(TriageAvoidStepToggled(index)),
          ).animate().fadeIn(duration: anim),
        );
      case _DashboardTab.helplines:
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: VerifiedResourcesCard(
            resources: result.verifiedResources,
            mapsQueries: result.nearbyMapsQueries,
            strings: strings,
            localeCode: widget.localeCode,
          ).animate().fadeIn(duration: anim),
        );
      case _DashboardTab.sitRep:
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: _EmbeddedSitRepCard(
            result: result,
            strings: strings,
            localeCode: widget.localeCode,
          ).animate().fadeIn(duration: anim),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TriageResult result = widget.result;
    final AppStrings strings = widget.strings;
    final AppColors colors = AppColors.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1152),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (result.isCritical) ...<Widget>[
                PinnedSosBanner(strings: strings),
                const SizedBox(height: 14),
              ],
              Expanded(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final bool useSidePanel = constraints.maxWidth >= 640;
                    if (useSidePanel) {
                      final double panelWidth =
                          constraints.maxWidth >= 980 ? 312 : 244;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          SizedBox(
                            width: panelWidth,
                            child: _DashboardSidePanel(
                              result: result,
                              strings: strings,
                              localeCode: widget.localeCode,
                              activeTab: _activeTab,
                              onSelectTab: (_DashboardTab tab) =>
                                  setState(() => _activeTab = tab),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(child: _buildActivePane()),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _MobileTabStrip(
                          result: result,
                          strings: strings,
                          activeTab: _activeTab,
                          onSelectTab: (_DashboardTab tab) =>
                              setState(() => _activeTab = tab),
                        ),
                        const SizedBox(height: 12),
                        Expanded(child: _buildActivePane()),
                        const SizedBox(height: 10),
                        GlassCard(
                          elevated: true,
                          borderRadius: 18,
                          padding: const EdgeInsets.all(8),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              boxShadow:
                                  GlassDecoration.primaryButtonShadows(colors),
                            ),
                            child: Semantics(
                              button: true,
                              label: strings.generateSitRep,
                              child: ElevatedButton.icon(
                                onPressed: () => SitRepSheet.show(
                                  context,
                                  result: result,
                                  strings: strings,
                                ),
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(48),
                                ),
                                icon: const Icon(LucideIcons.share, size: 18),
                                label: Text(strings.generateSitRep),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardSidePanel extends StatelessWidget {
  const _DashboardSidePanel({
    required this.result,
    required this.strings,
    required this.localeCode,
    required this.activeTab,
    required this.onSelectTab,
  });

  final TriageResult result;
  final AppStrings strings;
  final String localeCode;
  final _DashboardTab activeTab;
  final void Function(_DashboardTab tab) onSelectTab;

  Future<void> _quickCall(BuildContext context, String number) async {
    bool launched = false;
    try {
      launched = await launchUrl(Uri(scheme: 'tel', path: number));
    } catch (_) {
      launched = false;
    }
    if (!launched && context.mounted) {
      await Clipboard.setData(ClipboardData(text: number));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$number — ${strings.copiedToast}')),
      );
    }
  }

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
                    selected: activeTab == _DashboardTab.overview,
                    onTap: () => onSelectTab(_DashboardTab.overview),
                  ),
                  const SizedBox(height: 8),
                  _SideNavTile(
                    icon: LucideIcons.listChecks,
                    label: strings.navActionPlan,
                    badge: '$doneCount/$totalDo',
                    selected: activeTab == _DashboardTab.actionPlan,
                    onTap: () => onSelectTab(_DashboardTab.actionPlan),
                  ),
                  const SizedBox(height: 8),
                  _SideNavTile(
                    icon: LucideIcons.phoneCall,
                    label: strings.navHelplines,
                    badge: '${result.verifiedResources.length}',
                    selected: activeTab == _DashboardTab.helplines,
                    onTap: () => onSelectTab(_DashboardTab.helplines),
                  ),
                  const SizedBox(height: 8),
                  _SideNavTile(
                    icon: LucideIcons.fileText,
                    label: strings.navSitRep,
                    selected: activeTab == _DashboardTab.sitRep,
                    onTap: () => onSelectTab(_DashboardTab.sitRep),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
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
                        child: Text(
                          strings.quickSosLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.textMuted,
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
                      ElevatedButton(
                        onPressed: () =>
                            _quickCall(context, primaryRes.phoneNumber),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.verifiedDeep,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(68, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        child: Text(strings.callNow),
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
            child: Semantics(
              button: true,
              label: strings.generateSitRep,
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
    );
  }
}

class _SideNavTile extends StatelessWidget {
  const _SideNavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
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
      label: label,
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
    );
  }
}

class _MobileTabStrip extends StatelessWidget {
  const _MobileTabStrip({
    required this.result,
    required this.strings,
    required this.activeTab,
    required this.onSelectTab,
  });

  final TriageResult result;
  final AppStrings strings;
  final _DashboardTab activeTab;
  final void Function(_DashboardTab tab) onSelectTab;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          _MobileTabChip(
            label: strings.navOverview,
            selected: activeTab == _DashboardTab.overview,
            onTap: () => onSelectTab(_DashboardTab.overview),
          ),
          const SizedBox(width: 8),
          _MobileTabChip(
            label:
                '${strings.navActionPlan} (${result.checkedDoIndices.length}/${result.doNowSteps.length})',
            selected: activeTab == _DashboardTab.actionPlan,
            onTap: () => onSelectTab(_DashboardTab.actionPlan),
          ),
          const SizedBox(width: 8),
          _MobileTabChip(
            label:
                '${strings.navHelplines} (${result.verifiedResources.length})',
            selected: activeTab == _DashboardTab.helplines,
            onTap: () => onSelectTab(_DashboardTab.helplines),
          ),
          const SizedBox(width: 8),
          _MobileTabChip(
            label: strings.navSitRep,
            selected: activeTab == _DashboardTab.sitRep,
            onTap: () => onSelectTab(_DashboardTab.sitRep),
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
      label: label,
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
              color: selected ? colors.primaryAccent : colors.glassBorder,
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

class _EmbeddedSitRepCard extends StatelessWidget {
  const _EmbeddedSitRepCard({
    required this.result,
    required this.strings,
    required this.localeCode,
  });

  final TriageResult result;
  final AppStrings strings;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String formatted =
        SitRepFormatter.formatText(result, localeOverride: localeCode);

    return GlassCard(
      enableBlur: false,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(LucideIcons.fileText, color: colors.primaryAccent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(strings.sitRepTitle, style: textTheme.titleLarge),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.glassFillElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.glassBorder),
            ),
            child: SelectableText(
              formatted,
              style: textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: <Widget>[
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: GlassDecoration.primaryButtonShadows(colors),
                ),
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: formatted));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(strings.copiedToast)),
                    );
                  },
                  icon: const Icon(LucideIcons.copy, size: 18),
                  label: Text(strings.copyWhatsApp),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => PdfExportService.exportSitRep(result),
                icon: const Icon(LucideIcons.download, size: 18),
                label: Text(strings.exportPdf),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OfflineEmergencyFallback extends StatelessWidget {
  const _OfflineEmergencyFallback({
    required this.message,
    required this.resources,
    required this.strings,
    required this.localeCode,
  });

  final String message;
  final List<VerifiedResource> resources;
  final AppStrings strings;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              PinnedSosBanner(strings: strings),
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          LucideIcons.wifiOff,
                          color: colors.highUrgency,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            strings.offlineFallbackTitle,
                            style: textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      strings.offlineFallbackBody,
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      style: textTheme.bodySmall?.copyWith(color: colors.textMuted),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: <Widget>[
                        ElevatedButton.icon(
                          onPressed: () => context
                              .read<TriageBloc>()
                              .add(const TriageRetried()),
                          icon: const Icon(LucideIcons.refreshCw, size: 16),
                          label: Text(strings.retry),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context
                              .read<TriageBloc>()
                              .add(const TriageReset()),
                          icon: const Icon(LucideIcons.arrowLeft, size: 16),
                          label: Text(strings.backToIntake),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              VerifiedResourcesCard(
                resources: resources,
                mapsQueries: const <String>['nearest hospital', 'police station'],
                strings: strings,
                localeCode: localeCode,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
