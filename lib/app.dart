import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/app_theme.dart';
import 'package:lifebridge_ai/core/theme/theme_locale_cubit.dart';
import 'package:lifebridge_ai/core/widgets/ambient_background.dart';
import 'package:lifebridge_ai/features/history/cubit/history_cubit.dart';
import 'package:lifebridge_ai/features/history/data/history_repository.dart';
import 'package:lifebridge_ai/features/history/presentation/history_drawer.dart';
import 'package:lifebridge_ai/features/intake/presentation/screens/intake_screen.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_bloc.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_state.dart';
import 'package:lifebridge_ai/features/triage/data/gemini_triage_service.dart';
import 'package:lifebridge_ai/features/triage/data/verified_resource_repository.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/presentation/screens/triage_dashboard_screen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class LifeBridgeApp extends StatelessWidget {
  const LifeBridgeApp({
    super.key,
    this.triageService,
    this.resourceRepository,
    this.historyRepository,
    this.themeLocaleCubit,
  });

  final GeminiTriageService? triageService;
  final VerifiedResourceRepository? resourceRepository;
  final HistoryRepository? historyRepository;
  final ThemeLocaleCubit? themeLocaleCubit;

  @override
  Widget build(BuildContext context) {
    final HistoryRepository resolvedHistoryRepo =
        historyRepository ?? HistoryRepository();
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ThemeLocaleCubit>(
          create: (_) =>
              themeLocaleCubit ?? (ThemeLocaleCubit()..loadSavedPreferences()),
        ),
        BlocProvider<HistoryCubit>(
          create: (_) =>
              HistoryCubit(repository: resolvedHistoryRepo)..loadHistory(),
        ),
        BlocProvider<TriageBloc>(
          create: (BuildContext ctx) => TriageBloc(
            triageService: triageService ?? GeminiTriageService(),
            resourceRepository:
                resourceRepository ?? VerifiedResourceRepository(),
            onResultReady: (TriageResult result) =>
                ctx.read<HistoryCubit>().saveIncident(result),
          ),
        ),
      ],
      child: BlocBuilder<ThemeLocaleCubit, ThemeLocaleState>(
        builder: (BuildContext context, ThemeLocaleState uiState) {
          return MaterialApp(
            title: 'LIFEBridge AI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(localeCode: uiState.localeCode),
            darkTheme: AppTheme.dark(localeCode: uiState.localeCode),
            themeMode: uiState.themeMode,
            themeAnimationDuration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 200),
            home: _AppShell(uiState: uiState),
          );
        },
      ),
    );
  }
}

class _AppShell extends StatelessWidget {
  const _AppShell({required this.uiState});

  final ThemeLocaleState uiState;

  @override
  Widget build(BuildContext context) {
    final AppStrings strings = AppStrings.ofLocale(uiState.localeCode);

    return Scaffold(
      endDrawer: HistoryDrawer(
        strings: strings,
        onSelectIncident: (TriageResult result) {
          context.read<TriageBloc>().add(TriageLoadedFromHistory(result));
        },
      ),
      body: AmbientBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              BlocBuilder<TriageBloc, TriageState>(
                builder: (BuildContext context, TriageState triageState) {
                  final bool isDashboard = triageState is! TriageInitial;
                  return _StickyGlassHeader(
                    uiState: uiState,
                    strings: strings,
                    showBackButton: isDashboard,
                  );
                },
              ),
              Expanded(
                child: BlocBuilder<TriageBloc, TriageState>(
                  builder: (BuildContext context, TriageState state) {
                    if (state is TriageInitial) {
                      return IntakeScreen(
                        strings: strings,
                        localeCode: uiState.localeCode,
                      );
                    }
                    return TriageDashboardScreen(
                      strings: strings,
                      localeCode: uiState.localeCode,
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

class _StickyGlassHeader extends StatelessWidget {
  const _StickyGlassHeader({
    required this.uiState,
    required this.strings,
    required this.showBackButton,
  });

  final ThemeLocaleState uiState;
  final AppStrings strings;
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
            border: Border(
              bottom: BorderSide(color: colors.glassBorder),
            ),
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (showBackButton) ...<Widget>[
                              _CircleGlassIconButton(
                                icon: LucideIcons.arrowLeft,
                                tooltip: strings.backToIntakeTooltip,
                                onPressed: () => context
                                    .read<TriageBloc>()
                                    .add(const TriageReset()),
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
                            ] else
                              Flexible(
                                child: Semantics(
                                  button: true,
                                  label: strings.homeButtonLabel,
                                  excludeSemantics: true,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () => context
                                        .read<TriageBloc>()
                                        .add(const TriageReset()),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        minHeight: 48,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 4,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Container(
                                              width: 36,
                                              height: 36,
                                              decoration: BoxDecoration(
                                                color: colors.primaryAccent
                                                    .withValues(alpha: 0.12),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: colors.primaryAccent
                                                      .withValues(alpha: 0.25),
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
                                                style: textTheme.titleLarge
                                                    ?.copyWith(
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
                          ],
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
                      icon: uiState.isDark
                          ? LucideIcons.sun
                          : LucideIcons.moon,
                      tooltip: uiState.isDark
                          ? strings.lightModeTooltip
                          : strings.darkModeTooltip,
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

    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Material(
        color: colors.glassFill,
        shape: StadiumBorder(
          side: BorderSide(color: colors.outline.withValues(alpha: 0.55)),
        ),
        child: InkWell(
          onTap: onToggle,
          customBorder: const StadiumBorder(),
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
                      color: !isHindi ? colors.primaryAccent : colors.textMuted,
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
                      color: isHindi ? colors.primaryAccent : colors.textMuted,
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

class _CircleGlassIconButton extends StatelessWidget {
  const _CircleGlassIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Material(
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
    );
  }
}
