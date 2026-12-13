import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

/// Loads and maps audited Indian emergency helplines by enum key only.
class VerifiedResourceRepository {
  VerifiedResourceRepository({
    AssetBundle? bundle,
    this.assetPath = 'assets/data/verified_helplines_in.json',
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String assetPath;

  Map<String, VerifiedResource>? _cache;

  /// Loads and caches the static verified helpline registry.
  Future<void> ensureLoaded() async {
    if (_cache != null) return;
    final String rawJson = await _bundle.loadString(assetPath);
    loadFromJsonString(rawJson);
  }

  /// Hydrates the repository from a raw JSON string (useful for unit testing).
  void loadFromJsonString(String rawJson) {
    final Map<String, dynamic> decoded =
        jsonDecode(rawJson) as Map<String, dynamic>;
    final List<dynamic> items =
        (decoded['resources'] as List<dynamic>?) ?? <dynamic>[];
    final Map<String, VerifiedResource> map = <String, VerifiedResource>{};
    for (final dynamic item in items) {
      if (item is Map<String, dynamic>) {
        final VerifiedResource resource = VerifiedResource.fromJson(item);
        map[resource.id] = resource;
      }
    }
    _cache = map;
  }

  /// Resolves AI-returned enum categories to verified resources.
  /// Always includes `NATIONAL_EMERGENCY` (`112`) as a guaranteed fallback.
  Future<List<VerifiedResource>> resolveResources(
    List<ResourceCategory> categories,
  ) async {
    await ensureLoaded();
    return resolveResourcesSync(categories);
  }

  /// Synchronous lookup after [ensureLoaded] or [loadFromJsonString].
  List<VerifiedResource> resolveResourcesSync(
    List<ResourceCategory> categories,
  ) {
    final Map<String, VerifiedResource> registry =
        _cache ?? const <String, VerifiedResource>{};

    final List<VerifiedResource> resolved = <VerifiedResource>[];
    final Set<String> seenIds = <String>{};

    for (final ResourceCategory category in categories) {
      final VerifiedResource? match = registry[category.key];
      if (match != null && seenIds.add(match.id)) {
        resolved.add(match);
      }
    }

    if (!seenIds.contains(ResourceCategory.nationalEmergency.key)) {
      final VerifiedResource? sos =
          registry[ResourceCategory.nationalEmergency.key];
      if (sos != null) {
        resolved.insert(0, sos);
      }
    }

    if (resolved.isEmpty) {
      return const <VerifiedResource>[_fallback112, _fallback108];
    }
    return List<VerifiedResource>.unmodifiable(resolved);
  }

  /// Safe offline fallback helplines when network or AI fails.
  Future<List<VerifiedResource>> getOfflineEmergencyDefaults() async {
    try {
      await ensureLoaded();
      return resolveResourcesSync(const <ResourceCategory>[
        ResourceCategory.nationalEmergency,
        ResourceCategory.medicalAmbulance,
        ResourceCategory.disasterManagement,
        ResourceCategory.police,
      ]);
    } catch (_) {
      return const <VerifiedResource>[_fallback112, _fallback108];
    }
  }

  static const VerifiedResource _fallback112 = VerifiedResource(
    id: 'NATIONAL_EMERGENCY',
    serviceNameEn: 'National Emergency Response (ERSS)',
    serviceNameHi: 'राष्ट्रीय आपातकालीन सेवा (ERSS)',
    phoneNumber: '112',
    categoryEn: 'Police / Fire / Medical',
    categoryHi: 'पुलिस / अग्निशमन / चिकित्सा',
    descriptionEn: '24x7 pan-India unified emergency helpline.',
    descriptionHi: '24x7 अखिल भारतीय एकीकृत आपातकालीन हेल्पलाइन।',
    isPrimarySos: true,
  );

  static const VerifiedResource _fallback108 = VerifiedResource(
    id: 'MEDICAL_AMBULANCE',
    serviceNameEn: 'Emergency Ambulance Service',
    serviceNameHi: 'आपातकालीन एम्बुलेंस सेवा',
    phoneNumber: '108',
    categoryEn: 'Medical Emergency',
    categoryHi: 'चिकित्सा आपातकाल',
    descriptionEn: 'Toll-free emergency ambulance service.',
    descriptionHi: 'निःशुल्क आपातकालीन एम्बुलेंस सेवा।',
    isPrimarySos: false,
  );
}
