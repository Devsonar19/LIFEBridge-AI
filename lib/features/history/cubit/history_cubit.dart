import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifebridge_ai/features/history/data/history_repository.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';

/// Immutable state holding locally saved triage incidents.
class HistoryState extends Equatable {
  /// Creates a history state with optional [items] and [isLoaded] status.
  const HistoryState({
    this.items = const <TriageResult>[],
    this.isLoaded = false,
  });

  /// Cached or persisted incident triage results, newest first.
  final List<TriageResult> items;

  /// Whether initial load from persistent storage has completed.
  final bool isLoaded;

  @override
  List<Object?> get props => <Object?>[items, isLoaded];
}

/// Manages persistent local crisis incident history for zero-account review.
class HistoryCubit extends Cubit<HistoryState> {
  /// Creates a history cubit backed by [repository].
  HistoryCubit({required this.repository}) : super(const HistoryState());

  /// Persistent storage repository for incident history.
  final HistoryRepository repository;

  /// Loads persisted incidents from local storage.
  Future<void> loadHistory() async {
    final List<TriageResult> items = await repository.loadHistory();
    emit(HistoryState(items: items, isLoaded: true));
  }

  /// Prepends or updates [incident] in local history storage.
  Future<void> saveIncident(TriageResult incident) async {
    final List<TriageResult> updated = await repository.saveIncident(incident);
    emit(HistoryState(items: updated, isLoaded: true));
  }

  /// Removes a single incident matching [id] from local history.
  Future<void> deleteIncident(String id) async {
    final List<TriageResult> updated = await repository.deleteIncident(id);
    emit(HistoryState(items: updated, isLoaded: true));
  }

  /// Clears all locally persisted incidents.
  Future<void> clearAll() async {
    await repository.clearAll();
    emit(const HistoryState(items: <TriageResult>[], isLoaded: true));
  }
}
