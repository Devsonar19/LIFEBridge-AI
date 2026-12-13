import 'package:equatable/equatable.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

/// Supported emergency domain categories classified by AI triage.
enum CrisisCategory {
  /// Flooding, waterlogging, or storm inundation.
  flood('FLOOD'),

  /// Acute medical injury or illness.
  medical('MEDICAL'),

  /// Vehicle collision or highway incident.
  roadAccident('ROAD_ACCIDENT'),

  /// Missing child or vulnerable person alert.
  missingPerson('MISSING_PERSON'),

  /// Acute food, water, or shelter supply shortage.
  foodShortage('FOOD_SHORTAGE'),

  /// Structural, electrical, or wildfire emergency.
  fire('FIRE'),

  /// Personal safety threat, harassment, or civil hazard.
  publicSafety('PUBLIC_SAFETY'),

  /// Unclassified or multi-factor emergency.
  other('OTHER');

  /// Associates a category with its schema [key].
  const CrisisCategory(this.key);

  /// Uppercase JSON wire token defined in the Gemini response schema.
  final String key;

  /// Resolves [raw] into a [CrisisCategory], falling back to [CrisisCategory.other].
  static CrisisCategory fromKey(String? raw) {
    final String normalized = (raw ?? '').trim().toUpperCase();
    for (final CrisisCategory item in CrisisCategory.values) {
      if (item.key == normalized) return item;
    }
    return CrisisCategory.other;
  }
}

/// Severity tiers driving SOS escalation and dashboard triage hierarchy.
enum UrgencyLevel {
  /// Immediate life-threatening danger requiring urgent `112` contact.
  critical('CRITICAL'),

  /// Serious time-sensitive risk needing rapid response.
  high('HIGH'),

  /// Non-immediate hazard requiring structured precaution and verification.
  moderate('MODERATE'),

  /// Informational or low-severity situation.
  low('LOW');

  /// Associates an urgency tier with its schema [key].
  const UrgencyLevel(this.key);

  /// Uppercase JSON wire token defined in the Gemini response schema.
  final String key;

  /// Resolves [raw] into an [UrgencyLevel], defaulting to [UrgencyLevel.moderate].
  static UrgencyLevel fromKey(String? raw) {
    final String normalized = (raw ?? '').trim().toUpperCase();
    for (final UrgencyLevel item in UrgencyLevel.values) {
      if (item.key == normalized) return item;
    }
    return UrgencyLevel.moderate;
  }
}

/// Key contextual facts extracted cleanly from crisis inputs.
class ExtractedEntities extends Equatable {
  /// Creates extracted incident entities.
  const ExtractedEntities({
    required this.locationText,
    required this.peopleAffected,
    required this.primaryHazards,
  });

  /// Extracted street, school, highway, or landmark description.
  final String locationText;

  /// Estimated affected population or vulnerable group.
  final String peopleAffected;

  /// Primary environmental or physical hazards identified.
  final List<String> primaryHazards;

  /// Parses [json] defensively with safe non-empty fallback strings.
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

  /// Serializes these entities into a JSON map.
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
  List<Object?> get props => <Object?>[
    locationText,
    peopleAffected,
    primaryHazards,
  ];
}

/// Complete structured triage output paired with verified resources.
class TriageResult extends Equatable {
  /// Creates an immutable structured triage result.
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

  /// Short unique incident identifier (e.g. `LB-4821`).
  final String id;

  /// Creation timestamp in local device time.
  final DateTime createdAt;

  /// Classified incident domain.
  final CrisisCategory crisisCategory;

  /// Assigned severity level (`CRITICAL`, `HIGH`, `MODERATE`, `LOW`).
  final UrgencyLevel urgencyLevel;

  /// Brief factual rationale behind [urgencyLevel].
  final String urgencyReason;

  /// Concise incident headline in the selected output language.
  final String title;

  /// Grounded summary of details directly stated or recorded by the user.
  final String userReportedSummary;

  /// Direct detections seen in uploaded media (unverified; empty if no image).
  final List<String> visualObservations;

  /// Structured location, affected people, and hazard tags.
  final ExtractedEntities extractedEntities;

  /// Immediate safety checklist actions (`Do Immediately`).
  final List<String> doNowSteps;

  /// Hazard warnings (`Avoid`) tailored to detected risks.
  final List<String> avoidSteps;

  /// Up to three clarifying follow-up prompts for missing triage context.
  final List<String> missingInfoPrompts;

  /// Static enum keys resolved against [VerifiedResourceRepository].
  final List<ResourceCategory> resourceCategories;

  /// Safe Google Maps search queries (never invented street addresses).
  final List<String> nearbyMapsQueries;

  /// Caveat regarding ambiguous or low-clarity visual/audio signals.
  final String confidenceNote;

  /// Output language code (`en` or `hi`).
  final String languageCode;

  /// Audited static Indian helplines mapped strictly from [resourceCategories].
  final List<VerifiedResource> verifiedResources;

  /// Formatted GPS coordinate string when captured during intake.
  final String? gpsCoordinates;

  /// Indices of checked items in [doNowSteps].
  final Set<int> checkedDoIndices;

  /// Indices of acknowledged items in [avoidSteps].
  final Set<int> checkedAvoidIndices;

  /// Returns `true` when [urgencyLevel] is [UrgencyLevel.critical].
  bool get isCritical => urgencyLevel == UrgencyLevel.critical;

  /// Returns a copy with updated fields such as checklist toggles or resources.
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
    'resource_categories': resourceCategories
        .map((ResourceCategory e) => e.key)
        .toList(),
    'nearby_maps_queries': nearbyMapsQueries,
    'confidence_note': confidenceNote,
    'language_code': languageCode,
    'verified_resources': verifiedResources
        .map((VerifiedResource e) => e.toJson())
        .toList(),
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
      createdAt:
          DateTime.tryParse((json['created_at'] as String?) ?? '') ??
          DateTime.now(),
      crisisCategory: CrisisCategory.fromKey(
        json['crisis_category'] as String?,
      ),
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
