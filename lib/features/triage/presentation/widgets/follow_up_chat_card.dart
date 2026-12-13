import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/animated_press_scale.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/features/triage/domain/models/follow_up_message.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lifebridge_ai/features/triage/presentation/widgets/chat_message_bubbles.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Context-aware step-by-step AI follow-up chat panel grounded in the active incident.
class FollowUpChatCard extends StatefulWidget {
  /// Creates an interactive step-by-step AI guide bound to [result].
  const FollowUpChatCard({
    super.key,
    required this.result,
    required this.messages,
    required this.isSending,
    required this.strings,
    required this.onSendMessage,
  });

  /// Active triage result providing grounded incident context.
  final TriageResult result;

  /// Chronological conversation history for the current incident.
  final List<FollowUpMessage> messages;

  /// True while awaiting an AI reply to the latest question.
  final bool isSending;

  /// Active localized UI strings.
  final AppStrings strings;

  /// Callback invoked when the user submits a follow-up question.
  final void Function(String message) onSendMessage;

  @override
  State<FollowUpChatCard> createState() => _FollowUpChatCardState();
}

class _FollowUpChatCardState extends State<FollowUpChatCard> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant FollowUpChatCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.messages.length != oldWidget.messages.length ||
        widget.isSending != oldWidget.isSending) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _submitText([String? preset]) {
    if (widget.isSending) return;
    final String text = (preset ?? _controller.text).trim();
    if (text.isEmpty) return;
    widget.onSendMessage(text);
    if (preset == null) {
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    return GlassCard(
      enableBlur: false,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _ChatHeader(strings: widget.strings),
          const SizedBox(height: 8),
          _ChatContextNotice(
            incidentTitle: widget.result.title,
            strings: widget.strings,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: widget.messages.isEmpty
                ? SingleChildScrollView(
                    child: ChatEmptyPrompts(
                      strings: widget.strings,
                      onSelectPrompt: _submitText,
                    ),
                  )
                : ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount:
                        widget.messages.length + (widget.isSending ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (BuildContext context, int index) {
                      if (index >= widget.messages.length) {
                        return ChatThinkingBubble(
                          strings: widget.strings,
                          reduceMotion: reduceMotion,
                        );
                      }
                      final FollowUpMessage msg = widget.messages[index];
                      return ChatMessageBubble(
                        message: msg,
                        isLiveRegion:
                            !msg.isUser && index == widget.messages.length - 1,
                      );
                    },
                  ),
          ),
          const SizedBox(height: 12),
          _ChatComposerRow(
            controller: _controller,
            isSending: widget.isSending,
            strings: widget.strings,
            onSubmit: _submitText,
          ),
        ],
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Icon(LucideIcons.messagesSquare, size: 20, color: colors.primaryAccent),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(strings.chatTitle, style: textTheme.titleLarge),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            strings.aiAssistedTag,
            style: textTheme.labelSmall?.copyWith(
              color: colors.onPrimaryContainer,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}

class _ChatContextNotice extends StatelessWidget {
  const _ChatContextNotice({
    required this.incidentTitle,
    required this.strings,
  });

  final String incidentTitle;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.glassFillElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.glassBorder),
      ),
      child: Row(
        children: <Widget>[
          Icon(LucideIcons.shieldAlert, size: 15, color: colors.highUrgency),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${strings.chatContextPrefix} $incidentTitle — ${strings.chatDisclaimer}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatComposerRow extends StatelessWidget {
  const _ChatComposerRow({
    required this.controller,
    required this.isSending,
    required this.strings,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final bool isSending;
  final AppStrings strings;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: colors.glassFillElevated,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: colors.outline.withValues(alpha: 0.65)),
            ),
            child: TextField(
              controller: controller,
              enabled: !isSending,
              maxLength: 600,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSubmit(),
              style: textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: strings.chatInputHint,
                border: InputBorder.none,
                counterText: '',
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        AnimatedPressScale(
          enabled: !isSending,
          child: IconButton.filled(
            onPressed: isSending ? null : onSubmit,
            tooltip: strings.chatSendLabel,
            style: IconButton.styleFrom(
              backgroundColor: colors.primaryAccent,
              foregroundColor: colors.onPrimaryAccent,
              disabledBackgroundColor: colors.outline.withValues(alpha: 0.25),
              minimumSize: const Size(48, 48),
            ),
            icon: const Icon(LucideIcons.sendHorizontal, size: 19),
          ),
        ),
      ],
    );
  }
}
