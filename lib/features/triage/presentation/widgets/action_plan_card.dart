import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Interactive checkable Immediate Action Plan split into Do Now and Avoid rows.
class ActionPlanCard extends StatelessWidget {
  const ActionPlanCard({
    super.key,
    required this.doSteps,
    required this.avoidSteps,
    required this.checkedDoIndices,
    required this.checkedAvoidIndices,
    required this.strings,
    required this.onToggleDo,
    required this.onToggleAvoid,
  });

  final List<String> doSteps;
  final List<String> avoidSteps;
  final Set<int> checkedDoIndices;
  final Set<int> checkedAvoidIndices;
  final AppStrings strings;
  final void Function(int index) onToggleDo;
  final void Function(int index) onToggleAvoid;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return GlassCard(
      enableBlur: false,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                LucideIcons.listChecks,
                size: 20,
                color: colors.isDark ? colors.verified : colors.verifiedDeep,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    strings.actionPlanTitle,
                    style: textTheme.titleLarge,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              strings.doImmediately.toUpperCase(),
              style: textTheme.labelSmall?.copyWith(
                color: colors.isDark ? colors.verified : colors.verifiedDeep,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < doSteps.length; i++)
            _ActionCheckRow(
              text: doSteps[i],
              checked: checkedDoIndices.contains(i),
              isAvoid: false,
              onTap: () => onToggleDo(i),
            ),
          if (avoidSteps.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Semantics(
              header: true,
              child: Text(
                strings.avoidSteps.toUpperCase(),
                style: textTheme.labelSmall?.copyWith(
                  color: colors.isDark
                      ? colors.highUrgency
                      : colors.onHighUrgencyContainer,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < avoidSteps.length; i++)
              _ActionCheckRow(
                text: avoidSteps[i],
                checked: checkedAvoidIndices.contains(i),
                isAvoid: true,
                onTap: () => onToggleAvoid(i),
              ),
          ],
        ],
      ),
    );
  }
}

class _ActionCheckRow extends StatelessWidget {
  const _ActionCheckRow({
    required this.text,
    required this.checked,
    required this.isAvoid,
    required this.onTap,
  });

  final String text;
  final bool checked;
  final bool isAvoid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Color bg = isAvoid
        ? (colors.isDark
              ? colors.glassFillElevated
              : colors.highUrgencyContainer.withValues(alpha: 0.55))
        : colors.glassFillElevated;
    final Color border = isAvoid
        ? colors.highUrgency.withValues(alpha: 0.45)
        : (checked
              ? colors.verified.withValues(alpha: 0.65)
              : colors.glassBorder);
    final Color checkBg = isAvoid
        ? colors.criticalDeep
        : (colors.isDark ? colors.verified : colors.verifiedDeep);
    final Color checkIconColor = isAvoid
        ? Colors.white
        : (colors.isDark ? colors.onPrimaryAccent : Colors.white);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        checked: checked,
        label: text,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: ExcludeSemantics(
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: border),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: checked ? checkBg : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: checked ? checkBg : colors.outline,
                        width: 1.75,
                      ),
                    ),
                    child: checked
                        ? Icon(
                            LucideIcons.check,
                            size: 14,
                            color: checkIconColor,
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text,
                      style: textTheme.bodyMedium?.copyWith(
                        decoration: checked ? TextDecoration.lineThrough : null,
                        color: checked ? colors.textMuted : colors.textPrimary,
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
