import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_bloc.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_state.dart';
import 'package:lifebridge_ai/features/triage/data/gemini_triage_service.dart';
import 'package:lifebridge_ai/features/triage/data/verified_resource_repository.dart';
import 'package:lifebridge_ai/features/triage/domain/models/crisis_input.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:mocktail/mocktail.dart';

class _MockGeminiTriageService extends Mock implements GeminiTriageService {}

class _MockVerifiedResourceRepository extends Mock
    implements VerifiedResourceRepository {}

void main() {
  late _MockGeminiTriageService mockService;
  late _MockVerifiedResourceRepository mockRepo;

  setUpAll(() {
    registerFallbackValue(const CrisisInput());
    registerFallbackValue(const <ResourceCategory>[]);
  });

  setUp(() {
    mockService = _MockGeminiTriageService();
    mockRepo = _MockVerifiedResourceRepository();
  });

  final TriageResult sampleResult = TriageResult(
    id: 'LB-90001',
    createdAt: DateTime(2026, 12, 13, 12, 0),
    crisisCategory: CrisisCategory.roadAccident,
    urgencyLevel: UrgencyLevel.critical,
    urgencyReason: 'Injured passengers on highway.',
    title: 'Highway Collision on NH-48',
    userReportedSummary: 'Two people injured near divider.',
    visualObservations: const <String>['Damaged sedan'],
    extractedEntities: const ExtractedEntities(
      locationText: 'NH-48 Milestone 42',
      peopleAffected: '2 passengers',
      primaryHazards: <String>['Traffic'],
    ),
    doNowSteps: const <String>['Call 112 and 1033'],
    avoidSteps: const <String>['Do not move victim with spine injury'],
    missingInfoPrompts: const <String>['Are victims conscious?'],
    resourceCategories: const <ResourceCategory>[
      ResourceCategory.nationalEmergency,
      ResourceCategory.highwayAccident,
    ],
    nearbyMapsQueries: const <String>['nearest trauma center'],
    confidenceNote: 'Verify on site.',
    languageCode: 'en',
  );

  const VerifiedResource sos112 = VerifiedResource(
    id: 'NATIONAL_EMERGENCY',
    serviceNameEn: 'National Emergency Response (ERSS)',
    serviceNameHi: 'राष्ट्रीय आपातकालीन सेवा',
    phoneNumber: '112',
    categoryEn: 'Emergency',
    categoryHi: 'आपातकाल',
    descriptionEn: 'Pan-India emergency helpline.',
    descriptionHi: 'आपातकालीन हेल्पलाइन',
    isPrimarySos: true,
  );

  group('TriageBloc', () {
    blocTest<TriageBloc, TriageState>(
      'emits loading stages then TriageLoaded with verified resources on success',
      build: () {
        when(
          () => mockService.analyzeCrisis(any()),
        ).thenAnswer((_) async => sampleResult);
        when(
          () => mockRepo.resolveResources(any()),
        ).thenAnswer((_) async => const <VerifiedResource>[sos112]);
        return TriageBloc(
          triageService: mockService,
          resourceRepository: mockRepo,
        );
      },
      act: (TriageBloc bloc) =>
          bloc.add(const TriageSubmitted(CrisisInput(text: 'Highway crash'))),
      expect: () => <Matcher>[
        isA<TriageLoading>(),
        isA<TriageLoading>(),
        isA<TriageLoading>(),
        isA<TriageLoaded>().having(
          (TriageLoaded s) => s.result.verifiedResources,
          'verifiedResources',
          contains(sos112),
        ),
      ],
    );

    blocTest<TriageBloc, TriageState>(
      'emits TriageError with offline emergency fallback resources on API failure',
      build: () {
        when(
          () => mockService.analyzeCrisis(any()),
        ).thenThrow(const GeminiTriageException('Network down'));
        when(
          () => mockRepo.getOfflineEmergencyDefaults(),
        ).thenAnswer((_) async => const <VerifiedResource>[sos112]);
        return TriageBloc(
          triageService: mockService,
          resourceRepository: mockRepo,
        );
      },
      act: (TriageBloc bloc) =>
          bloc.add(const TriageSubmitted(CrisisInput(text: 'Help needed'))),
      expect: () => <Matcher>[
        isA<TriageLoading>(),
        isA<TriageLoading>(),
        isA<TriageError>().having(
          (TriageError s) => s.fallbackResources,
          'fallbackResources',
          contains(sos112),
        ),
      ],
    );

    blocTest<TriageBloc, TriageState>(
      'toggles Do Now checklist index and appends clarification context on submit',
      build: () {
        when(
          () => mockService.analyzeCrisis(any()),
        ).thenAnswer((_) async => sampleResult);
        when(
          () => mockRepo.resolveResources(any()),
        ).thenAnswer((_) async => const <VerifiedResource>[sos112]);
        return TriageBloc(
          triageService: mockService,
          resourceRepository: mockRepo,
        );
      },
      act: (TriageBloc bloc) async {
        bloc.add(const TriageSubmitted(CrisisInput(text: 'Highway crash')));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TriageDoStepToggled(0));
        bloc.add(const TriageClarificationSubmitted('Both are conscious'));
      },
      verify: (TriageBloc bloc) {
        verify(
          () => mockService.analyzeCrisis(
            any(
              that: isA<CrisisInput>().having(
                (CrisisInput i) => i.clarifications,
                'clarifications',
                contains('Both are conscious'),
              ),
            ),
          ),
        ).called(1);
      },
    );
  });
}
