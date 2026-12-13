import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/animated_press_scale.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/features/intake/data/demo_scenarios.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Responsive 3-column (desktop) / 1-column (mobile) live demo scenario strip.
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                strings.demoStripTitle,
                style: textTheme.labelLarge?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            Text(
              strings.demoStripHint,
              style: textTheme.bodySmall?.copyWith(color: colors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isWide = constraints.maxWidth >= 680;
            if (isWide) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: DemoScenarios.all
                      .map(
                        (DemoScenario scenario) => Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: scenario == DemoScenarios.all.last
                                  ? 0
                                  : 16,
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
                ),
              );
            }
            return Column(
              children: DemoScenarios.all
                  .map(
                    (DemoScenario scenario) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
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
    final String subtitle = scenario.subtitle(strings.isHindi);

    late final Color iconBg;
    late final Color iconFg;
    switch (scenario.tone) {
      case ScenarioBadgeTone.primary:
        iconBg = colors.primaryContainer;
        iconFg = colors.onPrimaryContainer;
      case ScenarioBadgeTone.urgency:
        iconBg = colors.highUrgencyContainer;
        iconFg = colors.onHighUrgencyContainer;
      case ScenarioBadgeTone.critical:
        iconBg = colors.criticalContainer;
        iconFg = colors.onCriticalContainer;
    }

    return AnimatedPressScale(
      child: Semantics(
        button: true,
        label: '$title: $subtitle',
        child: GlassCard(
          padding: EdgeInsets.zero,
          borderRadius: 20,
          enableBlur: false,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(scenario.icon, size: 19, color: iconFg),
                        ),
                        Icon(
                          LucideIcons.arrowRight,
                          size: 18,
                          color: colors.textMuted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(title, style: textTheme.titleMedium),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
