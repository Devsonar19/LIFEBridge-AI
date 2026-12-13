import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifebridge_ai/features/history/data/history_repository.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';

class HistoryState extends Equatable {
  const HistoryState({
    this.items = const <TriageResult>[],
    this.isLoaded = false,
  });

  final List<TriageResult> items;
  final bool isLoaded;

  @override
  List<Object?> get props => <Object?>[items, isLoaded];
}

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit({required this.repository}) : super(const HistoryState());

  final HistoryRepository repository;

  Future<void> loadHistory() async {
    final List<TriageResult> items = await repository.loadHistory();
    emit(HistoryState(items: items, isLoaded: true));
  }

  Future<void> saveIncident(TriageResult incident) async {
    final List<TriageResult> updated = await repository.saveIncident(incident);
    emit(HistoryState(items: updated, isLoaded: true));
  }

  Future<void> deleteIncident(String id) async {
    final List<TriageResult> updated = await repository.deleteIncident(id);
    emit(HistoryState(items: updated, isLoaded: true));
  }

  Future<void> clearAll() async {
    await repository.clearAll();
    emit(const HistoryState(items: <TriageResult>[], isLoaded: true));
  }
}
