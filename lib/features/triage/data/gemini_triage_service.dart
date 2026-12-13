import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:lifebridge_ai/core/config/env_config.dart';
import 'package:lifebridge_ai/core/utils/input_sanitizer.dart';
import 'package:lifebridge_ai/features/triage/data/gemini_triage_schema.dart';
import 'package:lifebridge_ai/features/triage/data/triage_parser.dart';
import 'package:lifebridge_ai/features/triage/domain/models/crisis_input.dart';
import 'package:lifebridge_ai/features/triage/domain/models/follow_up_message.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

/// Exception thrown when Gemini triage configuration, network, or parsing fails.
class GeminiTriageException implements Exception {
  /// Creates a triage failure exception with a user-safe [message].
  const GeminiTriageException(this.message, {this.isMissingKey = false});

  /// Human-readable error explanation displayed in offline fallback mode.
  final String message;

  /// Whether the failure occurred because no Gemini API key or proxy was configured.
  final bool isMissingKey;

  @override
  String toString() => 'GeminiTriageException: $message';
}

/// Executes single-call multimodal Gemini triage returning structured JSON.
class GeminiTriageService {
  /// Creates a triage service with optional HTTP client, parser, and endpoint overrides.
  GeminiTriageService({
    http.Client? httpClient,
    TriageParser? parser,
    String? apiKey,
    String? modelName,
    String? proxyUrl,
  }) : _client = httpClient ?? http.Client(),
       _parser = parser ?? const TriageParser(),
       _apiKey = apiKey ?? EnvConfig.geminiApiKey,
       _modelName = modelName ?? EnvConfig.geminiModel,
       _proxyUrl = proxyUrl ?? EnvConfig.geminiProxyUrl;

  final http.Client _client;
  final TriageParser _parser;
  final String _apiKey;
  final String _modelName;
  final String _proxyUrl;

  static const Duration _timeout = Duration(seconds: 35);
  static final RegExp _safeModelPattern = RegExp(r'^[a-zA-Z0-9._-]+$');

  /// Sends a single multimodal crisis payload to Gemini and returns a parsed [TriageResult].
  ///
  /// Throws [GeminiTriageException] on missing/invalid credentials, insecure proxy URL,
  /// HTTP errors, timeouts, or malformed responses.
  Future<TriageResult> analyzeCrisis(CrisisInput input) async {
    final String rawText = await _postAndExtractText(_buildRequestBody(input));
    return _parser.parse(
      rawResponse: rawText,
      languageCode: input.languageCode,
      hadImage: input.hasImage,
      gpsCoordinates: input.formattedGps,
    );
  }

  /// Continues a multi-turn follow-up conversation strictly grounded in the
  /// active [result], [input], and prior [history] turns.
  Future<String> askFollowUp({
    required TriageResult result,
    required CrisisInput input,
    required List<FollowUpMessage> history,
    required String question,
  }) async {
    final String cleanQuestion = InputSanitizer.sanitizeText(
      question,
      maxLength: 600,
    );
    if (cleanQuestion.isEmpty) {
      throw const GeminiTriageException('Follow-up question cannot be empty.');
    }

    final Map<String, dynamic> payload = _buildFollowUpBody(
      result: result,
      input: input,
      history: history,
      question: cleanQuestion,
    );
    final String reply = (await _postAndExtractText(payload)).trim();
    if (reply.isEmpty) {
      throw const GeminiTriageException('Gemini returned an empty reply.');
    }
    return reply;
  }

  Future<String> _postAndExtractText(Map<String, dynamic> payload) async {
    final String trimmedProxy = _proxyUrl.trim();
    final bool hasProxy = trimmedProxy.isNotEmpty;
    if (!hasProxy && _apiKey.trim().isEmpty) {
      throw const GeminiTriageException(
        'Missing GEMINI_API_KEY. Pass --dart-define=GEMINI_API_KEY=...',
        isMissingKey: true,
      );
    }
    if (!hasProxy && !_safeModelPattern.hasMatch(_modelName.trim())) {
      throw const GeminiTriageException('Invalid Gemini model identifier.');
    }

    final Uri endpoint = hasProxy
        ? _validateProxyUri(trimmedProxy)
        : Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/${_modelName.trim()}:generateContent',
          );

