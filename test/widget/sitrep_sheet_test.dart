import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_theme.dart';
import 'package:lifebridge_ai/features/report/presentation/sitrep_sheet.dart';
import 'package:lifebridge_ai/features/report/services/sitrep_exporter.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

class _FakeSitRepExporter implements SitRepExporter {
  TriageResult? exportedResult;

  @override
  Future<void> export(TriageResult result) async {
    exportedResult = result;
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'SitRepSheet copies formatted report and triggers SitRepExporter on Export PDF',
    (WidgetTester tester) async {
      String? copiedClipboard;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          if (call.method == 'Clipboard.setData') {
            copiedClipboard =
                (call.arguments as Map<dynamic, dynamic>)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });

      final _FakeSitRepExporter exporter = _FakeSitRepExporter();
      final TriageResult sample = TriageResult(
        id: 'LB-77777',
        createdAt: DateTime(2026, 12, 13, 14, 0),
        crisisCategory: CrisisCategory.flood,
        urgencyLevel: UrgencyLevel.high,
        urgencyReason: 'Waterlogged street.',
        title: 'Street Flooding Alert',
        userReportedSummary: 'Water entering homes.',
        visualObservations: const <String>['Waterlogged road'],
        extractedEntities: const ExtractedEntities(
          locationText: 'Sector 4',
          peopleAffected: '10 residents',
          primaryHazards: <String>['Water'],
        ),
        doNowSteps: const <String>['Turn off main breaker'],
        avoidSteps: const <String>['Avoid submerged poles'],
        missingInfoPrompts: const <String>[],
        resourceCategories: const <ResourceCategory>[
          ResourceCategory.nationalEmergency,
        ],
        nearbyMapsQueries: const <String>['nearest shelter'],
        confidenceNote: 'Verify locally.',
        languageCode: 'en',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SitRepSheet(
              result: sample,
              strings: AppStrings.ofLocale('en'),
              exporter: exporter,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Situation Report (SitRep)'), findsOneWidget);

      await tester.tap(find.text('Copy for WhatsApp / SMS'));
      await tester.pump();
      expect(copiedClipboard, contains('Incident ID: LB-77777'));
      expect(find.text('Copied to clipboard'), findsOneWidget);

      await tester.tap(find.text('Export PDF'));
      await tester.pump();
      expect(exporter.exportedResult, sample);
    },
  );
}
