import 'package:equatable/equatable.dart';
import 'package:lifebridge_ai/features/triage/domain/models/crisis_input.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';

sealed class TriageEvent extends Equatable {
  const TriageEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class TriageSubmitted extends TriageEvent {
  const TriageSubmitted(this.input);
  final CrisisInput input;

  @override
  List<Object?> get props => <Object?>[input];
}

final class TriageClarificationSubmitted extends TriageEvent {
  const TriageClarificationSubmitted(this.clarificationText);
  final String clarificationText;

  @override
  List<Object?> get props => <Object?>[clarificationText];
}

final class TriageDoStepToggled extends TriageEvent {
  const TriageDoStepToggled(this.index);
  final int index;

  @override
  List<Object?> get props => <Object?>[index];
}

final class TriageAvoidStepToggled extends TriageEvent {
  const TriageAvoidStepToggled(this.index);
  final int index;

  @override
  List<Object?> get props => <Object?>[index];
}

final class TriageLoadedFromHistory extends TriageEvent {
  const TriageLoadedFromHistory(this.result);
  final TriageResult result;

  @override
  List<Object?> get props => <Object?>[result];
}

final class TriageRetried extends TriageEvent {
  const TriageRetried();
}

final class TriageReset extends TriageEvent {
  const TriageReset();
}
