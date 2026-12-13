import 'package:flutter_test/flutter_test.dart';
import 'package:lifebridge_ai/features/report/services/sitrep_formatter.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

void main() {
  TriageResult buildSample({required String languageCode}) {
    return TriageResult(
      id: 'LB-10421',
      createdAt: DateTime(2026, 12, 13, 14, 30),
      crisisCategory: CrisisCategory.flood,
      urgencyLevel: UrgencyLevel.critical,
      urgencyReason: 'Water rising near school electrical pole.',
      title: languageCode == 'hi'
          ? 'स्कूल के पास बाढ़ और बिजली का खतरा'
          : 'Flooding Near School Gate',
      userReportedSummary: 'Water outside gate, children inside.',
      visualObservations: const <String>['Leaning pole near water'],
      extractedEntities: const ExtractedEntities(
        locationText: 'Station Road School',
        peopleAffected: '25 students',
        primaryHazards: <String>['Floodwater', 'Live wire'],
      ),
      doNowSteps: const <String>['Move to upper floor', 'Dial 112'],
      avoidSteps: const <String>['Avoid touching metal gates'],
      missingInfoPrompts: const <String>[],
      resourceCategories: const <ResourceCategory>[
        ResourceCategory.nationalEmergency,
      ],
      nearbyMapsQueries: const <String>['nearest hospital'],
      confidenceNote: 'Verify on site.',
      languageCode: languageCode,
      gpsCoordinates: '25.59410, 85.13760',
      checkedDoIndices: const <int>{0},
      verifiedResources: const <VerifiedResource>[
        VerifiedResource(
          id: 'NATIONAL_EMERGENCY',
          serviceNameEn: 'National Emergency Response (ERSS)',
          serviceNameHi: 'राष्ट्रीय आपातकालीन सेवा (ERSS)',
          phoneNumber: '112',
          categoryEn: 'Emergency',
          categoryHi: 'आपातकाल',
          descriptionEn: 'Pan-India emergency helpline.',
          descriptionHi: 'अखिल भारतीय आपातकालीन हेल्पलाइन।',
          isPrimarySos: true,
        ),
      ],
    );
  }

  group('SitRepFormatter', () {
    test(
      'formats English SitRep with checklist state and unverified disclaimer',
      () {
        final String report = SitRepFormatter.formatText(
          buildSample(languageCode: 'en'),
        );

        expect(report, contains('LIFEBridge AI Situation Report (SitRep)'));
        expect(report, contains('Incident ID: LB-10421'));
        expect(report, contains('[x] Move to upper floor'));
        expect(report, contains('[ ] Dial 112'));
        expect(report, contains('AI Visual Observations (Unverified)'));
        expect(report, contains('National Emergency Response (ERSS): 112'));
        expect(report, contains('Disclaimer: AI-assisted triage (Unverified)'));
      },
    );

    test(
      'formats Hindi SitRep cleanly with Devanagari headings and disclaimer',
      () {
        final String report = SitRepFormatter.formatText(
          buildSample(languageCode: 'hi'),
        );

        expect(report, contains('LIFEBridge AI स्थिति रिपोर्ट (SitRep)'));
        expect(report, contains('AI दृश्य अवलोकन (असत्यापित)'));
        expect(
          report,
          contains('अस्वीकरण: AI-सहायता प्राप्त ट्राइएज (असत्यापित)'),
        );
      },
    );
  });
}
