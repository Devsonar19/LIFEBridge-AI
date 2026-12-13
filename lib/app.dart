import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/app_theme.dart';
import 'package:lifebridge_ai/core/theme/theme_locale_cubit.dart';
import 'package:lifebridge_ai/core/widgets/ambient_background.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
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
  });

  final GeminiTriageService? triageService;
  final VerifiedResourceRepository? resourceRepository;
  final HistoryRepository? historyRepository;

  @override
  Widget build(BuildContext context) {
    final HistoryRepository resolvedHistoryRepo =
        historyRepository ?? HistoryRepository();

    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ThemeLocaleCubit>(
          create: (_) => ThemeLocaleCubit(),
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
              _TopGlassBar(uiState: uiState, strings: strings),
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

class _TopGlassBar extends StatelessWidget {
  const _TopGlassBar({
    required this.uiState,
    required this.strings,
  });

  final ThemeLocaleState uiState;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            borderRadius: 18,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () =>
                          context.read<TriageBloc>().add(const TriageReset()),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color:
                                    colors.primaryAccent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                LucideIcons.heartPulse,
                                size: 18,
                                color: colors.primaryAccent,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                strings.appName,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                _LanguagePill(
                  isHindi: uiState.isHindi,
                  onSelect: (String code) =>
                      context.read<ThemeLocaleCubit>().setLocale(code),
                ),
                Semantics(
                  button: true,
                  label: uiState.isDark
                      ? 'Switch to Clean White light theme'
                      : 'Switch to Deep Dark theme',
                  child: IconButton(
                    onPressed: () =>
                        context.read<ThemeLocaleCubit>().toggleTheme(),
                    tooltip: uiState.isDark ? 'Light mode' : 'Dark mode',
                    icon: Icon(
                      uiState.isDark ? LucideIcons.sun : LucideIcons.moon,
                      size: 19,
                    ),
                  ),
                ),
                Builder(
                  builder: (BuildContext scaffoldCtx) => Semantics(
                    button: true,
                    label: strings.historyTitle,
                    child: IconButton(
                      onPressed: () =>
                          Scaffold.of(scaffoldCtx).openEndDrawer(),
                      tooltip: strings.historyTitle,
                      icon: const Icon(LucideIcons.history, size: 19),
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

class _LanguagePill extends StatelessWidget {
  const _LanguagePill({
    required this.isHindi,
    required this.onSelect,
  });

  final bool isHindi;
  final void Function(String code) onSelect;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.glassFillElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.glassBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _LangButton(
            label: 'EN',
            selected: !isHindi,
            onTap: () => onSelect('en'),
          ),
          _LangButton(
            label: 'हिं',
            selected: isHindi,
            onTap: () => onSelect('hi'),
          ),
        ],
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  const _LangButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label == 'EN' ? 'Switch language to English' : 'Switch language to Hindi',
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 40, minHeight: 48),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: selected ? colors.primaryAccent : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: selected
                        ? colors.onPrimaryAccent
                        : colors.textSecondary,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
