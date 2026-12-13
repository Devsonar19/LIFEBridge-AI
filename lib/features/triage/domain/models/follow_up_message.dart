import 'package:equatable/equatable.dart';

/// Immutable turn in the incident-scoped step-by-step AI follow-up chat.
class FollowUpMessage extends Equatable {
  /// Creates a chat message turn belonging to either the user or AI guide.
  const FollowUpMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.isError = false,
  });

  /// Unique identifier for list keys and screen-reader ordering.
  final String id;

  /// True when authored by the user; false when authored by LIFEBridge AI.
  final bool isUser;

  /// Message body formatted for readable display.
  final String text;

  /// Local creation timestamp.
  final DateTime timestamp;

  /// True when representing a safe inline error fallback message.
  final bool isError;

  @override
  List<Object?> get props => <Object?>[id, isUser, text, timestamp, isError];
}
