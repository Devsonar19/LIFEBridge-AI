import 'package:equatable/equatable.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

enum CrisisCategory {
  flood('FLOOD'),
  medical('MEDICAL'),
  roadAccident('ROAD_ACCIDENT'),
  missingPerson('MISSING_PERSON'),
  foodShortage('FOOD_SHORTAGE'),
  fire('FIRE'),
  publicSafety('PUBLIC_SAFETY'),
  other('OTHER');

  const CrisisCategory(this.key);
  final String key;

  static CrisisCategory fromKey(String? raw) {
    final String normalized = (raw ?? '').trim().toUpperCase();
    for (final CrisisCategory item in CrisisCategory.values) {
      if (item.key == normalized) return item;
    }
    return CrisisCategory.other;
  }
}

enum UrgencyLevel {
  critical('CRITICAL'),
  high('HIGH'),
  moderate('MODERATE'),
  low('LOW');

  const UrgencyLevel(this.key);
  final String key;

  static UrgencyLevel fromKey(String? raw) {
    final String normalized = (raw ?? '').trim().toUpperCase();
    for (final UrgencyLevel item in UrgencyLevel.values) {
      if (item.key == normalized) return item;
    }
    return UrgencyLevel.moderate;
  }
}

class ExtractedEntities extends Equatable {
  const ExtractedEntities({
    required this.locationText,
    required this.peopleAffected,
    required this.primaryHazards,
  });

  final String locationText;
  final String peopleAffected;
  final List<String> primaryHazards;

  factory ExtractedEntities.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ExtractedEntities(
        locationText: 'Not specified',
        peopleAffected: 'Unknown',
        primaryHazards: <String>[],
      );
    }
    final List<dynamic> rawHazards =
        (json['primary_hazards'] as List<dynamic>?) ?? <dynamic>[];
    return ExtractedEntities(
      locationText: _nonEmpty(json['location_text'], 'Not specified'),
      peopleAffected: _nonEmpty(json['people_affected'], 'Unknown'),
      primaryHazards: rawHazards
          .whereType<String>()
          .map((String e) => e.trim())
          .where((String e) => e.isNotEmpty)
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'location_text': locationText,
        'people_affected': peopleAffected,
        'primary_hazards': primaryHazards,
      };

  static String _nonEmpty(dynamic value, String fallback) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return fallback;
  }

  @override
  List<Object?> get props =>
      <Object?>[locationText, peopleAffected, primaryHazards];
}

/// Complete structured triage output paired with verified resources.
class TriageResult extends Equatable {
  const TriageResult({
    required this.id,
    required this.createdAt,
    required this.crisisCategory,
    required this.urgencyLevel,
    required this.urgencyReason,
    required this.title,
    required this.userReportedSummary,
    required this.visualObservations,
    required this.extractedEntities,
    required this.doNowSteps,
    required this.avoidSteps,
    required this.missingInfoPrompts,
    required this.resourceCategories,
    required this.nearbyMapsQueries,
    required this.confidenceNote,
    required this.languageCode,
    this.verifiedResources = const <VerifiedResource>[],
    this.gpsCoordinates,
    this.checkedDoIndices = const <int>{},
    this.checkedAvoidIndices = const <int>{},
  });

  final String id;
  final DateTime createdAt;
  final CrisisCategory crisisCategory;
  final UrgencyLevel urgencyLevel;
  final String urgencyReason;
  final String title;
  final String userReportedSummary;
  final List<String> visualObservations;
  final ExtractedEntities extractedEntities;
  final List<String> doNowSteps;
  final List<String> avoidSteps;
  final List<String> missingInfoPrompts;
  final List<ResourceCategory> resourceCategories;
  final List<String> nearbyMapsQueries;
  final String confidenceNote;
  final String languageCode;
  final List<VerifiedResource> verifiedResources;
  final String? gpsCoordinates;
  final Set<int> checkedDoIndices;
  final Set<int> checkedAvoidIndices;

  bool get isCritical => urgencyLevel == UrgencyLevel.critical;

