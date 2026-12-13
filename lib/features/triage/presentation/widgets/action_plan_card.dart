import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Interactive checkable action plan split into Do Immediately and Avoid steps.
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(LucideIcons.listChecks, size: 19, color: colors.verified),
              const SizedBox(width: 8),
              Expanded(
                child: Text(strings.actionPlanTitle, style: textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            strings.doImmediately,
            style: textTheme.labelLarge?.copyWith(color: colors.verified),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < doSteps.length; i++)
            _CheckTile(
              text: doSteps[i],
              checked: checkedDoIndices.contains(i),
              accentColor: colors.verified,
              uncheckedIcon: LucideIcons.circleCheck,
              onTap: () => onToggleDo(i),
            ),
          if (avoidSteps.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            Text(
              strings.avoidSteps,
              style: textTheme.labelLarge?.copyWith(color: colors.critical),
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < avoidSteps.length; i++)
              _CheckTile(
                text: avoidSteps[i],
                checked: checkedAvoidIndices.contains(i),
                accentColor: colors.critical,
                uncheckedIcon: LucideIcons.octagonAlert,
                onTap: () => onToggleAvoid(i),
              ),
          ],
        ],
      ),
    );
  }
}

class _CheckTile extends StatelessWidget {
  const _CheckTile({
    required this.text,
    required this.checked,
    required this.accentColor,
    required this.uncheckedIcon,
    required this.onTap,
  });

  final String text;
  final bool checked;
  final Color accentColor;
  final IconData uncheckedIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      checked: checked,
      label: text,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: checked
                  ? accentColor.withValues(alpha: 0.1)
                  : colors.glassFillElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: checked
                    ? accentColor.withValues(alpha: 0.4)
                    : colors.glassBorder,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    checked ? LucideIcons.squareCheck : uncheckedIcon,
                    size: 18,
                    color: accentColor,
                  ),
                ),
                const SizedBox(width: 10),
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
    );
  }
}
