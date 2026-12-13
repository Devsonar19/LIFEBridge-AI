import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Interactive "What's Missing?" clarifier chips to append missing context.
class ClarifierChipsBar extends StatefulWidget {
  const ClarifierChipsBar({
    super.key,
    required this.prompts,
    required this.strings,
    required this.isRefreshing,
    required this.onSubmitClarification,
  });

  final List<String> prompts;
  final AppStrings strings;
  final bool isRefreshing;
  final void Function(String clarification) onSubmitClarification;

  @override
  State<ClarifierChipsBar> createState() => _ClarifierChipsBarState();
}

class _ClarifierChipsBarState extends State<ClarifierChipsBar> {
  final TextEditingController _controller = TextEditingController();
  String? _selectedPrompt;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectPrompt(String prompt) {
    setState(() {
      _selectedPrompt = prompt;
      if (_controller.text.trim().isEmpty) {
        _controller.text = '$prompt ';
      }
    });
  }

  void _submit() {
    final String value = _controller.text.trim();
    if (value.isEmpty) return;
    widget.onSubmitClarification(value);
    _controller.clear();
    setState(() => _selectedPrompt = null);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.prompts.isEmpty) return const SizedBox.shrink();

    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return GlassCard(
      enableBlur: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                LucideIcons.messageSquarePlus,
                size: 18,
                color: colors.primaryAccent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    widget.strings.missingInfoTitle,
                    style: textTheme.titleMedium,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.prompts.map((String prompt) {
              final bool isSelected = _selectedPrompt == prompt;
              return Semantics(
                selected: isSelected,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: ActionChip(
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    onPressed: widget.isRefreshing
                        ? null
                        : () => _selectPrompt(prompt),
                    backgroundColor: isSelected
                        ? colors.primaryAccent.withValues(alpha: 0.14)
                        : colors.glassFillElevated,
                    side: BorderSide(
                      color: isSelected
                          ? colors.primaryAccent
                          : colors.outline.withValues(alpha: 0.55),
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
          if (_selectedPrompt != null) ...<Widget>[
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: colors.glassFillElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colors.outline.withValues(alpha: 0.55),
                      ),
                    ),
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        labelText: widget.strings.clarificationHint,
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: widget.isRefreshing ? null : _submit,
                  child: Text(widget.strings.updateAnalysis),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
