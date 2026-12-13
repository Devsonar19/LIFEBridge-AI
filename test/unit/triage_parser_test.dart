import 'package:flutter_test/flutter_test.dart';
import 'package:lifebridge_ai/features/triage/data/triage_parser.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

void main() {
  const TriageParser parser = TriageParser();

  group('TriageParser', () {
    test('parses valid structured JSON accurately', () {
      const String rawJson = '''
      {
        "crisis_category": "FLOOD",
        "urgency_level": "CRITICAL",
        "urgency_reason": "Children trapped near leaning electrical pole in floodwater.",
        "title": "Flooded School Gate With Live Wire Risk",
        "user_reported_summary": "Knee-deep water outside primary school gate.",
        "visual_observations": ["Leaning concrete pole", "Submerged road surface"],
        "extracted_entities": {
          "location_text": "Primary School Gate",
          "people_affected": "School children",
          "primary_hazards": ["Electrocution risk", "Rising floodwater"]
        },
        "do_now_steps": ["Keep children inside on upper floor", "Call 112"],
        "avoid_steps": ["Do not step near the leaning electrical pole"],
        "missing_info_prompts": ["Exact school name?"],
        "resource_categories": ["NATIONAL_EMERGENCY", "DISASTER_MANAGEMENT", "CHILD_HELPLINE"],
        "nearby_maps_queries": ["nearest hospital", "flood shelter"],
        "confidence_note": "Clear visual hazard detected."
      }
      ''';

      final TriageResult result = parser.parse(
        rawResponse: rawJson,
        languageCode: 'en',
        hadImage: true,
        gpsCoordinates: '25.59410, 85.13760',
      );

      expect(result.crisisCategory, CrisisCategory.flood);
      expect(result.urgencyLevel, UrgencyLevel.critical);
      expect(result.isCritical, isTrue);
      expect(result.visualObservations, hasLength(2));
      expect(result.extractedEntities.locationText, 'Primary School Gate');
      expect(
        result.resourceCategories,
        containsAll(<ResourceCategory>[
          ResourceCategory.nationalEmergency,
          ResourceCategory.disasterManagement,
          ResourceCategory.childHelpline,
        ]),
      );
      expect(result.gpsCoordinates, '25.59410, 85.13760');
    });

    test(
      'strips markdown code fences and enforces empty visuals when no image',
      () {
        const String fencedJson = '''
      ```json
      {
        "crisis_category": "UNKNOWN_TYPE",
        "urgency_level": "HIGH",
        "title": "Urgent Assistance Needed",
        "user_reported_summary": "Reported power outage and medical distress.",
        "visual_observations": ["Hallucinated visual"],
        "resource_categories": ["INVALID_TAG"]
      }
      ```
      ''';

        final TriageResult result = parser.parse(
          rawResponse: fencedJson,
          languageCode: 'en',
          hadImage: false,
        );

        expect(result.crisisCategory, CrisisCategory.other);
        expect(result.urgencyLevel, UrgencyLevel.high);
        expect(result.visualObservations, isEmpty);
        expect(result.doNowSteps, isNotEmpty);
        expect(result.resourceCategories, const <ResourceCategory>[
          ResourceCategory.nationalEmergency,
        ]);
      },
    );

    test('throws TriageParseException on malformed JSON', () {
      expect(
        () => parser.parse(
          rawResponse: 'not valid json {{{',
          languageCode: 'en',
          hadImage: false,
        ),
        throwsA(isA<TriageParseException>()),
      );
    });
  });
}