  TriageResult copyWith({
    String? id,
    DateTime? createdAt,
    CrisisCategory? crisisCategory,
    UrgencyLevel? urgencyLevel,
    String? urgencyReason,
    String? title,
    String? userReportedSummary,
    List<String>? visualObservations,
    ExtractedEntities? extractedEntities,
    List<String>? doNowSteps,
    List<String>? avoidSteps,
    List<String>? missingInfoPrompts,
    List<ResourceCategory>? resourceCategories,
    List<String>? nearbyMapsQueries,
    String? confidenceNote,
    String? languageCode,
    List<VerifiedResource>? verifiedResources,
    String? gpsCoordinates,
    Set<int>? checkedDoIndices,
    Set<int>? checkedAvoidIndices,
  }) {
    return TriageResult(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      crisisCategory: crisisCategory ?? this.crisisCategory,
      urgencyLevel: urgencyLevel ?? this.urgencyLevel,
      urgencyReason: urgencyReason ?? this.urgencyReason,
      title: title ?? this.title,
      userReportedSummary: userReportedSummary ?? this.userReportedSummary,
      visualObservations: visualObservations ?? this.visualObservations,
      extractedEntities: extractedEntities ?? this.extractedEntities,
      doNowSteps: doNowSteps ?? this.doNowSteps,
      avoidSteps: avoidSteps ?? this.avoidSteps,
      missingInfoPrompts: missingInfoPrompts ?? this.missingInfoPrompts,
      resourceCategories: resourceCategories ?? this.resourceCategories,
      nearbyMapsQueries: nearbyMapsQueries ?? this.nearbyMapsQueries,
      confidenceNote: confidenceNote ?? this.confidenceNote,
      languageCode: languageCode ?? this.languageCode,
      verifiedResources: verifiedResources ?? this.verifiedResources,
      gpsCoordinates: gpsCoordinates ?? this.gpsCoordinates,
      checkedDoIndices: checkedDoIndices ?? this.checkedDoIndices,
      checkedAvoidIndices: checkedAvoidIndices ?? this.checkedAvoidIndices,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'created_at': createdAt.toIso8601String(),
        'crisis_category': crisisCategory.key,
        'urgency_level': urgencyLevel.key,
        'urgency_reason': urgencyReason,
        'title': title,
        'user_reported_summary': userReportedSummary,
        'visual_observations': visualObservations,
        'extracted_entities': extractedEntities.toJson(),
        'do_now_steps': doNowSteps,
        'avoid_steps': avoidSteps,
        'missing_info_prompts': missingInfoPrompts,
        'resource_categories':
            resourceCategories.map((ResourceCategory e) => e.key).toList(),
        'nearby_maps_queries': nearbyMapsQueries,
        'confidence_note': confidenceNote,
        'language_code': languageCode,
        'verified_resources':
            verifiedResources.map((VerifiedResource e) => e.toJson()).toList(),
        if (gpsCoordinates != null) 'gps_coordinates': gpsCoordinates,
        'checked_do_indices': checkedDoIndices.toList(),
        'checked_avoid_indices': checkedAvoidIndices.toList(),
      };

  factory TriageResult.fromPersistedJson(Map<String, dynamic> json) {
    final List<ResourceCategory> categories =
        ((json['resource_categories'] as List<dynamic>?) ?? <dynamic>[])
            .whereType<String>()
            .map(ResourceCategory.tryParse)
            .whereType<ResourceCategory>()
            .toList(growable: false);

    return TriageResult(
      id: (json['id'] as String?) ?? 'LB-0000',
      createdAt: DateTime.tryParse((json['created_at'] as String?) ?? '') ??
          DateTime.now(),
      crisisCategory: CrisisCategory.fromKey(json['crisis_category'] as String?),
      urgencyLevel: UrgencyLevel.fromKey(json['urgency_level'] as String?),
      urgencyReason: (json['urgency_reason'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Crisis Incident',
      userReportedSummary: (json['user_reported_summary'] as String?) ?? '',
      visualObservations: _stringList(json['visual_observations']),
      extractedEntities: ExtractedEntities.fromJson(
        json['extracted_entities'] as Map<String, dynamic>?,
      ),
      doNowSteps: _stringList(json['do_now_steps']),
      avoidSteps: _stringList(json['avoid_steps']),
      missingInfoPrompts: _stringList(json['missing_info_prompts']),
      resourceCategories: categories.isEmpty
          ? const <ResourceCategory>[ResourceCategory.nationalEmergency]
          : categories,
      nearbyMapsQueries: _stringList(json['nearby_maps_queries']),
      confidenceNote: (json['confidence_note'] as String?) ?? '',
      languageCode: (json['language_code'] as String?) ?? 'en',
      verifiedResources:
          ((json['verified_resources'] as List<dynamic>?) ?? <dynamic>[])
              .whereType<Map<String, dynamic>>()
              .map(VerifiedResource.fromJson)
              .toList(growable: false),
      gpsCoordinates: json['gps_coordinates'] as String?,
      checkedDoIndices:
          ((json['checked_do_indices'] as List<dynamic>?) ?? <dynamic>[])
              .whereType<int>()
              .toSet(),
      checkedAvoidIndices:
          ((json['checked_avoid_indices'] as List<dynamic>?) ?? <dynamic>[])
              .whereType<int>()
              .toSet(),
    );
  }

  static List<String> _stringList(dynamic raw) {
    if (raw is! List<dynamic>) return const <String>[];
    return raw
        .whereType<String>()
        .map((String e) => e.trim())
        .where((String e) => e.isNotEmpty)
        .toList(growable: false);
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        createdAt,
        crisisCategory,
        urgencyLevel,
        urgencyReason,
        title,
        userReportedSummary,
        visualObservations,
        extractedEntities,
        doNowSteps,
        avoidSteps,
        missingInfoPrompts,
        resourceCategories,
        nearbyMapsQueries,
        confidenceNote,
        languageCode,
        verifiedResources,
        gpsCoordinates,
        checkedDoIndices,
        checkedAvoidIndices,
      ];
}
