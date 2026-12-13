import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/features/report/presentation/widgets/sitrep_action_view.dart';
import 'package:lifebridge_ai/features/report/services/sitrep_exporter.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Displays formatted Situation Report with Copy for WhatsApp/SMS & PDF export.
class SitRepSheet extends StatelessWidget {
  const SitRepSheet({
    super.key,
    required this.result,
    required this.strings,
    this.exporter = const PdfSitRepExporter(),
  });

  final TriageResult result;
  final AppStrings strings;
  final SitRepExporter exporter;

  static Future<void> show(
    BuildContext context, {
    required TriageResult result,
    required AppStrings strings,
    SitRepExporter exporter = const PdfSitRepExporter(),
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          SitRepSheet(result: result, strings: strings, exporter: exporter),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String localeCode = strings.isHindi ? 'hi' : 'en';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720, maxHeight: 680),
            child: GlassCard(
              elevated: true,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(LucideIcons.fileText, color: colors.primaryAccent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            strings.sitRepTitle,
                            style: textTheme.titleLarge,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: strings.closeSitRepLabel,
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        icon: const Icon(LucideIcons.x),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: SitRepActionView(
                      result: result,
                      strings: strings,
                      localeCode: localeCode,
                      exporter: exporter,
                      previewBackground: colors.canvas.withValues(alpha: 0.72),
                      flexiblePreview: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
