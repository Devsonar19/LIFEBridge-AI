import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/features/intake/data/demo_scenarios.dart';

/// One-tap live demo preset cards for instant multimodal evaluation.
class DemoScenarioStrip extends StatelessWidget {
  const DemoScenarioStrip({
    super.key,
    required this.strings,
    required this.onSelect,
  });

  final AppStrings strings;
  final void Function(DemoScenario scenario) onSelect;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          strings.demoStripTitle,
          style: textTheme.titleMedium?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isWide = constraints.maxWidth >= 640;
            if (isWide) {
              return Row(
                children: DemoScenarios.all
                    .map(
                      (DemoScenario scenario) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: scenario == DemoScenarios.all.last ? 0 : 12,
                          ),
                          child: _ScenarioCard(
                            scenario: scenario,
                            strings: strings,
                            onTap: () => onSelect(scenario),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            }
            return Column(
              children: DemoScenarios.all
                  .map(
                    (DemoScenario scenario) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ScenarioCard(
                        scenario: scenario,
                        strings: strings,
                        onTap: () => onSelect(scenario),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _ScenarioCard extends StatelessWidget {
  const _ScenarioCard({
    required this.scenario,
    required this.strings,
    required this.onTap,
  });

  final DemoScenario scenario;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String title = scenario.title(strings.isHindi);
    final String tag = scenario.tag(strings.isHindi);

    return Semantics(
      button: true,
      label: '$title ($tag)',
      child: GlassCard(
        padding: EdgeInsets.zero,
        borderRadius: 16,
        enableBlur: false,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.primaryAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      scenario.icon,
                      size: 20,
                      color: colors.primaryAccent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          title,
                          style: textTheme.labelLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tag,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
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
