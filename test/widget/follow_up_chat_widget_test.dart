import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_theme.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_bloc.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lifebridge_ai/features/triage/data/gemini_triage_service.dart';
import 'package:lifebridge_ai/features/triage/data/verified_resource_repository.dart';
import 'package:lifebridge_ai/features/triage/domain/models/crisis_input.dart';
import 'package:lifebridge_ai/features/triage/domain/models/follow_up_message.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:lifebridge_ai/features/triage/presentation/screens/triage_dashboard_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockGeminiTriageService extends Mock implements GeminiTriageService {}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(const CrisisInput());
    registerFallbackValue(<FollowUpMessage>[]);
  });

  TriageResult makeIncident() {
    return TriageResult(
      id: 'LB-6100',
      createdAt: DateTime(2026, 12, 13, 16, 40),
      crisisCategory: CrisisCategory.roadAccident,
      urgencyLevel: UrgencyLevel.high,
      urgencyReason: 'Two-wheeler collision near highway junction.',
      title: 'Junction Collision Assistance',
      userReportedSummary: 'Rider conscious near divider.',
      visualObservations: const <String>['Damaged motorcycle on shoulder'],
      extractedEntities: const ExtractedEntities(
        locationText: 'NH-48 Bypass',
        peopleAffected: '1 rider',
        primaryHazards: <String>['Fast traffic'],
      ),
      doNowSteps: const <String>['Dial 112 and keep rider still'],
      avoidSteps: const <String>['Do not remove helmet unnecessarily'],
      missingInfoPrompts: const <String>['Is there active bleeding?'],
      resourceCategories: const <ResourceCategory>[
        ResourceCategory.nationalEmergency,
      ],
      nearbyMapsQueries: const <String>['nearest trauma center'],
      confidenceNote: 'Verify responder dispatch.',
      languageCode: 'en',
      verifiedResources: const <VerifiedResource>[
        VerifiedResource(
          id: 'NATIONAL_EMERGENCY',
          serviceNameEn: 'National Emergency Response (ERSS)',
          serviceNameHi: 'राष्ट्रीय आपातकालीन सेवा',
          phoneNumber: '112',
          categoryEn: 'Emergency',
          categoryHi: 'आपातकाल',
          descriptionEn: 'Unified helpline',
          descriptionHi: 'राष्ट्रीय हेल्पलाइन',
          isPrimarySos: true,
        ),
      ],
    );
  }

  setUpAll(() {
    registerFallbackValue(makeIncident());
  });

  testWidgets(
    'Dashboard AI Step Guide tab supports quick prompts, multi-turn replies, and accessibility guidelines',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1100, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final _MockGeminiTriageService mockService = _MockGeminiTriageService();
      when(
        () => mockService.askFollowUp(
          result: any(named: 'result'),
          input: any(named: 'input'),
          history: any(named: 'history'),
          question: any(named: 'question'),
        ),
      ).thenAnswer(
        (_) async =>
            'Step 1: Turn on hazard lights.\nStep 2: Stay off the highway lane.',
      );

      final TriageBloc bloc = TriageBloc(
        triageService: mockService,
        resourceRepository: VerifiedResourceRepository(),
      )..add(TriageLoadedFromHistory(makeIncident()));
      addTearDown(bloc.close);

      final AppStrings strings = AppStrings.ofLocale('en');
      await tester.pumpWidget(
        BlocProvider<TriageBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: TriageDashboardScreen(strings: strings, localeCode: 'en'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(strings.navChat));
      await tester.pumpAndSettle();

      expect(find.text(strings.chatTitle), findsOneWidget);
      expect(find.text(strings.chatQuickPrompts.first), findsOneWidget);

      await tester.tap(find.text(strings.chatQuickPrompts.first));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Step 1: Turn on hazard lights.\nStep 2: Stay off the highway lane.',
        ),
        findsOneWidget,
      );

      await tester.enterText(
        find.byType(TextField),
        'Should I remove the helmet?',
      );
      await tester.tap(find.byTooltip(strings.chatSendLabel));
      await tester.pumpAndSettle();

      expect(find.text('Should I remove the helmet?'), findsOneWidget);

      final SemanticsHandle semantics = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    },
  );
}
