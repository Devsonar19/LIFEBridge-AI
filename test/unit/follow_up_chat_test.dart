import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_bloc.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_state.dart';
import 'package:lifebridge_ai/features/triage/data/gemini_triage_service.dart';
import 'package:lifebridge_ai/features/triage/data/verified_resource_repository.dart';
import 'package:lifebridge_ai/features/triage/domain/models/crisis_input.dart';
import 'package:lifebridge_ai/features/triage/domain/models/follow_up_message.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:mocktail/mocktail.dart';

class _MockGeminiTriageService extends Mock implements GeminiTriageService {}

void main() {
  final TriageResult sampleResult = TriageResult(
    id: 'LB-5001',
    createdAt: DateTime(2026, 12, 13, 16, 30),
    crisisCategory: CrisisCategory.flood,
    urgencyLevel: UrgencyLevel.critical,
    urgencyReason: 'Electric pole leaning in flooded school street.',
    title: 'Flooded School Gate Hazard',
    userReportedSummary: 'Water rising outside primary school gate.',
    visualObservations: const <String>['Leaning electric pole in water'],
    extractedEntities: const ExtractedEntities(
      locationText: 'Station Road School',
      peopleAffected: '10 students',
      primaryHazards: <String>['Live wire', 'Rising water'],
    ),
    doNowSteps: const <String>[
      'Move children upstairs',
      'Call 112 immediately',
    ],
    avoidSteps: const <String>['Stay away from metal poles'],
    missingInfoPrompts: const <String>['Exact water depth?'],
    resourceCategories: const <ResourceCategory>[
      ResourceCategory.nationalEmergency,
    ],
    nearbyMapsQueries: const <String>['nearest relief shelter'],
    confidenceNote: 'Verify electrical shutoff.',
    languageCode: 'en',
    verifiedResources: const <VerifiedResource>[
      VerifiedResource(
        id: 'NATIONAL_EMERGENCY',
        serviceNameEn: 'National Emergency Response (ERSS)',
        serviceNameHi: 'राष्ट्रीय आपातकालीन सेवा',
        phoneNumber: '112',
        categoryEn: 'Emergency',
        categoryHi: 'आपातकाल',
        descriptionEn: 'Unified emergency helpline',
        descriptionHi: 'राष्ट्रीय हेल्पलाइन',
        isPrimarySos: true,
      ),
    ],
  );

  setUpAll(() {
    registerFallbackValue(const CrisisInput());
    registerFallbackValue(sampleResult);
    registerFallbackValue(const <FollowUpMessage>[]);
  });

  group('GeminiTriageService.askFollowUp', () {
    test(
      'sends incident context snapshot, prior chat turns, and question to Gemini',
      () async {
        late Map<String, dynamic> capturedBody;

        final MockClient mockClient = MockClient((http.Request req) async {
          capturedBody = jsonDecode(req.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode(<String, dynamic>{
              'candidates': <Map<String, dynamic>>[
                <String, dynamic>{
                  'content': <String, dynamic>{
                    'parts': <Map<String, dynamic>>[
                      <String, dynamic>{
                        'text':
                            'Step 1: Keep students away from walls touching submerged conduits.\nStep 2: Call 112 and report the leaning pole.',
                      },
                    ],
                  },
                },
              ],
            }),
            200,
          );
        });

        final GeminiTriageService service = GeminiTriageService(
          httpClient: mockClient,
          apiKey: 'test-key-123',
        );

        final String reply = await service.askFollowUp(
          result: sampleResult,
          input: const CrisisInput(text: 'Water outside school gate'),
          history: <FollowUpMessage>[
            FollowUpMessage(
              id: 'u1',
              isUser: true,
              text: 'Is the first floor safe?',
              timestamp: DateTime(2026, 12, 13, 16, 31),
            ),
            FollowUpMessage(
              id: 'a1',
              isUser: false,
              text: 'Step 1: Move to upper floor away from windows.',
              timestamp: DateTime(2026, 12, 13, 16, 31),
            ),
          ],
          question: 'What if water reaches the staircase?',
        );

        expect(reply, contains('Step 1'));
        final List<dynamic> contents =
            capturedBody['contents'] as List<dynamic>;
        expect(contents, hasLength(5));
        expect(
          contents.first['parts'][0]['text'] as String,
          contains('Flooded School Gate Hazard'),
        );
        expect(
          contents.last['parts'][0]['text'],
          'What if water reaches the staircase?',
        );
      },
    );

    test('rejects blank follow-up questions cleanly', () {
      final GeminiTriageService service = GeminiTriageService(
        apiKey: 'test-key',
      );
      expect(
        () => service.askFollowUp(
          result: sampleResult,
          input: const CrisisInput(text: 'Flooding'),
          history: const <FollowUpMessage>[],
          question: '   \n  ',
        ),
        throwsA(isA<GeminiTriageException>()),
      );
    });
  });

  group('TriageBloc step-by-step chat transitions', () {
    blocTest<TriageBloc, TriageState>(
      'emits sending state then appends assistant step-by-step reply on success',
      build: () {
        final _MockGeminiTriageService mockService = _MockGeminiTriageService();
        when(
          () => mockService.askFollowUp(
            result: any(named: 'result'),
            input: any(named: 'input'),
            history: any(named: 'history'),
            question: any(named: 'question'),
          ),
        ).thenAnswer((_) async => 'Step 1: Turn off main MCB cleanly.');
        return TriageBloc(
          triageService: mockService,
          resourceRepository: VerifiedResourceRepository(),
        )..add(TriageLoadedFromHistory(sampleResult));
      },
      act: (TriageBloc bloc) async {
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TriageChatMessageSent('How do I cut power safely?'));
      },
      expect: () => <dynamic>[
        isA<TriageLoaded>().having(
          (TriageLoaded s) => s.chatMessages,
          'initial',
          isEmpty,
        ),
        isA<TriageLoaded>()
            .having((TriageLoaded s) => s.isChatSending, 'sending', isTrue)
            .having((TriageLoaded s) => s.chatMessages.length, 'len', 1)
            .having(
              (TriageLoaded s) => s.chatMessages.first.isUser,
              'user msg',
              isTrue,
            ),
        isA<TriageLoaded>()
            .having((TriageLoaded s) => s.isChatSending, 'done', isFalse)
            .having((TriageLoaded s) => s.chatMessages.length, 'len', 2)
            .having(
              (TriageLoaded s) => s.chatMessages.last.text,
              'ai reply',
              contains('Step 1: Turn off main MCB cleanly.'),
            ),
      ],
    );

    blocTest<TriageBloc, TriageState>(
      'emits safe inline error fallback message when follow-up API fails',
      build: () {
        final _MockGeminiTriageService mockService = _MockGeminiTriageService();
        when(
          () => mockService.askFollowUp(
            result: any(named: 'result'),
            input: any(named: 'input'),
            history: any(named: 'history'),
            question: any(named: 'question'),
          ),
        ).thenThrow(const GeminiTriageException('Timeout'));
        return TriageBloc(
          triageService: mockService,
          resourceRepository: VerifiedResourceRepository(),
        )..add(TriageLoadedFromHistory(sampleResult));
      },
      act: (TriageBloc bloc) async {
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TriageChatMessageSent('Walk me through Step 1'));
      },
      expect: () => <dynamic>[
        isA<TriageLoaded>(),
        isA<TriageLoaded>().having(
          (TriageLoaded s) => s.isChatSending,
          'sending',
          isTrue,
        ),
        isA<TriageLoaded>()
            .having((TriageLoaded s) => s.isChatSending, 'done', isFalse)
            .having(
              (TriageLoaded s) => s.chatMessages.last.isError,
              'err',
              isTrue,
            )
            .having(
              (TriageLoaded s) => s.chatMessages.last.text,
              'fallback text',
              contains('112'),
            ),
      ],
    );
  });
}