    final Map<String, String> headers = <String, String>{
      'Content-Type': 'application/json',
      if (!hasProxy) 'x-goog-api-key': _apiKey,
    };

    final http.Response response;
    try {
      response = await _client
          .post(endpoint, headers: headers, body: jsonEncode(payload))
          .timeout(_timeout);
    } on TimeoutException {
      throw const GeminiTriageException(
        'Request timed out while contacting Gemini triage service.',
      );
    } catch (e) {
      throw GeminiTriageException('Network failure: $e');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw GeminiTriageException(
        'Gemini API error (${response.statusCode}): ${_extractErrorMessage(response.body)}',
      );
    }

    final Map<String, dynamic> envelope =
        jsonDecode(response.body) as Map<String, dynamic>;
    return _extractCandidateText(envelope);
  }

  Map<String, dynamic> _buildFollowUpBody({
    required TriageResult result,
    required CrisisInput input,
    required List<FollowUpMessage> history,
    required String question,
  }) {
    final String targetLanguage = result.languageCode == 'hi'
        ? 'Hindi (Devanagari script)'
        : 'English';
    final String helplinesSummary = result.verifiedResources
        .map((VerifiedResource r) => '${r.serviceNameEn} (${r.phoneNumber})')
        .join(', ');

    final StringBuffer contextSnapshot = StringBuffer()
      ..writeln('Target Output Language: $targetLanguage')
      ..writeln('Incident Headline: ${result.title}')
      ..writeln(
        'Category: ${result.crisisCategory.key} | Urgency: ${result.urgencyLevel.key}',
      )
      ..writeln('Location: ${result.extractedEntities.locationText}')
      ..writeln('People Affected: ${result.extractedEntities.peopleAffected}')
      ..writeln('User-Reported Summary: ${result.userReportedSummary}')
      ..writeln(
        'Unverified Visual Observations: ${result.visualObservations.isEmpty ? "None" : result.visualObservations.join("; ")}',
      )
      ..writeln('Do Now Steps: ${result.doNowSteps.join(" | ")}')
      ..writeln('Avoid Steps: ${result.avoidSteps.join(" | ")}')
      ..writeln(
        'Verified Helplines Available: ${helplinesSummary.isEmpty ? "112" : helplinesSummary}',
      );
    if (input.hasGps) {
      contextSnapshot.writeln('GPS: ${input.formattedGps}');
    }

    final List<Map<String, dynamic>> contents = <Map<String, dynamic>>[
      <String, dynamic>{
        'role': 'user',
        'parts': <Map<String, dynamic>>[
          <String, dynamic>{
            'text': 'INCIDENT CONTEXT SNAPSHOT:\n$contextSnapshot',
          },
        ],
      },
      <String, dynamic>{
        'role': 'model',
        'parts': <Map<String, dynamic>>[
          <String, dynamic>{
            'text':
                'Understood. I have the incident context and will provide calm, step-by-step safety guidance without fabricating contacts or diagnoses.',
          },
        ],
      },
    ];

    final List<FollowUpMessage> validHistory = history
        .where((FollowUpMessage m) => !m.isError)
        .toList(growable: false);
    final int start = validHistory.length > 10 ? validHistory.length - 10 : 0;
    for (int i = start; i < validHistory.length; i++) {
      final FollowUpMessage turn = validHistory[i];
      contents.add(<String, dynamic>{
        'role': turn.isUser ? 'user' : 'model',
        'parts': <Map<String, dynamic>>[
          <String, dynamic>{'text': turn.text},
        ],
      });
    }

    contents.add(<String, dynamic>{
      'role': 'user',
      'parts': <Map<String, dynamic>>[
        <String, dynamic>{'text': question},
      ],
    });

    return <String, dynamic>{
      'systemInstruction': <String, dynamic>{
        'parts': <Map<String, dynamic>>[
          <String, dynamic>{'text': GeminiTriageSchema.followUpSystemPrompt},
        ],
      },
      'contents': contents,
      'generationConfig': <String, dynamic>{
        'temperature': 0.3,
        'maxOutputTokens': 700,
      },
    };
  }

  Map<String, dynamic> _buildRequestBody(CrisisInput input) {
    final String targetLanguage = input.languageCode == 'hi'
        ? 'Hindi (Devanagari script)'
        : 'English';

    final String sanitizedText = InputSanitizer.sanitizeText(input.text);
    final StringBuffer userContext = StringBuffer()
      ..writeln('Target Output Language: $targetLanguage')
      ..writeln(
        'Input Text (may be English, Hindi, or Hinglish): ${sanitizedText.isEmpty ? "(No text entered; inspect attached media)" : sanitizedText}',
      );

    if (input.hasGps) {
      userContext.writeln('Attached GPS Coordinates: ${input.formattedGps}');
    }
    if (input.clarifications.isNotEmpty) {
      userContext.writeln('Additional Clarifications from User:');
      for (final String note in input.clarifications) {
        final String cleanNote = InputSanitizer.sanitizeText(
          note,
          maxLength: 500,
        );
        if (cleanNote.isNotEmpty) {
          userContext.writeln('- $cleanNote');
        }
      }
    }
    if (!input.hasImage) {
      userContext.writeln(
        'Note: No image was attached, so visual_observations MUST be an empty array [].',
      );
    }

    final List<Map<String, dynamic>> parts = <Map<String, dynamic>>[
      <String, dynamic>{'text': userContext.toString()},
    ];

    if (input.hasImage &&
        input.imageBytes!.lengthInBytes <= InputSanitizer.maxImageBytes) {
      parts.add(<String, dynamic>{
        'inlineData': <String, dynamic>{
          'mimeType': input.imageMimeType ?? 'image/jpeg',
          'data': base64Encode(input.imageBytes!),
        },
      });
    }

    if (input.hasAudio &&
        input.audioBytes!.lengthInBytes <= InputSanitizer.maxAudioBytes) {
      parts.add(<String, dynamic>{
        'inlineData': <String, dynamic>{
          'mimeType': input.audioMimeType ?? 'audio/mp4',
          'data': base64Encode(input.audioBytes!),
        },
      });
    }

    return <String, dynamic>{
      'systemInstruction': <String, dynamic>{
        'parts': <Map<String, dynamic>>[
          <String, dynamic>{'text': GeminiTriageSchema.systemPrompt},
        ],
      },
      'contents': <Map<String, dynamic>>[
        <String, dynamic>{'role': 'user', 'parts': parts},
      ],
      'generationConfig': <String, dynamic>{
        'temperature': 0.2,
        'maxOutputTokens': 1400,
        'responseMimeType': 'application/json',
        'responseSchema': GeminiTriageSchema.responseSchema,
      },
    };
  }

  String _extractCandidateText(Map<String, dynamic> envelope) {
    final List<dynamic>? candidates = envelope['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw const GeminiTriageException('Gemini returned no candidates.');
    }
    final Map<String, dynamic>? first =
        candidates.first as Map<String, dynamic>?;
    final Map<String, dynamic>? content =
        first?['content'] as Map<String, dynamic>?;
    final List<dynamic>? parts = content?['parts'] as List<dynamic>?;
    if (parts == null || parts.isEmpty) {
      throw const GeminiTriageException('Gemini candidate contained no parts.');
    }
    final StringBuffer buffer = StringBuffer();
    for (final dynamic part in parts) {
      if (part is Map<String, dynamic> && part['text'] is String) {
        buffer.write(part['text'] as String);
      }
    }
    return buffer.toString();
  }

  String _extractErrorMessage(String body) {
    try {
      final dynamic parsed = jsonDecode(body);
      if (parsed is Map<String, dynamic>) {
        final dynamic err = parsed['error'];
        if (err is Map<String, dynamic> && err['message'] is String) {
          return err['message'] as String;
        }
      }
    } catch (_) {
      // Fallback to raw body snippet below.
    }
    return body.length > 160 ? body.substring(0, 160) : body;
  }

  Uri _validateProxyUri(String rawUrl) {
    final Uri? uri = Uri.tryParse(rawUrl);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw const GeminiTriageException('Invalid Gemini proxy URL.');
    }
    final bool isLocalHttp =
        uri.scheme == 'http' &&
        (uri.host == 'localhost' || uri.host == '127.0.0.1');
    if (uri.scheme != 'https' && !isLocalHttp) {
      throw const GeminiTriageException(
        'Gemini proxy URL must use HTTPS outside localhost development.',
      );
    }
    return uri;
  }
}
