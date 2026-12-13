import 'package:equatable/equatable.dart';
import 'package:lifebridge_ai/features/triage/domain/models/crisis_input.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';

/// Base sealed event for [TriageBloc] workflow transitions.
sealed class TriageEvent extends Equatable {
  /// Creates a triage event.
  const TriageEvent();

  @override
  List<Object?> get props => <Object?>[];
}

/// Dispatched when the user submits multimodal crisis intake data.
final class TriageSubmitted extends TriageEvent {
  /// Creates a submission event with [input].
  const TriageSubmitted(this.input);

  /// Captured crisis text, image, audio, GPS, and locale.
  final CrisisInput input;

  @override
  List<Object?> get props => <Object?>[input];
}

/// Dispatched when the user supplies missing context via a clarifier chip.
final class TriageClarificationSubmitted extends TriageEvent {
  /// Creates a clarification refinement event with [clarificationText].
  const TriageClarificationSubmitted(this.clarificationText);

  /// Additional context appended to the active crisis input.
  final String clarificationText;

  @override
  List<Object?> get props => <Object?>[clarificationText];
}

/// Toggles completion state of a "Do Immediately" action item at [index].
final class TriageDoStepToggled extends TriageEvent {
  /// Creates a toggle event for a "Do Immediately" item at [index].
  const TriageDoStepToggled(this.index);

  /// Zero-based index inside `TriageResult.doNowSteps`.
  final int index;

  @override
  List<Object?> get props => <Object?>[index];
}

/// Toggles acknowledgment state of an "Avoid" hazard warning at [index].
final class TriageAvoidStepToggled extends TriageEvent {
  /// Creates a toggle event for an "Avoid" warning at [index].
  const TriageAvoidStepToggled(this.index);

  /// Zero-based index inside `TriageResult.avoidSteps`.
  final int index;

  @override
  List<Object?> get props => <Object?>[index];
}

/// Restores a previously analyzed [result] selected from local history.
final class TriageLoadedFromHistory extends TriageEvent {
  /// Creates an event to display a saved historical incident [result].
  const TriageLoadedFromHistory(this.result);

  /// Previously persisted triage result.
  final TriageResult result;

  @override
  List<Object?> get props => <Object?>[result];
}

/// Retries the last failed multimodal triage request.
final class TriageRetried extends TriageEvent {
  /// Creates a retry event.
  const TriageRetried();
}

/// Resets the dashboard back to the multimodal intake screen.
final class TriageReset extends TriageEvent {
  /// Creates a reset event.
  const TriageReset();
}

/// Dispatched when the user sends a step-by-step follow-up question in chat.
final class TriageChatMessageSent extends TriageEvent {
  /// Creates a chat turn event with [message] and optional active [localeCode].
  const TriageChatMessageSent(this.message, {this.localeCode});

  /// User's follow-up question grounded in the current incident.
  final String message;

  /// Optional active UI locale (`en` or `hi`) for response language alignment.
  final String? localeCode;

  @override
  List<Object?> get props => <Object?>[message, localeCode];
}
