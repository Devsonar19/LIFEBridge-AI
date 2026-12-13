import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Displays AI visual detections alongside uploaded thumbnail, explicitly labeled
/// as unverified and separate from user-reported facts.
class VisualFindingsCard extends StatelessWidget {
  /// Creates a visual findings card when [observations] or [imageBytes] exist.
  const VisualFindingsCard({
    super.key,
    required this.observations,
    required this.strings,
    this.imageBytes,
  });

  /// Direct detections identified in the uploaded emergency image.
  final List<String> observations;

  /// Active localized UI strings.
  final AppStrings strings;

  /// Compressed image bytes uploaded by the user.
  final Uint8List? imageBytes;

  @override
  Widget build(BuildContext context) {
    if (observations.isEmpty && imageBytes == null) {
      return const SizedBox.shrink();
    }

    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return GlassCard(
      enableBlur: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _VisualFindingsHeader(
            hazardCount: observations.length,
            strings: strings,
          ),
          const SizedBox(height: 4),
          Text(
            strings.visualFindingsCaption,
            style: textTheme.bodySmall?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool sideBySide =
                  imageBytes != null && constraints.maxWidth >= 420;
              final Widget? photoWidget = imageBytes != null
                  ? _PhotoPreviewFrame(
                      bytes: imageBytes!,
                      width: sideBySide ? 168 : double.infinity,
                      semanticLabel: strings.uploadedPhotoSemantic,
                    )
                  : null;
              final Widget listWidget = _ObservationBulletList(
                observations: observations,
              );

              if (sideBySide) {
                return Row(
                  children: <Widget>[
                    photoWidget!,
                    const SizedBox(width: 16),
                    Expanded(child: listWidget),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (photoWidget != null) ...<Widget>[
                    photoWidget,
                    const SizedBox(height: 14),
                  ],
                  listWidget,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _VisualFindingsHeader extends StatelessWidget {
  const _VisualFindingsHeader({
    required this.hazardCount,
    required this.strings,
  });

  final int hazardCount;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Icon(LucideIcons.eye, size: 19, color: colors.primaryAccent),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              strings.visualFindingsHeader,
              style: textTheme.titleLarge,
            ),
          ),
        ),
        if (hazardCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: colors.highUrgencyContainer,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: colors.highUrgency.withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              strings.hazardsCount(hazardCount),
              style: textTheme.labelSmall?.copyWith(
                color: colors.onHighUrgencyContainer,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
    );
  }
}

class _PhotoPreviewFrame extends StatelessWidget {
  const _PhotoPreviewFrame({
    required this.bytes,
    required this.width,
    required this.semanticLabel,
  });

  final Uint8List bytes;
  final double width;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: colors.glassBorder),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Image.memory(
          bytes,
          width: width,
          height: 144,
          fit: BoxFit.cover,
          semanticLabel: semanticLabel,
        ),
      ),
    );
  }
}

class _ObservationBulletList extends StatelessWidget {
  const _ObservationBulletList({required this.observations});

  final List<String> observations;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < observations.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    i == 0 ? LucideIcons.zap : LucideIcons.triangleAlert,
                    size: 17,
                    color: i == 0 ? colors.critical : colors.highUrgency,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(observations[i], style: textTheme.bodyMedium),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
