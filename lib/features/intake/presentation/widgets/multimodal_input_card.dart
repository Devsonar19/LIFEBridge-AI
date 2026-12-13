import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/glass_decoration.dart';
import 'package:lifebridge_ai/core/utils/input_sanitizer.dart';
import 'package:lifebridge_ai/core/widgets/animated_press_scale.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/core/widgets/tactile_glass_button.dart';
import 'package:lifebridge_ai/features/intake/presentation/widgets/voice_recorder_button.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Centerpiece floating frosted glass multimodal intake card.
class MultimodalInputCard extends StatelessWidget {
  /// Creates the floating glass intake card accepting text, photo, voice, and GPS.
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

  /// Active localized UI strings.
  final AppStrings strings;

  /// Controller for free-form crisis text in English, Hindi, or Hinglish.
  final TextEditingController textController;

  /// Compressed JPEG photo bytes when attached.
  final Uint8List? imageBytes;

  /// Recorded WAV or uploaded audio file bytes when attached.
  final Uint8List? audioBytes;

  /// Duration in seconds of a recorded microphone voice note.
  final int? audioDurationSeconds;

  /// Formatted WGS84 GPS coordinates string when captured.
  final String? gpsCoordinates;

  /// Shows loading indicator on GPS button while acquiring device location.
  final bool isLocatingGps;

  /// Callback triggered when tapping Add Photo.
  final VoidCallback onPickImage;

  /// Callback triggered when dismissing the attached photo.
  final VoidCallback onRemoveImage;

  /// Callback receiving recorded WAV bytes and duration.
  final void Function(Uint8List wavBytes, int durationSeconds) onAudioCaptured;

  /// Fallback callback to pick a saved audio file.
  final VoidCallback onPickAudioFile;

  /// Callback triggered when dismissing the attached audio clip.
  final VoidCallback onRemoveAudio;

  /// Callback triggered when tapping Attach GPS.
  final VoidCallback onAttachGps;

  /// Callback triggered when dismissing the attached GPS coordinates.
  final VoidCallback onRemoveGps;

  /// Primary CTA callback submitting the multimodal emergency input.
  final VoidCallback onAnalyze;

  /// Displays non-blocking status or permission feedback to the user.
  final void Function(String message) onMessage;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool compactButtons = MediaQuery.sizeOf(context).width < 520;
    final bool hasAttachments =
        imageBytes != null || audioBytes != null || gpsCoordinates != null;

    return GlassCard(
      padding: EdgeInsets.all(compactButtons ? 20 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextField(
            controller: textController,
            maxLines: 6,
            minLines: compactButtons ? 3 : 4,
            maxLength: InputSanitizer.maxTextLength,
            style: textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: strings.inputHint,
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 10,
              ),
              border: UnderlineInputBorder(
                borderSide: BorderSide(color: colors.glassBorder),
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: colors.glassBorder),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: colors.primaryAccent, width: 1.8),
              ),
            ),
          ),
          if (hasAttachments) ...<Widget>[
            const SizedBox(height: 14),
            _AttachmentPreviewBar(
              strings: strings,
              imageBytes: imageBytes,
              audioBytes: audioBytes,
              audioDurationSeconds: audioDurationSeconds,
              gpsCoordinates: gpsCoordinates,
              onRemoveImage: onRemoveImage,
              onRemoveAudio: onRemoveAudio,
              onRemoveGps: onRemoveGps,
            ),
          ],
          const SizedBox(height: 16),
          _MediaActionRow(
            strings: strings,
            compactButtons: compactButtons,
            isLocatingGps: isLocatingGps,
            onPickImage: onPickImage,
            onAudioCaptured: onAudioCaptured,
            onAttachGps: onAttachGps,
            onMessage: onMessage,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onPickAudioFile,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: colors.textMuted,
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(LucideIcons.fileAudio, size: 16),
              label: Text(
                strings.uploadAudio,
                style: textTheme.bodySmall?.copyWith(color: colors.textMuted),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _AnalyzeCtaButton(label: strings.analyzeCrisis, onAnalyze: onAnalyze),
        ],
      ),
    );
  }
}

