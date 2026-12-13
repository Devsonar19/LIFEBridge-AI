import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_theme.dart';
import 'package:lifebridge_ai/features/history/cubit/history_cubit.dart';
import 'package:lifebridge_ai/features/history/data/history_repository.dart';
import 'package:lifebridge_ai/features/history/presentation/history_drawer.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets(
    'HistoryDrawer renders saved incidents, opens selected incident, and deletes entries',
    (WidgetTester tester) async {
      final HistoryRepository repo = HistoryRepository();
      final TriageResult sample = TriageResult(
        id: 'LB-20261',
        createdAt: DateTime(2026, 12, 13, 13, 0),
        crisisCategory: CrisisCategory.roadAccident,
        urgencyLevel: UrgencyLevel.critical,
        urgencyReason: 'Highway collision.',
        title: 'NH-48 Collision',
        userReportedSummary: 'Two injured near divider.',
        visualObservations: const <String>[],
        extractedEntities: const ExtractedEntities(
          locationText: 'NH-48',
          peopleAffected: '2',
          primaryHazards: <String>['Traffic'],
        ),
        doNowSteps: const <String>['Call 112'],
        avoidSteps: const <String>['Avoid moving injured'],
        missingInfoPrompts: const <String>[],
        resourceCategories: const <ResourceCategory>[
          ResourceCategory.nationalEmergency,
        ],
        nearbyMapsQueries: const <String>['hospital'],
        confidenceNote: 'Verify.',
        languageCode: 'en',
      );
      await repo.saveIncident(sample);

      final HistoryCubit cubit = HistoryCubit(repository: repo);
      await cubit.loadHistory();
      final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
      TriageResult? selected;

      await tester.pumpWidget(
        BlocProvider<HistoryCubit>.value(
          value: cubit,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              key: scaffoldKey,
              endDrawer: HistoryDrawer(
                strings: AppStrings.ofLocale('en'),
                onSelectIncident: (TriageResult r) => selected = r,
              ),
              body: const SizedBox.shrink(),
            ),
          ),
        ),
      );

      scaffoldKey.currentState!.openEndDrawer();
      await tester.pumpAndSettle();

      expect(find.text('NH-48 Collision'), findsOneWidget);

      await tester.tap(find.text('NH-48 Collision'));
      await tester.pumpAndSettle();
      expect(selected?.id, 'LB-20261');

      scaffoldKey.currentState!.openEndDrawer();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LucideIcons.trash2));
      await tester.pumpAndSettle();
      expect(find.text('No saved incidents yet.'), findsOneWidget);

      await cubit.close();
    },
  );
}
