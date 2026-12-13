import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/core/widgets/pinned_sos_banner.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_bloc.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/verified_resources_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Safe offline emergency fallback rendered if AI triage fails or times out.
class OfflineEmergencyFallback extends StatelessWidget {
  const OfflineEmergencyFallback({
    super.key,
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
                          child: Semantics(
                            header: true,
                            child: Text(
                              strings.offlineFallbackTitle,
                              style: textTheme.titleMedium,
                            ),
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
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: <Widget>[
                        ElevatedButton.icon(
                          onPressed: () => context.read<TriageBloc>().add(
                            const TriageRetried(),
                          ),
                          icon: const Icon(LucideIcons.refreshCw, size: 16),
                          label: Text(strings.retry),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.read<TriageBloc>().add(
                            const TriageReset(),
                          ),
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
                mapsQueries: const <String>[
                  'nearest hospital',
                  'police station',
                ],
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
