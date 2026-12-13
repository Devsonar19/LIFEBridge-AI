import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/theme/glass_decoration.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/features/report/services/pdf_export_service.dart';
import 'package:lifebridge_ai/features/report/services/sitrep_formatter.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Embedded Situation Report card rendered inside the Dashboard SitRep tab.
class EmbeddedSitRepCard extends StatelessWidget {
  const EmbeddedSitRepCard({
    super.key,
    required this.result,
    required this.strings,
    required this.localeCode,
  });

  final TriageResult result;
  final AppStrings strings;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String formatted =
        SitRepFormatter.formatText(result, localeOverride: localeCode);

    return GlassCard(
      enableBlur: false,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(LucideIcons.fileText, color: colors.primaryAccent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(strings.sitRepTitle, style: textTheme.titleLarge),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.glassFillElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.glassBorder),
            ),
            child: SelectableText(
              formatted,
              style: textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: <Widget>[
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: GlassDecoration.primaryButtonShadows(colors),
                ),
                child: Semantics(
                  button: true,
                  label: strings.copyWhatsApp,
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
              Semantics(
                button: true,
                label: strings.exportPdf,
                child: OutlinedButton.icon(
                  onPressed: () => PdfExportService.exportSitRep(result),
                  icon: const Icon(LucideIcons.download, size: 18),
                  label: Text(strings.exportPdf),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
