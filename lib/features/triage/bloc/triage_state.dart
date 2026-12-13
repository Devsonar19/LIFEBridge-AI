import 'package:equatable/equatable.dart';
import 'package:lifebridge_ai/features/triage/domain/models/crisis_input.dart';
import 'package:lifebridge_ai/features/triage/domain/models/follow_up_message.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

/// Base sealed state emitted by [TriageBloc].
sealed class TriageState extends Equatable {
  /// Creates a triage state.
  const TriageState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial state showing the multimodal crisis intake form.
final class TriageInitial extends TriageState {
  /// Creates the initial intake state.
  const TriageInitial();
}

/// Active analysis state reporting progressive pipeline progress.
final class TriageLoading extends TriageState {
  /// Creates a loading state at pipeline [stageIndex] for [input].
  const TriageLoading({required this.stageIndex, required this.input});

  /// Pipeline progress stage (`0` preparing, `1` AI triage, `2` helpline lookup).
  final int stageIndex;

  /// Snapshot of submitted multimodal crisis input.
  final CrisisInput input;

  @override
  List<Object?> get props => <Object?>[stageIndex, input];
}

/// Completed triage state holding structured guidance and verified helplines.
final class TriageLoaded extends TriageState {
  /// Creates a loaded dashboard state with [result] and [input].
  const TriageLoaded({
    required this.result,
    required this.input,
    this.isRefreshing = false,
    this.chatMessages = const <FollowUpMessage>[],
    this.isChatSending = false,
  });

  /// Structured AI triage result enriched with verified emergency contacts.
  final TriageResult result;

  /// Original or clarification-updated crisis input.
  final CrisisInput input;

  /// True while a follow-up clarification re-analysis is running inline.
  final bool isRefreshing;

  /// Incident-scoped step-by-step AI follow-up conversation turns.
  final List<FollowUpMessage> chatMessages;

  /// True while awaiting a reply in the step-by-step follow-up chat.
  final bool isChatSending;

  /// Returns an updated copy with modified fields.
  TriageLoaded copyWith({
    TriageResult? result,
    CrisisInput? input,
    bool? isRefreshing,
    List<FollowUpMessage>? chatMessages,
    bool? isChatSending,
  }) {
    return TriageLoaded(
      result: result ?? this.result,
      input: input ?? this.input,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      chatMessages: chatMessages ?? this.chatMessages,
      isChatSending: isChatSending ?? this.isChatSending,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    result,
    input,
    isRefreshing,
    chatMessages,
    isChatSending,
  ];
}

/// Safe failure state surfaced with static offline verified emergency contacts.
final class TriageError extends TriageState {
  /// Creates an error state with offline [fallbackResources].
  const TriageError({
    required this.message,
    required this.fallbackResources,
    this.lastInput,
  });

  /// Safe diagnostic message explaining why analysis could not complete.
  final String message;

  /// Guaranteed static emergency helplines (`112`, `108`, etc.).
  final List<VerifiedResource> fallbackResources;

  /// Previous input allowing immediate one-tap retry.
  final CrisisInput? lastInput;

  @override
  List<Object?> get props => <Object?>[message, fallbackResources, lastInput];
}
