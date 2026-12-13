import 'dart:convert';

import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists analyzed incidents locally via `shared_preferences` with an
/// in-memory cache to avoid redundant JSON decoding on frequent updates.
class HistoryRepository {
  HistoryRepository({this.prefs});

  static const String _storageKey = 'lifebridge_incident_history_v1';
  static const int _maxEntries = 25;

  SharedPreferences? prefs;
  List<TriageResult>? _cache;

  Future<SharedPreferences> _getPrefs() async {
    return prefs ??= await SharedPreferences.getInstance();
  }

  Future<List<TriageResult>> loadHistory() async {
    if (_cache != null) return _cache!;
    final SharedPreferences resolvedPrefs = await _getPrefs();
    final String? raw = resolvedPrefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return _cache = const <TriageResult>[];
    }

    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return _cache = const <TriageResult>[];
      }
      return _cache = decoded
          .whereType<Map<String, dynamic>>()
          .map(TriageResult.fromPersistedJson)
          .toList(growable: false);
    } catch (_) {
      return _cache = const <TriageResult>[];
    }
  }

  Future<List<TriageResult>> saveIncident(TriageResult incident) async {
    final List<TriageResult> existing = await loadHistory();
    final List<TriageResult> updated = <TriageResult>[
      incident,
      ...existing.where((TriageResult item) => item.id != incident.id),
    ].take(_maxEntries).toList(growable: false);
    await _persist(updated);
    return updated;
  }

  Future<List<TriageResult>> deleteIncident(String id) async {
    final List<TriageResult> existing = await loadHistory();
    final List<TriageResult> updated = existing
        .where((TriageResult item) => item.id != id)
        .toList();
    await _persist(updated);
    return updated;
  }

  Future<void> clearAll() async {
    _cache = const <TriageResult>[];
    final SharedPreferences resolvedPrefs = await _getPrefs();
    await resolvedPrefs.remove(_storageKey);
  }

  Future<void> _persist(List<TriageResult> items) async {
    _cache = items;
    final SharedPreferences resolvedPrefs = await _getPrefs();
    final String encoded = jsonEncode(
      items.map((TriageResult e) => e.toJson()).toList(),
    );
    await resolvedPrefs.setString(_storageKey, encoded);
  }
}
