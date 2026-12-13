import 'package:flutter_test/flutter_test.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';

void main() {
  group('AppStrings localization & semantics helpers', () {
    for (final String locale in <String>['en', 'hi']) {
      test('provides non-empty UI and accessibility labels for $locale', () {
        final AppStrings strings = AppStrings.ofLocale(locale);

        expect(strings.isHindi, locale == 'hi');
        expect(strings.heroTitle, isNotEmpty);
        expect(strings.heroSubtitle, isNotEmpty);
        expect(strings.analyzeCrisis, isNotEmpty);
        expect(strings.call112Banner, isNotEmpty);
        expect(strings.aiDisclaimerPill, isNotEmpty);
        expect(strings.homeButtonLabel, isNotEmpty);
        expect(strings.switchToLightLabel, isNotEmpty);
        expect(strings.switchToDarkLabel, isNotEmpty);
        expect(strings.switchLanguageLabel, isNotEmpty);
        expect(strings.loadingProgressLabel, isNotEmpty);

        expect(strings.hazardsCount(1), isNotEmpty);
        expect(strings.hazardsCount(3), contains('3'));
        expect(strings.urgencySemantic('HIGH'), contains('HIGH'));
        expect(strings.deleteIncidentLabel('Report A'), contains('Report A'));
        expect(strings.removeAttachmentLabel('GPS'), contains('GPS'));
        expect(strings.findOnMapsLabel('hospital'), contains('hospital'));
      });
    }

    test('maps every urgency level and crisis category cleanly in EN & HI', () {
      final AppStrings en = AppStrings.ofLocale('en');
      final AppStrings hi = AppStrings.ofLocale('hi');

      for (final String level in <String>[
        'CRITICAL',
        'HIGH',
        'MODERATE',
        'LOW',
        'UNKNOWN',
      ]) {
        expect(en.urgencyLabel(level), isNotEmpty);
        expect(hi.urgencyLabel(level), isNotEmpty);
      }

      for (final String cat in <String>[
        'FLOOD',
        'MEDICAL',
        'ROAD_ACCIDENT',
        'MISSING_PERSON',
        'FOOD_SHORTAGE',
        'FIRE',
        'PUBLIC_SAFETY',
        'OTHER',
      ]) {
        expect(en.categoryLabel(cat), isNotEmpty);
        expect(hi.categoryLabel(cat), isNotEmpty);
      }
    });
  });
}
