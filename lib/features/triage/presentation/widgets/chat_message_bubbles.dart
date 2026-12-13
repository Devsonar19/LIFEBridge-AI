import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/animated_press_scale.dart';
import 'package:lifebridge_ai/features/triage/domain/models/follow_up_message.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Suggested starter prompts shown before the user sends their first follow-up question.
class ChatEmptyPrompts extends StatelessWidget {
  /// Creates quick starter chips backed by [strings].
  const ChatEmptyPrompts({
    super.key,
    required this.strings,
    required this.onSelectPrompt,
  });

  /// Active localized UI strings providing quick prompts.
  final AppStrings strings;

  /// Callback invoked with the tapped preset question.
  final void Function(String prompt) onSelectPrompt;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          strings.chatEmptyHint,
          style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: strings.chatQuickPrompts.map((String prompt) {
            return AnimatedPressScale(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: ActionChip(
                  onPressed: () => onSelectPrompt(prompt),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  backgroundColor: colors.glassFillElevated,
                  side: BorderSide(
                    color: colors.outline.withValues(alpha: 0.55),
                  ),
                  avatar: Icon(
                    LucideIcons.sparkles,
                    size: 15,
                    color: colors.primaryAccent,
                  ),
                  label: Text(
                    prompt,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// High-contrast selectable bubble rendering a user question or AI response turn.
class ChatMessageBubble extends StatelessWidget {
  /// Creates a bubble for [message], announcing [isLiveRegion] updates.
  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.isLiveRegion,
  });

  /// Turn data rendered inside the bubble.
  final FollowUpMessage message;

  /// True for the latest AI reply so screen readers announce incoming steps.
  final bool isLiveRegion;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Color bg = message.isError
        ? colors.criticalContainer
        : (message.isUser ? colors.primaryContainer : colors.glassFillElevated);
    final Color fg = message.isError
        ? colors.onCriticalContainer
        : (message.isUser ? colors.onPrimaryContainer : colors.textPrimary);
    final Color border = message.isError
        ? colors.critical.withValues(alpha: 0.45)
        : (message.isUser
              ? colors.primaryAccent.withValues(alpha: 0.35)
              : colors.glassBorder);

    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Semantics(
          liveRegion: isLiveRegion,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: SelectableText(
              message.text,
              style: textTheme.bodyMedium?.copyWith(color: fg, height: 1.48),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reduced-motion-aware status indicator while Gemini generates a step-by-step reply.
class ChatThinkingBubble extends StatelessWidget {
  /// Creates an inline loading bubble inside the chat stream.
  const ChatThinkingBubble({
    super.key,
    required this.strings,
    required this.reduceMotion,
  });

  /// Active localized UI strings.
  final AppStrings strings;

  /// Uses a static icon instead of spinning indicator when animations are disabled.
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: colors.glassFillElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.glassBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (reduceMotion)
                Icon(
                  LucideIcons.hourglass,
                  size: 16,
                  color: colors.primaryAccent,
                )
              else
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.primaryAccent,
                  ),
                ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  strings.chatThinking,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