class _AttachmentPreviewBar extends StatelessWidget {
  const _AttachmentPreviewBar({
    required this.strings,
    required this.imageBytes,
    required this.audioBytes,
    required this.audioDurationSeconds,
    required this.gpsCoordinates,
    required this.onRemoveImage,
    required this.onRemoveAudio,
    required this.onRemoveGps,
  });

  final AppStrings strings;
  final Uint8List? imageBytes;
  final Uint8List? audioBytes;
  final int? audioDurationSeconds;
  final String? gpsCoordinates;
  final VoidCallback onRemoveImage;
  final VoidCallback onRemoveAudio;
  final VoidCallback onRemoveGps;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        if (imageBytes != null)
          _ImagePreviewChip(
            bytes: imageBytes!,
            photoSemantic: strings.uploadedPhotoSemantic,
            removeLabel: strings.removeImageLabel,
            onRemove: onRemoveImage,
          ),
        if (audioBytes != null)
          _VerifiedAttachmentPill(
            label: audioDurationSeconds != null
                ? '${strings.audioRecorded} (${audioDurationSeconds}s)'
                : strings.audioRecorded,
            removeLabel: strings.removeAttachmentLabel(strings.audioRecorded),
            onRemove: onRemoveAudio,
          ),
        if (gpsCoordinates != null)
          _VerifiedAttachmentPill(
            label: '${strings.gpsAttached}: $gpsCoordinates',
            removeLabel: strings.removeAttachmentLabel(strings.gpsAttached),
            onRemove: onRemoveGps,
          ),
      ],
    );
  }
}

class _MediaActionRow extends StatelessWidget {
  const _MediaActionRow({
    required this.strings,
    required this.compactButtons,
    required this.isLocatingGps,
    required this.onPickImage,
    required this.onAudioCaptured,
    required this.onAttachGps,
    required this.onMessage,
  });

  final AppStrings strings;
  final bool compactButtons;
  final bool isLocatingGps;
  final VoidCallback onPickImage;
  final void Function(Uint8List wavBytes, int durationSeconds) onAudioCaptured;
  final VoidCallback onAttachGps;
  final void Function(String message) onMessage;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: TactileGlassButton(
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
          child: TactileGlassButton(
            icon: LucideIcons.locateFixed,
            label: isLocatingGps ? strings.gpsFetching : strings.attachGps,
            compact: compactButtons,
            isLoading: isLocatingGps,
            onTap: isLocatingGps ? null : onAttachGps,
          ),
        ),
      ],
    );
  }
}

class _AnalyzeCtaButton extends StatelessWidget {
  const _AnalyzeCtaButton({required this.label, required this.onAnalyze});

  final String label;
  final VoidCallback onAnalyze;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return AnimatedPressScale(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: GlassDecoration.primaryButtonShadows(colors),
        ),
        child: ElevatedButton(
          onPressed: onAnalyze,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(LucideIcons.sparkles, size: 19),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(LucideIcons.arrowRight, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagePreviewChip extends StatelessWidget {
  const _ImagePreviewChip({
    required this.bytes,
    required this.photoSemantic,
    required this.removeLabel,
    required this.onRemove,
  });

  final Uint8List bytes;
  final String photoSemantic;
  final String removeLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 72,
            height: 54,
            decoration: BoxDecoration(
              border: Border.all(color: colors.outline.withValues(alpha: 0.65)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.memory(
              bytes,
              fit: BoxFit.cover,
              semanticLabel: photoSemantic,
            ),
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          onPressed: onRemove,
          tooltip: removeLabel,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: Icon(LucideIcons.x, size: 16, color: colors.textPrimary),
        ),
      ],
    );
  }
}

class _VerifiedAttachmentPill extends StatelessWidget {
  const _VerifiedAttachmentPill({
    required this.label,
    required this.removeLabel,
    required this.onRemove,
  });

  final String label;
  final String removeLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 4),
      decoration: BoxDecoration(
        color: colors.verifiedContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.verified.withValues(alpha: 0.4)),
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
            tooltip: removeLabel,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: Icon(
              LucideIcons.x,
              size: 15,
              color: colors.onVerifiedContainer,
            ),
          ),
        ],
      ),
    );
  }
}
