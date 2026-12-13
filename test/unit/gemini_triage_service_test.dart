import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifebridge_ai/features/triage/data/gemini_triage_service.dart';
import 'package:lifebridge_ai/features/triage/domain/models/crisis_input.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';

void main() {
  group('GeminiTriageService', () {
    test(
      'sends multimodal payload with x-goog-api-key, responseSchema, and maxOutputTokens',
      () async {
        late http.Request capturedRequest;

        final MockClient mockClient = MockClient((http.Request request) async {
          capturedRequest = request;
          final String body = jsonEncode(<String, dynamic>{
            'candidates': <Map<String, dynamic>>[
              <String, dynamic>{
                'content': <String, dynamic>{
                  'parts': <Map<String, dynamic>>[
                    <String, dynamic>{
                      'text': jsonEncode(<String, dynamic>{
                        'crisis_category': 'FLOOD',
                        'urgency_level': 'CRITICAL',
                        'urgency_reason':
                            'Knee-deep water near electrical pole.',
                        'title': 'Flooded School Gate',
                        'user_reported_summary': 'Water outside gate.',
                        'visual_observations': <String>['Sagging power line'],
                        'extracted_entities': <String, dynamic>{
                          'location_text': 'School Gate',
                          'people_affected': 'Students',
                          'primary_hazards': <String>['Live wire'],
                        },
                        'do_now_steps': <String>['Stay indoors'],
                        'avoid_steps': <String>['Avoid metal poles'],
                        'missing_info_prompts': <String>['Water depth?'],
                        'resource_categories': <String>['NATIONAL_EMERGENCY'],
                        'nearby_maps_queries': <String>['nearest hospital'],
                        'confidence_note': 'Verify on site.',
                      }),
                    },
                  ],
                },
              },
            ],
          });
          return http.Response(body, 200);
        });

        final GeminiTriageService service = GeminiTriageService(
          httpClient: mockClient,
          apiKey: 'test-key-123',
          modelName: 'gemini-2.5-flash',
        );

        final TriageResult result = await service.analyzeCrisis(
          CrisisInput(
            text: 'Flooding\x00 near school',
            imageBytes: Uint8List.fromList(<int>[0xFF, 0xD8, 0xFF]),
            imageMimeType: 'image/jpeg',
            audioBytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
            audioMimeType: 'audio/wav',
            latitude: 25.5941,
            longitude: 85.1376,
          ),
        );

        expect(
          capturedRequest.url.toString(),
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent',
        );
        expect(capturedRequest.headers['x-goog-api-key'], 'test-key-123');

        final Map<String, dynamic> sentJson =
            jsonDecode(capturedRequest.body) as Map<String, dynamic>;
        expect(sentJson['generationConfig']['maxOutputTokens'], 1400);
        expect(
          sentJson['generationConfig']['responseMimeType'],
          'application/json',
        );

        final List<dynamic> parts =
            sentJson['contents'][0]['parts'] as List<dynamic>;
        expect(parts, hasLength(3));
        expect(result.urgencyLevel, UrgencyLevel.critical);
        expect(result.visualObservations, contains('Sagging power line'));
      },
    );

    test(
      'routes through proxyUrl without sending x-goog-api-key header',
      () async {
        late http.Request capturedRequest;

        final MockClient mockClient = MockClient((http.Request request) async {
          capturedRequest = request;
          return http.Response(
            jsonEncode(<String, dynamic>{
              'candidates': <Map<String, dynamic>>[
                <String, dynamic>{
                  'content': <String, dynamic>{
                    'parts': <Map<String, dynamic>>[
                      <String, dynamic>{
                        'text': jsonEncode(<String, dynamic>{
                          'crisis_category': 'MEDICAL',
                          'urgency_level': 'HIGH',
                          'title': 'Medical Emergency',
                          'user_reported_summary': 'Chest pain reported.',
                          'visual_observations': <String>[],
                          'resource_categories': <String>['MEDICAL_AMBULANCE'],
                        }),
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
          apiKey: '',
          proxyUrl: 'https://proxy.example.com/triage',
        );

        final TriageResult result = await service.analyzeCrisis(
          const CrisisInput(text: 'Medical help'),
        );

        expect(
          capturedRequest.url.toString(),
          'https://proxy.example.com/triage',
        );
        expect(capturedRequest.headers.containsKey('x-goog-api-key'), isFalse);
        expect(result.crisisCategory, CrisisCategory.medical);
      },
    );

    test(
      'throws GeminiTriageException when both apiKey and proxyUrl are empty',
      () async {
        final GeminiTriageService service = GeminiTriageService(
          httpClient: MockClient((_) async => http.Response('', 200)),
          apiKey: '',
          proxyUrl: '',
        );

        expect(
          () => service.analyzeCrisis(const CrisisInput(text: 'Help')),
          throwsA(
            isA<GeminiTriageException>().having(
              (GeminiTriageException e) => e.isMissingKey,
              'isMissingKey',
              isTrue,
            ),
          ),
        );
      },
    );

    test('throws GeminiTriageException on non-2xx API responses', () async {
      final GeminiTriageService service = GeminiTriageService(
        httpClient: MockClient(
          (_) async =>
              http.Response('{"error":{"message":"Quota exceeded"}}', 429),
        ),
        apiKey: 'test-key',
      );

      expect(
        () => service.analyzeCrisis(const CrisisInput(text: 'Help')),
        throwsA(isA<GeminiTriageException>()),
      );
    });
  });
}
