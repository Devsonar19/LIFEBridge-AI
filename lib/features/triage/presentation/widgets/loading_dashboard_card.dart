import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Progressive status card displayed while Gemini multimodal triage runs.
class LoadingDashboardCard extends StatelessWidget {
  /// Creates a reduced-motion-aware loading dashboard view.
  const LoadingDashboardCard({
    super.key,
    required this.stageIndex,
    required this.strings,
  });

  /// Pipeline step (`0` preparing, `1` Gemini reasoning, `2` helpline lookup).
  final int stageIndex;

  /// Active localized UI strings.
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
