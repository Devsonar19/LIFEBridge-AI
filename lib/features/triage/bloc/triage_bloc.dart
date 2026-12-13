import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_event.dart';
import 'package:lifebridge_ai/features/triage/bloc/triage_state.dart';
import 'package:lifebridge_ai/features/triage/data/gemini_triage_service.dart';
import 'package:lifebridge_ai/features/triage/data/verified_resource_repository.dart';
import 'package:lifebridge_ai/features/triage/domain/models/crisis_input.dart';
import 'package:lifebridge_ai/features/triage/domain/models/follow_up_message.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';

/// Orchestrates multimodal crisis triage, clarifier loops, and safe fallbacks.
class TriageBloc extends Bloc<TriageEvent, TriageState> {
  TriageBloc({
    required this.triageService,
    required this.resourceRepository,
    this.onResultReady,
  }) : super(const TriageInitial()) {
    on<TriageSubmitted>(_onSubmitted);
    on<TriageClarificationSubmitted>(_onClarificationSubmitted);
    on<TriageDoStepToggled>(_onDoStepToggled);
    on<TriageAvoidStepToggled>(_onAvoidStepToggled);
    on<TriageLoadedFromHistory>(_onLoadedFromHistory);
    on<TriageRetried>(_onRetried);
    on<TriageReset>(_onReset);
    on<TriageChatMessageSent>(_onChatMessageSent);
  }

  final GeminiTriageService triageService;
  final VerifiedResourceRepository resourceRepository;
  final void Function(TriageResult result)? onResultReady;

  CrisisInput? _lastInput;

  Future<void> _onSubmitted(
    TriageSubmitted event,
    Emitter<TriageState> emit,
  ) async {
    _lastInput = event.input;
    await _runTriage(event.input, emit);
  }

  Future<void> _onClarificationSubmitted(
    TriageClarificationSubmitted event,
    Emitter<TriageState> emit,
  ) async {
    final TriageState current = state;
    if (current is! TriageLoaded) return;
    final String trimmed = event.clarificationText.trim();
    if (trimmed.isEmpty) return;

    final CrisisInput updatedInput = current.input.copyWith(
      clarifications: <String>[...current.input.clarifications, trimmed],
    );
    _lastInput = updatedInput;

    emit(current.copyWith(isRefreshing: true));
    await _runTriage(updatedInput, emit);
  }

  Future<void> _onRetried(
    TriageRetried event,
    Emitter<TriageState> emit,
  ) async {
    final CrisisInput? input = _lastInput;
    if (input == null) {
      emit(const TriageInitial());
      return;
    }
    await _runTriage(input, emit);
  }

  Future<void> _runTriage(CrisisInput input, Emitter<TriageState> emit) async {
    emit(TriageLoading(stageIndex: 0, input: input));
    emit(TriageLoading(stageIndex: 1, input: input));

    try {
      final TriageResult parsed = await triageService.analyzeCrisis(input);
      emit(TriageLoading(stageIndex: 2, input: input));
      final List<VerifiedResource> verified = await resourceRepository
          .resolveResources(parsed.resourceCategories);

      final TriageResult complete = parsed.copyWith(
        verifiedResources: verified,
        gpsCoordinates: input.formattedGps,
      );
      onResultReady?.call(complete);
      emit(TriageLoaded(result: complete, input: input));
    } catch (e) {
      final List<VerifiedResource> defaults = await resourceRepository
          .getOfflineEmergencyDefaults();
      emit(
        TriageError(
          message: e.toString(),
          fallbackResources: defaults,
          lastInput: input,
        ),
      );
    }
  }

  void _onDoStepToggled(TriageDoStepToggled event, Emitter<TriageState> emit) {
    final TriageState current = state;
    if (current is! TriageLoaded) return;
    final Set<int> updated = Set<int>.from(current.result.checkedDoIndices);
    if (!updated.add(event.index)) {
      updated.remove(event.index);
    }
    final TriageResult updatedResult = current.result.copyWith(
      checkedDoIndices: updated,
    );
    onResultReady?.call(updatedResult);
    emit(current.copyWith(result: updatedResult));
  }

  void _onAvoidStepToggled(
    TriageAvoidStepToggled event,
    Emitter<TriageState> emit,
  ) {
    final TriageState current = state;
    if (current is! TriageLoaded) return;
    final Set<int> updated = Set<int>.from(current.result.checkedAvoidIndices);
    if (!updated.add(event.index)) {
      updated.remove(event.index);
    }
    final TriageResult updatedResult = current.result.copyWith(
      checkedAvoidIndices: updated,
    );
    onResultReady?.call(updatedResult);
    emit(current.copyWith(result: updatedResult));
  }

  void _onLoadedFromHistory(
    TriageLoadedFromHistory event,
    Emitter<TriageState> emit,
  ) {
    final CrisisInput syntheticInput = CrisisInput(
      text: event.result.userReportedSummary,
      languageCode: event.result.languageCode,
    );
    _lastInput = syntheticInput;
    emit(TriageLoaded(result: event.result, input: syntheticInput));
  }

  void _onReset(TriageReset event, Emitter<TriageState> emit) {
    _lastInput = null;
    emit(const TriageInitial());
  }

  Future<void> _onChatMessageSent(
    TriageChatMessageSent event,
    Emitter<TriageState> emit,
  ) async {
    final TriageState current = state;
    if (current is! TriageLoaded || current.isChatSending) return;

    final String trimmed = event.message.trim();
    if (trimmed.isEmpty) return;

    final DateTime now = DateTime.now();
    final FollowUpMessage userMsg = FollowUpMessage(
      id: 'u-${now.microsecondsSinceEpoch}',
      isUser: true,
      text: trimmed,
      timestamp: now,
    );
    final List<FollowUpMessage> priorHistory = current.chatMessages;
    final List<FollowUpMessage> withUser = <FollowUpMessage>[
      ...priorHistory,
      userMsg,
    ];

    emit(current.copyWith(chatMessages: withUser, isChatSending: true));

    final String effectiveLocale =
        event.localeCode ?? current.result.languageCode;
    final TriageResult contextResult =
        effectiveLocale == current.result.languageCode
        ? current.result
        : current.result.copyWith(languageCode: effectiveLocale);

    try {
      final String reply = await triageService.askFollowUp(
        result: contextResult,
        input: current.input,
        history: priorHistory,
        question: trimmed,
      );
      if (state is! TriageLoaded) return;
      final TriageLoaded latest = state as TriageLoaded;
      final DateTime replyTime = DateTime.now();
      emit(
        latest.copyWith(
          isChatSending: false,
          chatMessages: <FollowUpMessage>[
            ...latest.chatMessages,
            FollowUpMessage(
              id: 'a-${replyTime.microsecondsSinceEpoch}',
              isUser: false,
              text: reply,
              timestamp: replyTime,
            ),
          ],
        ),
      );
    } catch (_) {
      if (state is! TriageLoaded) return;
      final TriageLoaded latest = state as TriageLoaded;
      final AppStrings strings = AppStrings.ofLocale(effectiveLocale);
      final DateTime errTime = DateTime.now();
      emit(
        latest.copyWith(
          isChatSending: false,
          chatMessages: <FollowUpMessage>[
            ...latest.chatMessages,
            FollowUpMessage(
              id: 'e-${errTime.microsecondsSinceEpoch}',
              isUser: false,
              text: strings.chatErrorFallback,
              timestamp: errTime,
              isError: true,
            ),
          ],
        ),
      );
    }
  }
}
