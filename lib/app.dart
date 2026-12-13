import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_theme.dart';
import 'package:lifebridge_ai/core/theme/theme_locale_cubit.dart';
import 'package:lifebridge_ai/core/widgets/ambient_background.dart';
import 'package:lifebridge_ai/core/widgets/sticky_glass_header.dart';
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

/// Root application widget configuring dual themes, bilingual localization,
/// BLoC state providers, and the adaptive crisis triage shell.
class LifeBridgeApp extends StatelessWidget {
  /// Creates the root application widget with optional test overrides.
  const LifeBridgeApp({
    super.key,
    this.triageService,
    this.resourceRepository,
    this.historyRepository,
    this.themeLocaleCubit,
  });

  /// Optional triage service override for dependency injection in tests.
  final GeminiTriageService? triageService;

  /// Optional verified helpline repository override for tests.
  final VerifiedResourceRepository? resourceRepository;

  /// Optional incident history repository override for tests.
  final HistoryRepository? historyRepository;

  /// Optional pre-configured theme/locale cubit for tests.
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
                  return StickyGlassHeader(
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
