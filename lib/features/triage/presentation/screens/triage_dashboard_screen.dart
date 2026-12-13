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
import 'package:lifebridge_ai/features/report/presentation/embedded_sitrep_card.dart';
import 'package:lifebridge_ai/features/report/presentation/sitrep_sheet.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_bloc.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_state.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/action_plan_card.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/clarifier_chips_bar.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/dashboard_side_panel.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/incident_summary_card.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/offline_emergency_fallback.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/verified_resources_card.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/visual_findings_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
          return OfflineEmergencyFallback(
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
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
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
                if (reduceMotion)
                  Icon(
                    LucideIcons.hourglass,
                    size: 28,
                    color: colors.primaryAccent,
                    semanticLabel: strings.loadingProgressLabel,
                  )
                else
                  CircularProgressIndicator(
                    color: colors.primaryAccent,
                    semanticsLabel: strings.loadingProgressLabel,
                  ),
                const SizedBox(height: 18),
                Semantics(
                  liveRegion: true,
                  container: true,
                  child: Text(
                    status,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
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
  DashboardTab _activeTab = DashboardTab.overview;

  Widget _buildActivePane() {
    final TriageResult result = widget.result;
    final AppStrings strings = widget.strings;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Duration anim =
        effectiveAnimationDuration(context, const Duration(milliseconds: 180));

    Widget wrapMotion(Widget child, {bool slide = false}) {
      if (reduceMotion) return child;
      return slide
          ? child.animate().fadeIn(duration: anim).slideY(begin: 0.03, duration: anim)
          : child.animate().fadeIn(duration: anim);
    }

    switch (_activeTab) {
      case DashboardTab.overview:
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              wrapMotion(
                IncidentSummaryCard(result: result, strings: strings),
                slide: true,
              ),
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
      case DashboardTab.actionPlan:
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: wrapMotion(
            ActionPlanCard(
              doSteps: result.doNowSteps,
              avoidSteps: result.avoidSteps,
              checkedDoIndices: result.checkedDoIndices,
              checkedAvoidIndices: result.checkedAvoidIndices,
              strings: strings,
              onToggleDo: (int index) =>
                  context.read<TriageBloc>().add(TriageDoStepToggled(index)),
              onToggleAvoid: (int index) =>
                  context.read<TriageBloc>().add(TriageAvoidStepToggled(index)),
            ),
          ),
        );
      case DashboardTab.helplines:
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: wrapMotion(
            VerifiedResourcesCard(
              resources: result.verifiedResources,
              mapsQueries: result.nearbyMapsQueries,
              strings: strings,
              localeCode: widget.localeCode,
            ),
          ),
        );
      case DashboardTab.sitRep:
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: wrapMotion(
            EmbeddedSitRepCard(
              result: result,
              strings: strings,
              localeCode: widget.localeCode,
            ),
          ),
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
                    if (constraints.maxWidth >= 640) {
                      final double panelWidth =
                          constraints.maxWidth >= 980 ? 312 : 244;
                      return FocusTraversalGroup(
                        policy: OrderedTraversalPolicy(),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            SizedBox(
                              width: panelWidth,
                              child: DashboardSidePanel(
                                result: result,
                                strings: strings,
                                localeCode: widget.localeCode,
                                activeTab: _activeTab,
                                onSelectTab: (DashboardTab tab) =>
                                    setState(() => _activeTab = tab),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: FocusTraversalOrder(
                                order: const NumericFocusOrder(2.0),
                                child: _buildActivePane(),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        MobileDashboardTabStrip(
                          result: result,
                          strings: strings,
                          activeTab: _activeTab,
                          onSelectTab: (DashboardTab tab) =>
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
