import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifebridge_ai/features/history/cubit/history_cubit.dart';
import 'package:lifebridge_ai/features/history/data/history_repository.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TriageResult makeResult(String id, String title) {
    return TriageResult(
      id: id,
      createdAt: DateTime(2026, 12, 13, 12, 0),
      crisisCategory: CrisisCategory.flood,
      urgencyLevel: UrgencyLevel.high,
      urgencyReason: 'Water rising near school.',
      title: title,
      userReportedSummary: 'Street waterlogging reported.',
      visualObservations: const <String>[],
      extractedEntities: const ExtractedEntities(
        locationText: 'Sector 4',
        peopleAffected: 'Residents',
        primaryHazards: <String>['Waterlogging'],
      ),
      doNowSteps: const <String>['Move to higher ground'],
      avoidSteps: const <String>['Avoid submerged poles'],
      missingInfoPrompts: const <String>[],
      resourceCategories: const <ResourceCategory>[
        ResourceCategory.nationalEmergency,
      ],
      nearbyMapsQueries: const <String>['nearest relief shelter'],
      confidenceNote: 'Verify with authorities.',
      languageCode: 'en',
    );
  }

  group('HistoryCubit', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    blocTest<HistoryCubit, HistoryState>(
      'loads, saves, deletes, and clears incident history cleanly',
      build: () => HistoryCubit(repository: HistoryRepository()),
      act: (HistoryCubit cubit) async {
        await cubit.loadHistory();
        await cubit.saveIncident(makeResult('LB-1', 'Flood Report'));
        await cubit.saveIncident(makeResult('LB-2', 'Highway Report'));
        await cubit.deleteIncident('LB-1');
        await cubit.clearAll();
      },
      expect: () => <HistoryState>[
        const HistoryState(items: <TriageResult>[], isLoaded: true),
        HistoryState(
          items: <TriageResult>[makeResult('LB-1', 'Flood Report')],
          isLoaded: true,
        ),
        HistoryState(
          items: <TriageResult>[
            makeResult('LB-2', 'Highway Report'),
            makeResult('LB-1', 'Flood Report'),
          ],
          isLoaded: true,
        ),
        HistoryState(
          items: <TriageResult>[makeResult('LB-2', 'Highway Report')],
          isLoaded: true,
        ),
        const HistoryState(items: <TriageResult>[], isLoaded: true),
      ],
    );
  });
}
