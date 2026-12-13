import 'package:equatable/equatable.dart';
import 'package:lifebridge_ai/features/triage/domain/models/crisis_input.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

sealed class TriageState extends Equatable {
  const TriageState();

  @override
  List<Object?> get props => <Object?>[];
}

final class TriageInitial extends TriageState {
  const TriageInitial();
}

final class TriageLoading extends TriageState {
  const TriageLoading({
    required this.stageIndex,
    required this.input,
  });

  final int stageIndex;
  final CrisisInput input;

  @override
  List<Object?> get props => <Object?>[stageIndex, input];
}

final class TriageLoaded extends TriageState {
  const TriageLoaded({
    required this.result,
    required this.input,
    this.isRefreshing = false,
  });

  final TriageResult result;
  final CrisisInput input;
  final bool isRefreshing;

  TriageLoaded copyWith({
    TriageResult? result,
    CrisisInput? input,
    bool? isRefreshing,
  }) {
    return TriageLoaded(
      result: result ?? this.result,
      input: input ?? this.input,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => <Object?>[result, input, isRefreshing];
}

final class TriageError extends TriageState {
  const TriageError({
    required this.message,
    required this.fallbackResources,
    this.lastInput,
  });

  final String message;
  final List<VerifiedResource> fallbackResources;
  final CrisisInput? lastInput;

  @override
  List<Object?> get props => <Object?>[message, fallbackResources, lastInput];
}
