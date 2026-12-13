import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/glass_decoration.dart';
import 'package:lifebridge_ai/core/widgets/animated_press_scale.dart';
import 'package:lifebridge_ai/features/report/services/sitrep_exporter.dart';
import 'package:lifebridge_ai/features/report/services/sitrep_formatter.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Shared SitRep formatted preview and Copy / PDF export actions used by
/// both [SitRepSheet] and [EmbeddedSitRepCard].
class SitRepActionView extends StatelessWidget {
  /// Creates a SitRep preview and action block.
  const SitRepActionView({
    super.key,
    required this.result,
    required this.strings,
    required this.localeCode,
    required this.exporter,
    required this.previewBackground,
    this.flexiblePreview = false,
  });

  /// Triage result rendered in the Situation Report.
  final TriageResult result;

  /// Localized strings for action buttons and toasts.
  final AppStrings strings;

  /// Active locale code (`en` or `hi`).
  final String localeCode;

  /// PDF exporter abstraction.
  final SitRepExporter exporter;

  /// Background tint for the monospace SitRep container.
  final Color previewBackground;

  /// When true, wraps the preview container in [Flexible] for bottom sheets.
  final bool flexiblePreview;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String formatted = SitRepFormatter.formatText(
      result,
      localeOverride: localeCode,
    );

    final Widget previewBox = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: previewBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.glassBorder),
      ),
      child: SingleChildScrollView(
        child: SelectableText(
          formatted,
          style: textTheme.bodyMedium?.copyWith(
            fontFamily: 'monospace',
            fontSize: 13,
            height: 1.48,
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (flexiblePreview) Flexible(child: previewBox) else previewBox,
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: <Widget>[
            AnimatedPressScale(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: GlassDecoration.primaryButtonShadows(colors),
                ),
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: formatted));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(strings.copiedToast)),
                    );
                  },
                  icon: const Icon(LucideIcons.copy, size: 18),
                  label: Text(strings.copyWhatsApp),
                ),
              ),
            ),
            AnimatedPressScale(
              child: OutlinedButton.icon(
                onPressed: () => exporter.export(result),
                icon: const Icon(LucideIcons.download, size: 18),
                label: Text(strings.exportPdf),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
