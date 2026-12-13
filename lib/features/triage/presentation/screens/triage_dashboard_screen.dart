import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/glass_decoration.dart';
import 'package:lifebridge_ai/core/utils/accessibility_helpers.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/core/widgets/pinned_sos_banner.dart';
import 'package:lifebridge_ai/features/report/presentation/sitrep_sheet.dart';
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

/// Screen 2: Responsive 2-column Triage & Action Dashboard + Safe Offline Fallback.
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

class _LoadedDashboard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final Duration anim =
        effectiveAnimationDuration(context, const Duration(milliseconds: 220));

    final Widget leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        IncidentSummaryCard(result: result, strings: strings)
            .animate()
            .fadeIn(duration: anim)
            .slideY(begin: 0.04, duration: anim),
        if (result.visualObservations.isNotEmpty ||
            imageBytes != null) ...<Widget>[
          const SizedBox(height: 16),
          VisualFindingsCard(
            observations: result.visualObservations,
            imageBytes: imageBytes,
            strings: strings,
          ),
        ],
        if (result.missingInfoPrompts.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          ClarifierChipsBar(
            prompts: result.missingInfoPrompts,
            strings: strings,
            isRefreshing: isRefreshing,
            onSubmitClarification: (String text) => context
                .read<TriageBloc>()
                .add(TriageClarificationSubmitted(text)),
          ),
        ],
      ],
    );

    final Widget rightColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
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
        const SizedBox(height: 16),
        VerifiedResourcesCard(
          resources: result.verifiedResources,
          mapsQueries: result.nearbyMapsQueries,
          strings: strings,
          localeCode: localeCode,
        ),
      ],
    );

    return Stack(
      children: <Widget>[
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 112),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1152),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (result.isCritical) ...<Widget>[
                    PinnedSosBanner(strings: strings),
                    const SizedBox(height: 18),
                  ],
                  LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      if (constraints.maxWidth >= 900) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(child: leftColumn),
                            const SizedBox(width: 20),
                            Expanded(child: rightColumn),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          leftColumn,
                          const SizedBox(height: 16),
                          rightColumn,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${strings.confidenceLabel}: ${result.confidenceNote}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: colors.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 14,
          child: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: GlassCard(
                  elevated: true,
                  borderRadius: 20,
                  padding: const EdgeInsets.all(8),
                  child: Container(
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
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(LucideIcons.share, size: 18),
                        label: Text(strings.generateSitRep),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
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
