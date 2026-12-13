import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/glass_decoration.dart';
import 'package:lifebridge_ai/core/utils/input_sanitizer.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/features/intake/presentation/widgets/voice_recorder_button.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Centerpiece floating frosted glass multimodal intake card.
class MultimodalInputCard extends StatelessWidget {
  const MultimodalInputCard({
    super.key,
    required this.strings,
    required this.textController,
    required this.imageBytes,
    required this.audioBytes,
    required this.audioDurationSeconds,
    required this.gpsCoordinates,
    required this.isLocatingGps,
    required this.onPickImage,
    required this.onRemoveImage,
    required this.onAudioCaptured,
    required this.onPickAudioFile,
    required this.onRemoveAudio,
    required this.onAttachGps,
    required this.onRemoveGps,
    required this.onAnalyze,
    required this.onMessage,
  });

  final AppStrings strings;
  final TextEditingController textController;
  final Uint8List? imageBytes;
  final Uint8List? audioBytes;
  final int? audioDurationSeconds;
  final String? gpsCoordinates;
  final bool isLocatingGps;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;
  final void Function(Uint8List wavBytes, int durationSeconds) onAudioCaptured;
  final VoidCallback onPickAudioFile;
  final VoidCallback onRemoveAudio;
  final VoidCallback onAttachGps;
  final VoidCallback onRemoveGps;
  final VoidCallback onAnalyze;
  final void Function(String message) onMessage;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool hasAttachments =
        imageBytes != null || audioBytes != null || gpsCoordinates != null;
    final bool compactButtons = MediaQuery.sizeOf(context).width < 520;

    return GlassCard(
      padding: EdgeInsets.all(compactButtons ? 20 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: GlassDecoration.surface(
              colors,
              radius: 16,
              elevated: true,
            ),
            child: Semantics(
              label: strings.inputHint,
              textField: true,
              child: TextField(
                controller: textController,
                maxLines: 6,
                minLines: compactButtons ? 3 : 4,
                maxLength: InputSanitizer.maxTextLength,
                style: textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: strings.inputHint,
                  border: InputBorder.none,
                  counterText: '',
                ),
              ),
            ),
          ),
          if (hasAttachments) ...<Widget>[
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                if (imageBytes != null)
                  _ImagePreviewChip(
                    bytes: imageBytes!,
                    onRemove: onRemoveImage,
                  ),
                if (audioBytes != null)
                  _VerifiedAttachmentPill(
                    label: audioDurationSeconds != null
                        ? '${strings.audioRecorded} (${audioDurationSeconds}s)'
                        : strings.audioRecorded,
                    onRemove: onRemoveAudio,
                  ),
                if (gpsCoordinates != null)
                  _VerifiedAttachmentPill(
                    label: '${strings.gpsAttached}: $gpsCoordinates',
                    onRemove: onRemoveGps,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: _TactileGlassButton(
                  icon: LucideIcons.camera,
                  label: strings.addPhoto,
                  compact: compactButtons,
                  onTap: onPickImage,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VoiceRecorderButton(
                  strings: strings,
                  compact: compactButtons,
                  onAudioCaptured: onAudioCaptured,
                  onError: onMessage,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _TactileGlassButton(
                  icon: LucideIcons.locateFixed,
                  label: isLocatingGps ? strings.gpsFetching : strings.attachGps,
                  compact: compactButtons,
                  isLoading: isLocatingGps,
                  onTap: isLocatingGps ? null : onAttachGps,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Semantics(
              button: true,
              label: strings.uploadAudio,
              child: TextButton.icon(
                onPressed: onPickAudioFile,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 40),
                  foregroundColor: colors.textMuted,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(LucideIcons.fileAudio, size: 15),
                label: Text(
                  strings.uploadAudio,
                  style: textTheme.bodySmall?.copyWith(color: colors.textMuted),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: GlassDecoration.primaryButtonShadows(colors),
            ),
            child: Semantics(
              button: true,
              label: strings.analyzeCrisis,
              child: ElevatedButton.icon(
                onPressed: onAnalyze,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(LucideIcons.sparkles, size: 19),
                label: Text(strings.analyzeCrisis),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TactileGlassButton extends StatelessWidget {
  const _TactileGlassButton({
    required this.icon,
    required this.label,
    required this.compact,
    this.isLoading = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool compact;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: label,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          backgroundColor: colors.glassFill,
          foregroundColor: colors.textPrimary,
          side: BorderSide(color: colors.glassBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 6 : 12,
            vertical: 10,
          ),
        ),
        child: compact
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(icon, size: 19, color: colors.primaryAccent),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall,
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(icon, size: 19, color: colors.primaryAccent),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _ImagePreviewChip extends StatelessWidget {
  const _ImagePreviewChip({
    required this.bytes,
    required this.onRemove,
  });

  final Uint8List bytes;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 72,
            height: 54,
            decoration: BoxDecoration(
              border: Border.all(color: colors.glassBorder),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.memory(bytes, fit: BoxFit.cover),
          ),
        ),
        Positioned(
          top: -8,
          right: -8,
          child: Semantics(
            button: true,
            label: 'Remove image',
            child: IconButton(
              onPressed: onRemove,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              style: IconButton.styleFrom(
                backgroundColor: colors.glassFillElevated,
                side: BorderSide(color: colors.glassBorder),
              ),
              icon: Icon(LucideIcons.x, size: 14, color: colors.textPrimary),
            ),
          ),
        ),
      ],
    );
  }
}

class _VerifiedAttachmentPill extends StatelessWidget {
  const _VerifiedAttachmentPill({
    required this.label,
    required this.onRemove,
  });

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.only(left: 10, right: 4, top: 3, bottom: 3),
      decoration: BoxDecoration(
        color: colors.verifiedContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.verified.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(LucideIcons.circleCheck, size: 15, color: colors.verifiedDeep),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.onVerifiedContainer,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: 'Remove',
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            padding: EdgeInsets.zero,
            icon: Icon(
              LucideIcons.x,
              size: 14,
              color: colors.onVerifiedContainer,
            ),
          ),
        ],
      ),
    );
  }
}
