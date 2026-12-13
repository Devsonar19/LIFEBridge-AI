import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/theme_locale_cubit.dart';
import 'package:lifebridge_ai/core/widgets/animated_press_scale.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_bloc.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Sticky frosted-glass header bar providing brand navigation, EN/HI toggle,
/// light/dark theme toggle, and incident history drawer access.
class StickyGlassHeader extends StatelessWidget {
  /// Creates the top navigation bar.
  const StickyGlassHeader({
    super.key,
    required this.uiState,
    required this.strings,
    required this.showBackButton,
  });

  /// Current theme and locale state.
  final ThemeLocaleState uiState;

  /// Active localized UI strings.
  final AppStrings strings;

  /// Whether to render a back button (dashboard) instead of the brand icon.
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: colors.canvas.withValues(alpha: colors.isDark ? 0.78 : 0.85),
            border: Border(bottom: BorderSide(color: colors.glassBorder)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1152),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _BrandSection(
                          strings: strings,
                          showBackButton: showBackButton,
                          colors: colors,
                          textTheme: textTheme,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _LanguageGlassPill(
                      isHindi: uiState.isHindi,
                      semanticLabel: strings.switchLanguageLabel,
                      onToggle: () =>
                          context.read<ThemeLocaleCubit>().toggleLocale(),
                    ),
                    const SizedBox(width: 8),
                    _CircleGlassIconButton(
                      icon: uiState.isDark ? LucideIcons.sun : LucideIcons.moon,
                      tooltip: uiState.isDark
                          ? strings.lightModeTooltip
                          : strings.darkModeTooltip,
                      isToggled: uiState.isDark,
                      onPressed: () =>
                          context.read<ThemeLocaleCubit>().toggleTheme(),
                    ),
                    const SizedBox(width: 8),
                    Builder(
                      builder: (BuildContext scaffoldCtx) =>
                          _CircleGlassIconButton(
                            icon: LucideIcons.history,
                            tooltip: strings.historyTitle,
                            onPressed: () =>
                                Scaffold.of(scaffoldCtx).openEndDrawer(),
                          ),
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

class _BrandSection extends StatelessWidget {
  const _BrandSection({
    required this.strings,
    required this.showBackButton,
    required this.colors,
    required this.textTheme,
  });

  final AppStrings strings;
  final bool showBackButton;
  final AppColors colors;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    if (showBackButton) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _CircleGlassIconButton(
            icon: LucideIcons.arrowLeft,
            tooltip: strings.backToIntakeTooltip,
            onPressed: () =>
                context.read<TriageBloc>().add(const TriageReset()),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Semantics(
              header: true,
              child: Text(
                strings.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return AnimatedPressScale(
      child: Semantics(
        button: true,
        label: strings.homeButtonLabel,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => context.read<TriageBloc>().add(const TriageReset()),
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: colors.primaryAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: colors.primaryAccent.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Icon(
                        LucideIcons.shieldPlus,
                        size: 19,
                        color: colors.primaryAccent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        strings.appName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

class _LanguageGlassPill extends StatelessWidget {
  const _LanguageGlassPill({
    required this.isHindi,
    required this.semanticLabel,
    required this.onToggle,
  });

  final bool isHindi;
  final String semanticLabel;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextStyle? baseStyle = Theme.of(context).textTheme.labelSmall;

    return AnimatedPressScale(
      child: Semantics(
        button: true,
        toggled: isHindi,
        label: semanticLabel,
        child: Material(
          color: colors.glassFill,
          shape: StadiumBorder(
            side: BorderSide(color: colors.outline.withValues(alpha: 0.55)),
          ),
          child: InkWell(
            onTap: onToggle,
            customBorder: const StadiumBorder(),
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'EN',
                        style: baseStyle?.copyWith(
                          color: !isHindi
                              ? colors.primaryAccent
                              : colors.textMuted,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Text(
                          '/',
                          style: baseStyle?.copyWith(color: colors.textMuted),
                        ),
                      ),
                      Text(
                        'हिं',
                        style: baseStyle?.copyWith(
                          color: isHindi
                              ? colors.primaryAccent
                              : colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleGlassIconButton extends StatelessWidget {
  const _CircleGlassIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isToggled,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool? isToggled;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return AnimatedPressScale(
      child: Semantics(
        toggled: isToggled,
        child: Material(
          color: colors.glassFill,
          shape: CircleBorder(
            side: BorderSide(color: colors.outline.withValues(alpha: 0.55)),
          ),
          child: IconButton(
            onPressed: onPressed,
            tooltip: tooltip,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(icon, size: 20, color: colors.textPrimary),
          ),
        ),
      ),
    );
  }
}
