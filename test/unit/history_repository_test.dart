import 'package:flutter_test/flutter_test.dart';
import 'package:lifebridge_ai/features/history/data/history_repository.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  TriageResult makeResult(String id, String title) {
    return TriageResult(
      id: id,
      createdAt: DateTime(2026, 12, 13, 12, 0),
      crisisCategory: CrisisCategory.flood,
      urgencyLevel: UrgencyLevel.high,
      urgencyReason: 'Rising water.',
      title: title,
      userReportedSummary: 'Water in street.',
      visualObservations: const <String>[],
      extractedEntities: const ExtractedEntities(
        locationText: 'Sector 4',
        peopleAffected: 'Residents',
        primaryHazards: <String>['Water'],
      ),
      doNowSteps: const <String>['Move upstairs'],
      avoidSteps: const <String>['Avoid wires'],
      missingInfoPrompts: const <String>[],
      resourceCategories: const <ResourceCategory>[
        ResourceCategory.nationalEmergency,
      ],
      nearbyMapsQueries: const <String>['hospital'],
      confidenceNote: 'Verify.',
      languageCode: 'en',
    );
  }

  group('HistoryRepository', () {
    test(
      'saves, deduplicates, deletes, and clears incident history locally',
      () async {
        final HistoryRepository repo = HistoryRepository();

        await repo.saveIncident(makeResult('LB-1', 'First'));
        await repo.saveIncident(makeResult('LB-2', 'Second'));
        await repo.saveIncident(makeResult('LB-1', 'First Updated'));

        final List<TriageResult> loaded = await repo.loadHistory();
        expect(loaded, hasLength(2));
        expect(loaded.first.id, 'LB-1');
        expect(loaded.first.title, 'First Updated');

        final List<TriageResult> afterDelete = await repo.deleteIncident(
          'LB-2',
        );
        expect(afterDelete, hasLength(1));
        expect(afterDelete.first.id, 'LB-1');

        await repo.clearAll();
        expect(await repo.loadHistory(), isEmpty);
      },
    );
  });
}
