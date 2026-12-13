import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifebridge_ai/app.dart';
import 'package:lifebridge_ai/features/history/data/history_repository.dart';
import 'package:lifebridge_ai/features/triage/data/gemini_triage_service.dart';
import 'package:lifebridge_ai/features/triage/data/verified_resource_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets(
    'IntakeScreen renders controls, demo presets, toggles EN/HI, and blocks empty submit on mobile width',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        LifeBridgeApp(
          triageService: GeminiTriageService(apiKey: ''),
          resourceRepository: VerifiedResourceRepository(),
          historyRepository: HistoryRepository(),
        ),
      );
      await tester.pumpAndSettle();

      // Core intake controls and 3 demo presets
      expect(find.text('LIFEBridge AI'), findsOneWidget);
      expect(find.text('Analyze Crisis'), findsOneWidget);
      expect(find.text('Flooded Street'), findsOneWidget);
      expect(find.text('Road Accident'), findsOneWidget);
      expect(find.text('Missing Person'), findsOneWidget);

      // Empty submission validation
      await tester.ensureVisible(find.text('Analyze Crisis'));
      await tester.tap(find.text('Analyze Crisis'));
      await tester.pump();
      expect(
        find.text(
          'Please enter details, attach a photo, or record a voice note first.',
        ),
        findsOneWidget,
      );

      // Toggle EN -> HI
      await tester.tap(find.text('हिं'));
      await tester.pumpAndSettle();
      expect(find.text('संकट का विश्लेषण करें'), findsOneWidget);

      // Toggle Light -> Dark theme (bilingual tooltip in HI mode)
      final Finder themeButton = find.byTooltip('डार्क मोड');
      expect(themeButton, findsOneWidget);
      await tester.tap(themeButton);
      await tester.pumpAndSettle();
      expect(find.byTooltip('लाइट मोड'), findsOneWidget);
    },
  );
}
