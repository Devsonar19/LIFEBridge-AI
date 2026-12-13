import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_theme.dart';
import 'package:lifebridge_ai/core/widgets/tactile_glass_button.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/action_plan_card.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/clarifier_chips_bar.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/loading_dashboard_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(Widget child, {bool disableAnimations = false}) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
  }

  group('Interactive triage widgets & reduced-motion accessibility', () {
    testWidgets(
      'ClarifierChipsBar reveals labeled input on chip tap and submits clarification',
      (WidgetTester tester) async {
        String? submitted;
        final AppStrings strings = AppStrings.ofLocale('en');

        await tester.pumpWidget(
          wrap(
            ClarifierChipsBar(
              prompts: const <String>['Water depth?', 'People trapped?'],
              strings: strings,
              isRefreshing: false,
              onSubmitClarification: (String value) => submitted = value,
            ),
          ),
        );

        expect(find.text('Water depth?'), findsOneWidget);
        await tester.tap(find.text('Water depth?'));
        await tester.pumpAndSettle();

        final Finder inputFinder = find.byType(TextField);
        expect(inputFinder, findsOneWidget);
        await tester.enterText(inputFinder, 'Waist deep water near gate 2');
        await tester.tap(find.text(strings.updateAnalysis));
        await tester.pump();

        expect(submitted, 'Waist deep water near gate 2');
      },
    );

    testWidgets(
      'ActionPlanCard toggles Do Now & Avoid rows and exposes checked semantics',
      (WidgetTester tester) async {
        int? toggledDo;
        int? toggledAvoid;
        final AppStrings strings = AppStrings.ofLocale('en');

        await tester.pumpWidget(
          wrap(
            ActionPlanCard(
              doSteps: const <String>['Turn off main power', 'Move upstairs'],
              avoidSteps: const <String>['Do not walk in knee-deep current'],
              checkedDoIndices: const <int>{0},
              checkedAvoidIndices: const <int>{},
              strings: strings,
              onToggleDo: (int index) => toggledDo = index,
              onToggleAvoid: (int index) => toggledAvoid = index,
            ),
          ),
        );

        final SemanticsHandle semantics = tester.ensureSemantics();
        await tester.tap(find.text('Move upstairs'));
        await tester.pump();
        expect(toggledDo, 1);

        await tester.tap(find.text('Do not walk in knee-deep current'));
        await tester.pump();
        expect(toggledAvoid, 0);

        expect(
          tester.getSemantics(find.bySemanticsLabel('Turn off main power')),
          matchesSemantics(
            label: 'Turn off main power',
            isButton: true,
            hasCheckedState: true,
            isChecked: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        semantics.dispose();
      },
    );

    testWidgets(
      'LoadingDashboardCard and TactileGlassButton honor disableAnimations preference',
      (WidgetTester tester) async {
        final AppStrings strings = AppStrings.ofLocale('en');

        await tester.pumpWidget(
          wrap(
            Column(
              children: <Widget>[
                LoadingDashboardCard(stageIndex: 1, strings: strings),
                TactileGlassButton(
                  icon: LucideIcons.locateFixed,
                  label: strings.attachGps,
                  compact: true,
                  isLoading: true,
                ),
              ],
            ),
            disableAnimations: true,
          ),
        );

        expect(find.text(strings.analyzingStep2), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byIcon(Icons.hourglass_top), findsOneWidget);
        expect(find.byIcon(LucideIcons.hourglass), findsOneWidget);
      },
    );
  });
}
