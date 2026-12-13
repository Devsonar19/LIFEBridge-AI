import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/animated_press_scale.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/features/triage/domain/models/follow_up_message.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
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
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    return GlassCard(
      enableBlur: false,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                LucideIcons.messagesSquare,
                size: 20,
                color: colors.primaryAccent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    widget.strings.chatTitle,
                    style: textTheme.titleLarge,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  widget.strings.aiAssistedTag,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colors.glassFillElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.glassBorder),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  LucideIcons.shieldAlert,
                  size: 15,
                  color: colors.highUrgency,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${widget.strings.chatContextPrefix} ${widget.result.title} — ${widget.strings.chatDisclaimer}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: widget.messages.isEmpty
                ? SingleChildScrollView(
                    child: _EmptyChatPrompts(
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
                        return _ThinkingBubble(
                          strings: widget.strings,
                          reduceMotion: reduceMotion,
                        );
                      }
                      final FollowUpMessage msg = widget.messages[index];
                      final bool isLatestAssistant =
                          !msg.isUser && index == widget.messages.length - 1;
                      return _ChatBubble(
                        message: msg,
                        isLiveRegion: isLatestAssistant,
                      );
                    },
                  ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: colors.glassFillElevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: colors.outline.withValues(alpha: 0.65),
                    ),
                  ),
                  child: TextField(
                    controller: _controller,
                    enabled: !widget.isSending,
                    maxLength: 600,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _submitText(),
                    style: textTheme.bodyMedium,
                    decoration: InputDecoration(
                      hintText: widget.strings.chatInputHint,
                      border: InputBorder.none,
                      counterText: '',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedPressScale(
                enabled: !widget.isSending,
                child: IconButton.filled(
                  onPressed: widget.isSending ? null : _submitText,
                  tooltip: widget.strings.chatSendLabel,
                  style: IconButton.styleFrom(
                    backgroundColor: colors.primaryAccent,
                    foregroundColor: colors.onPrimaryAccent,
                    disabledBackgroundColor: colors.outline.withValues(
                      alpha: 0.25,
                    ),
                    minimumSize: const Size(48, 48),
                  ),
                  icon: const Icon(LucideIcons.sendHorizontal, size: 19),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyChatPrompts extends StatelessWidget {
  const _EmptyChatPrompts({
    required this.strings,
    required this.onSelectPrompt,
  });

  final AppStrings strings;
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

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message, required this.isLiveRegion});

  final FollowUpMessage message;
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

class _ThinkingBubble extends StatelessWidget {
  const _ThinkingBubble({required this.strings, required this.reduceMotion});

  final AppStrings strings;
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
