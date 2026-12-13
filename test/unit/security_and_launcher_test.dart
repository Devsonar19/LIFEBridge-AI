import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/utils/emergency_launcher.dart';
import 'package:lifebridge_ai/features/triage/data/gemini_triage_schema.dart';
import 'package:lifebridge_ai/features/triage/data/gemini_triage_service.dart';
import 'package:lifebridge_ai/features/triage/domain/models/crisis_input.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

void main() {
  group('Security guardrails & schema alignment', () {
    test('GeminiTriageSchema enums stay aligned with domain enums', () {
      final Map<String, dynamic> props =
          GeminiTriageSchema.responseSchema['properties']
              as Map<String, dynamic>;

      final List<String> schemaCategories =
          (props['crisis_category']['enum'] as List<dynamic>).cast<String>();
      final List<String> schemaUrgency =
          (props['urgency_level']['enum'] as List<dynamic>).cast<String>();
      final List<String> schemaResources =
          (props['resource_categories']['items']['enum'] as List<dynamic>)
              .cast<String>();

      expect(
        schemaCategories,
        equals(CrisisCategory.values.map((CrisisCategory e) => e.key).toList()),
      );
      expect(
        schemaUrgency,
        equals(UrgencyLevel.values.map((UrgencyLevel e) => e.key).toList()),
      );
      expect(
        schemaResources,
        equals(
          ResourceCategory.values.map((ResourceCategory e) => e.key).toList(),
        ),
      );
      expect(
        GeminiTriageSchema.systemPrompt,
        contains('NEVER generate or guess phone numbers'),
      );
    });

    test('GeminiTriageService rejects insecure HTTP external proxy URLs', () {
      final GeminiTriageService insecure = GeminiTriageService(
        proxyUrl: 'http://untrusted-proxy.example.com/triage',
      );
      expect(
        () => insecure.analyzeCrisis(const CrisisInput(text: 'Flood alert')),
        throwsA(isA<GeminiTriageException>()),
      );
    });

    test('GeminiTriageService rejects unsafe model identifiers', () {
      final GeminiTriageService invalidModel = GeminiTriageService(
        apiKey: 'test-key',
        modelName: '../admin/override',
      );
      expect(
        () =>
            invalidModel.analyzeCrisis(const CrisisInput(text: 'Flood alert')),
        throwsA(isA<GeminiTriageException>()),
      );
    });

    testWidgets(
      'EmergencyLauncher sanitizes phone numbers and blocks injection attempts',
      (WidgetTester tester) async {
        final AppStrings strings = AppStrings.ofLocale('en');
        String? clipboardText;
        final List<Uri> launchedUris = <Uri>[];

        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (MethodCall call) async {
            if (call.method == 'Clipboard.setData') {
              clipboardText =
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

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (BuildContext context) => Column(
                  children: <Widget>[
                    TextButton(
                      onPressed: () => EmergencyLauncher.callOrCopy(
                        context,
                        phoneNumber: 'javascript:alert(1)',
                        strings: strings,
                        launcher: (Uri uri) async {
                          launchedUris.add(uri);
                          return false;
                        },
                      ),
                      child: const Text('Invalid'),
                    ),
                    TextButton(
                      onPressed: () => EmergencyLauncher.callOrCopy(
                        context,
                        phoneNumber: '112',
                        strings: strings,
                        launcher: (Uri uri) async {
                          launchedUris.add(uri);
                          return false;
                        },
                      ),
                      child: const Text('Valid'),
                    ),
                    TextButton(
                      onPressed: () => EmergencyLauncher.openMapsSearch(
                        context,
                        query: 'nearest trauma center',
                        launcher: (Uri uri) async {
                          launchedUris.add(uri);
                          return false;
                        },
                      ),
                      child: const Text('Maps'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Invalid'));
        await tester.pumpAndSettle();
        expect(launchedUris, isEmpty);
        expect(clipboardText, isNull);

        await tester.tap(find.text('Valid'));
        await tester.pumpAndSettle();
        expect(launchedUris.last, Uri(scheme: 'tel', path: '112'));
        expect(clipboardText, '112');
        expect(find.text('112 — ${strings.copiedToast}'), findsOneWidget);

        await tester.tap(find.text('Maps'));
        await tester.pumpAndSettle();
        expect(
          launchedUris.last.toString(),
          'https://www.google.com/maps/search/?api=1&query=nearest+trauma+center',
        );
        expect(clipboardText, contains('https://www.google.com/maps/search/'));
      },
    );
  });
}
