import 'dart:convert';

import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

/// Thrown when Gemini output cannot be decoded into a valid triage object.
class TriageParseException implements Exception {
  const TriageParseException(this.message);
  final String message;

  @override
  String toString() => 'TriageParseException: $message';
}

/// Defensively parses structured Gemini JSON responses into [TriageResult].
class TriageParser {
  const TriageParser();

  /// Strips optional markdown code fences and parses a [TriageResult].
  TriageResult parse({
    required String rawResponse,
    required String languageCode,
    required bool hadImage,
    String? gpsCoordinates,
    String? incidentId,
    DateTime? timestamp,
  }) {
    final String cleaned = stripMarkdownFences(rawResponse);
    if (cleaned.isEmpty) {
      throw const TriageParseException('Empty response from Gemini.');
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(cleaned);
    } on FormatException catch (e) {
      throw TriageParseException('Invalid JSON structure: ${e.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const TriageParseException('Expected top-level JSON object.');
    }

    final List<String> visualObservations = hadImage
        ? _stringList(decoded['visual_observations'])
        : const <String>[];

    final List<ResourceCategory> categories =
        ((decoded['resource_categories'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<String>()
            .map(ResourceCategory.tryParse)
            .whereType<ResourceCategory>()
            .toList(growable: false);

    final List<ResourceCategory> normalizedCategories = categories.isEmpty
        ? const <ResourceCategory>[ResourceCategory.nationalEmergency]
        : categories;

    final List<String> doNow = _stringList(decoded['do_now_steps']);
    final List<String> avoid = _stringList(decoded['avoid_steps']);

    final DateTime now = timestamp ?? DateTime.now();
    final String id = incidentId ?? _generateIncidentId(now);

    return TriageResult(
      id: id,
      createdAt: now,
      crisisCategory: CrisisCategory.fromKey(
        decoded['crisis_category'] as String?,
      ),
      urgencyLevel: UrgencyLevel.fromKey(decoded['urgency_level'] as String?),
      urgencyReason: _nonEmpty(
        decoded['urgency_reason'],
        languageCode == 'hi'
            ? 'प्रारंभिक संकट संकेतों के आधार पर आकलन।'
            : 'Assessed from submitted crisis indicators.',
      ),
      title: _nonEmpty(
        decoded['title'],
        languageCode == 'hi' ? 'संकट मूल्यांकन' : 'Crisis Assessment',
      ),
      userReportedSummary: _nonEmpty(
        decoded['user_reported_summary'],
        languageCode == 'hi'
            ? 'उपयोगकर्ता द्वारा साझा किए गए विवरण का सारांश।'
            : 'Summary based on submitted user context.',
      ),
      visualObservations: visualObservations,
      extractedEntities: ExtractedEntities.fromJson(
        decoded['extracted_entities'] as Map<String, dynamic>?,
      ),
      doNowSteps: doNow.isEmpty
          ? <String>[
              languageCode == 'hi'
                  ? 'सुरक्षित स्थान पर जाएं और तुरंत 112 पर कॉल करें।'
                  : 'Move to a safe location and contact 112 immediately.',
            ]
          : doNow,
      avoidSteps: avoid.isEmpty
          ? <String>[
              languageCode == 'hi'
                  ? 'अपुष्ट अफवाहों पर भरोसा न करें और खतरनाक क्षेत्र में न जाएं।'
                  : 'Avoid entering unverified hazard zones alone.',
            ]
          : avoid,
      missingInfoPrompts: _stringList(
        decoded['missing_info_prompts'],
      ).take(3).toList(),
      resourceCategories: normalizedCategories,
      nearbyMapsQueries: _stringList(decoded['nearby_maps_queries']).isEmpty
          ? const <String>['nearest hospital', 'police station']
          : _stringList(decoded['nearby_maps_queries']).take(3).toList(),
      confidenceNote: _nonEmpty(
        decoded['confidence_note'],
        languageCode == 'hi'
            ? 'AI-सहायता प्राप्त आकलन; कृपया स्थानीय अधिकारियों से पुष्टि करें।'
            : 'AI-assisted assessment; please verify conditions with local responders.',
      ),
      languageCode: languageCode,
      gpsCoordinates: gpsCoordinates,
    );
  }

  /// Removes leading/trailing ```json or ``` fences when models include them.
  static String stripMarkdownFences(String raw) {
    String trimmed = raw.trim();
    if (trimmed.startsWith('```')) {
      final int firstNewline = trimmed.indexOf('\n');
      if (firstNewline != -1) {
        trimmed = trimmed.substring(firstNewline + 1);
      } else {
        trimmed = trimmed.replaceFirst(RegExp(r'^```[a-zA-Z]*'), '');
      }
      if (trimmed.endsWith('```')) {
        trimmed = trimmed.substring(0, trimmed.length - 3);
      }
    }
    return trimmed.trim();
  }

  static List<String> _stringList(dynamic value) {
    if (value is! List<dynamic>) return const <String>[];
    return value
        .whereType<String>()
        .map((String item) => item.trim())
        .where((String item) => item.isNotEmpty)
        .toList(growable: false);
  }

  static String _nonEmpty(dynamic value, String fallback) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return fallback;
  }

  static String _generateIncidentId(DateTime dt) {
    final String suffix = (dt.millisecondsSinceEpoch % 100000)
        .toString()
        .padLeft(5, '0');
    return 'LB-$suffix';
  }
}
