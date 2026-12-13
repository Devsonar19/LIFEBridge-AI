import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/glass_decoration.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/features/intake/presentation/widgets/voice_recorder_button.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Hero frosted glass multimodal intake card (text + image + voice/audio + GPS).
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

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: GlassDecoration.surface(
              colors,
              radius: 14,
              elevated: true,
            ),
            child: Semantics(
              label: strings.inputHint,
              textField: true,
              child: TextField(
                controller: textController,
                maxLines: 5,
                minLines: 3,
                style: textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: strings.inputHint,
                  border: InputBorder.none,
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
                  _AttachmentChip(
                    icon: LucideIcons.audioLines,
                    label: audioDurationSeconds != null
                        ? '${strings.audioRecorded} (${audioDurationSeconds}s)'
                        : strings.audioRecorded,
                    onRemove: onRemoveAudio,
                  ),
                if (gpsCoordinates != null)
                  _AttachmentChip(
                    icon: LucideIcons.mapPin,
                    label: '${strings.gpsAttached}: $gpsCoordinates',
                    onRemove: onRemoveGps,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              Semantics(
                button: true,
                label: strings.addPhoto,
                child: OutlinedButton.icon(
                  onPressed: onPickImage,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: colors.glassFillElevated,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  icon: Icon(
                    LucideIcons.camera,
                    size: 18,
                    color: colors.primaryAccent,
                  ),
                  label: Text(strings.addPhoto),
                ),
              ),
              VoiceRecorderButton(
                strings: strings,
                onAudioCaptured: onAudioCaptured,
                onError: onMessage,
              ),
              Semantics(
                button: true,
                label: strings.uploadAudio,
                child: OutlinedButton.icon(
                  onPressed: onPickAudioFile,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: colors.glassFillElevated,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  icon: Icon(
                    LucideIcons.fileAudio,
                    size: 18,
                    color: colors.primaryAccent,
                  ),
                  label: Text(strings.uploadAudio),
                ),
              ),
              Semantics(
                button: true,
                label: strings.attachGps,
                child: OutlinedButton.icon(
                  onPressed: isLocatingGps ? null : onAttachGps,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: colors.glassFillElevated,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  icon: isLocatingGps
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          LucideIcons.mapPin,
                          size: 18,
                          color: colors.primaryAccent,
                        ),
                  label: Text(
                    isLocatingGps ? strings.gpsFetching : strings.attachGps,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: GlassDecoration.primaryButtonShadows(colors),
            ),
            child: Semantics(
              button: true,
              label: strings.analyzeCrisis,
              child: ElevatedButton.icon(
                onPressed: onAnalyze,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(LucideIcons.sparkles, size: 18),
                label: Text(strings.analyzeCrisis),
              ),
            ),
          ),
        ],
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

class _AttachmentChip extends StatelessWidget {
  const _AttachmentChip({
    required this.icon,
    required this.label,
    required this.onRemove,
  });

  final IconData icon;
  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.only(left: 10, right: 4, top: 4, bottom: 4),
      decoration: BoxDecoration(
        color: colors.glassFillElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.glassBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: colors.primaryAccent),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          IconButton(
            onPressed: onRemove,
            tooltip: 'Remove',
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            padding: EdgeInsets.zero,
            icon: Icon(LucideIcons.x, size: 14, color: colors.textMuted),
          ),
        ],
      ),
    );
  }
}
