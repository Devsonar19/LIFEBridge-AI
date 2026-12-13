import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_theme.dart';
import 'package:lifebridge_ai/core/widgets/pinned_sos_banner.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_bloc.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lifebridge_ai/features/triage/data/gemini_triage_service.dart';
import 'package:lifebridge_ai/features/triage/data/verified_resource_repository.dart';
import 'package:lifebridge_ai/features/triage/domain/models/crisis_input.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:lifebridge_ai/features/triage/presentation/screens/triage_dashboard_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'TriageDashboardScreen renders Side Panel navigation without page scrolling and switches sections',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(760, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final TriageResult criticalResult = TriageResult(
        id: 'LB-55555',
        createdAt: DateTime(2026, 12, 13, 12, 15),
        crisisCategory: CrisisCategory.flood,
        urgencyLevel: UrgencyLevel.critical,
        urgencyReason: 'Electric pole leaning near flooded school.',
        title: 'Critical Flood Hazard Outside School',
        userReportedSummary: 'Knee-deep water outside gate.',
        visualObservations: const <String>['Leaning electrical pole'],
        extractedEntities: const ExtractedEntities(
          locationText: 'Primary School Gate',
          peopleAffected: 'Students',
          primaryHazards: <String>['Live wire', 'Floodwater'],
        ),
        doNowSteps: const <String>['Stay indoors on upper floor'],
        avoidSteps: const <String>['Avoid water near poles'],
        missingInfoPrompts: const <String>['Exact school name?'],
        resourceCategories: const <ResourceCategory>[
          ResourceCategory.nationalEmergency,
          ResourceCategory.disasterManagement,
        ],
        nearbyMapsQueries: const <String>['nearest hospital'],
        confidenceNote: 'Verify with authorities.',
        languageCode: 'en',
        verifiedResources: const <VerifiedResource>[
          VerifiedResource(
            id: 'NATIONAL_EMERGENCY',
            serviceNameEn: 'National Emergency Response (ERSS)',
            serviceNameHi: 'राष्ट्रीय आपातकालीन सेवा',
            phoneNumber: '112',
            categoryEn: 'Emergency',
            categoryHi: 'आपातकाल',
            descriptionEn: 'Unified emergency helpline.',
            descriptionHi: 'एकीकृत आपातकालीन हेल्पलाइन',
            isPrimarySos: true,
          ),
        ],
      );

      await tester.pumpWidget(
        BlocProvider<TriageBloc>(
          create: (_) => TriageBloc(
            triageService: GeminiTriageService(apiKey: ''),
            resourceRepository: VerifiedResourceRepository(),
          )..add(TriageLoadedFromHistory(criticalResult)),
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: TriageDashboardScreen(
                strings: AppStrings.ofLocale('en'),
                localeCode: 'en',
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Initial Overview tab + Side Panel quick SOS & Share CTA
      expect(find.byType(PinnedSosBanner), findsOneWidget);
      expect(find.text('Call 112 — National Emergency'), findsOneWidget);
      expect(
        find.text('AI-Assisted Triage — Verify with Authorities'),
        findsOneWidget,
      );
      expect(find.text('AI Visual Findings'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('Share Situation Report'), findsOneWidget);
      expect(find.text('112'), findsWidgets);

      // Switch to Action Plan via Side Panel
      await tester.tap(find.text('Action Plan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Immediate Action Plan'), findsOneWidget);
      expect(find.text('Stay indoors on upper floor'), findsOneWidget);

      // Switch to Verified Helplines via Side Panel
      await tester.tap(find.text('Verified Helplines'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Find Nearby on Google Maps'), findsOneWidget);

      // Switch to Situation Report via Side Panel
      await tester.tap(find.text('Situation Report'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Copy for WhatsApp / SMS'), findsOneWidget);
      expect(find.text('Export PDF'), findsOneWidget);
    },
  );

  testWidgets(
    'TriageDashboardScreen renders OfflineEmergencyFallback with 112 and Retry on TriageError',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        BlocProvider<TriageBloc>(
          create: (_) =>
              TriageBloc(
                triageService: GeminiTriageService(apiKey: ''),
                resourceRepository: VerifiedResourceRepository(),
              )..add(
                const TriageSubmitted(CrisisInput(text: 'Need emergency help')),
              ),
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: TriageDashboardScreen(
                strings: AppStrings.ofLocale('en'),
                localeCode: 'en',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PinnedSosBanner), findsOneWidget);
      expect(
        find.text('AI Analysis Unavailable — Safe Emergency Fallback'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('112'), findsWidgets);
    },
  );
}
