import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_theme.dart';
import 'package:lifebridge_ai/features/intake/presentation/screens/intake_screen.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_bloc.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lifebridge_ai/features/triage/data/gemini_triage_service.dart';
import 'package:lifebridge_ai/features/triage/data/verified_resource_repository.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:lifebridge_ai/features/triage/presentation/screens/triage_dashboard_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  TriageResult makeSampleResult() {
    return TriageResult(
      id: 'LB-8888',
      createdAt: DateTime(2026, 12, 13, 16, 0),
      crisisCategory: CrisisCategory.flood,
      urgencyLevel: UrgencyLevel.high,
      urgencyReason: 'Rising street water near residential colony.',
      title: 'Street Waterlogging Emergency',
      userReportedSummary: 'Water entered ground floor.',
      visualObservations: const <String>['Water level rising near gate'],
      extractedEntities: const ExtractedEntities(
        locationText: 'Kankarbagh Sector 2',
        peopleAffected: '4 residents',
        primaryHazards: <String>['Rising water'],
      ),
      doNowSteps: const <String>['Move essentials upstairs'],
      avoidSteps: const <String>['Avoid submerged switches'],
      missingInfoPrompts: const <String>['Any elderly trapped?'],
      resourceCategories: const <ResourceCategory>[
        ResourceCategory.nationalEmergency,
      ],
      nearbyMapsQueries: const <String>['nearest shelter'],
      confidenceNote: 'Verify locally.',
      languageCode: 'en',
      verifiedResources: const <VerifiedResource>[
        VerifiedResource(
          id: 'NATIONAL_EMERGENCY',
          serviceNameEn: 'National Emergency Response (ERSS)',
          serviceNameHi: 'राष्ट्रीय आपातकालीन सेवा',
          phoneNumber: '112',
          categoryEn: 'Emergency',
          categoryHi: 'आपातकाल',
          descriptionEn: 'Unified emergency helpline',
          descriptionHi: 'राष्ट्रीय हेल्पलाइन',
          isPrimarySos: true,
        ),
      ],
    );
  }

  group('Accessibility guidelines & mobile navigation flows', () {
    for (final ThemeMode mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        'IntakeScreen passes tap target & label accessibility guidelines in $mode',
        (WidgetTester tester) async {
          tester.view.physicalSize = const Size(412, 915);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final TriageBloc bloc = TriageBloc(
            triageService: GeminiTriageService(apiKey: ''),
            resourceRepository: VerifiedResourceRepository(),
          );
          addTearDown(bloc.close);

          await tester.pumpWidget(
            BlocProvider<TriageBloc>.value(
              value: bloc,
              child: MaterialApp(
                theme: mode == ThemeMode.dark
                    ? AppTheme.dark()
                    : AppTheme.light(),
                home: Scaffold(
                  body: IntakeScreen(
                    strings: AppStrings.ofLocale('en'),
                    localeCode: 'en',
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final SemanticsHandle semantics = tester.ensureSemantics();
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          semantics.dispose();
        },
      );
    }

    testWidgets(
      'TriageDashboardScreen switches all 4 mobile tabs cleanly and passes tap target guidelines',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final TriageBloc bloc = TriageBloc(
          triageService: GeminiTriageService(apiKey: ''),
          resourceRepository: VerifiedResourceRepository(),
        )..add(TriageLoadedFromHistory(makeSampleResult()));
        addTearDown(bloc.close);

        final AppStrings strings = AppStrings.ofLocale('en');

        await tester.pumpWidget(
          BlocProvider<TriageBloc>.value(
            value: bloc,
            child: MaterialApp(
              theme: AppTheme.dark(),
              home: Scaffold(
                body: TriageDashboardScreen(strings: strings, localeCode: 'en'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Street Waterlogging Emergency'), findsOneWidget);

        final Finder actionTab = find
            .textContaining(strings.navActionPlan)
            .first;
        await tester.ensureVisible(actionTab);
        await tester.tap(actionTab);
        await tester.pumpAndSettle();
        expect(find.text('Move essentials upstairs'), findsOneWidget);

        final Finder helplinesTab = find
            .textContaining(strings.navHelplines)
            .first;
        await tester.ensureVisible(helplinesTab);
        await tester.tap(helplinesTab);
        await tester.pumpAndSettle();
        expect(find.text('112'), findsWidgets);

        final Finder sitRepTab = find.textContaining(strings.navSitRep).first;
        await tester.ensureVisible(sitRepTab);
        await tester.tap(sitRepTab);
        await tester.pumpAndSettle();
        expect(find.text(strings.copyWhatsApp), findsOneWidget);

        final SemanticsHandle semantics = tester.ensureSemantics();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      },
    );

    testWidgets(
      'IntakeScreen loads demo preset attachments and allows clean removal',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final TriageBloc bloc = TriageBloc(
          triageService: GeminiTriageService(apiKey: ''),
          resourceRepository: VerifiedResourceRepository(),
        );
        addTearDown(bloc.close);

        final AppStrings strings = AppStrings.ofLocale('en');
        await tester.pumpWidget(
          BlocProvider<TriageBloc>.value(
            value: bloc,
            child: MaterialApp(
              theme: AppTheme.light(),
              home: Scaffold(
                body: IntakeScreen(strings: strings, localeCode: 'en'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Flooded Street'));
        await tester.pumpAndSettle();

        expect(find.textContaining(strings.gpsAttached), findsOneWidget);
        expect(find.byTooltip(strings.removeImageLabel), findsOneWidget);

        await tester.tap(find.byTooltip(strings.removeImageLabel));
        await tester.tap(
          find.byTooltip(strings.removeAttachmentLabel(strings.gpsAttached)),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining(strings.gpsAttached), findsNothing);
        expect(find.byTooltip(strings.removeImageLabel), findsNothing);
      },
    );
  });
}
