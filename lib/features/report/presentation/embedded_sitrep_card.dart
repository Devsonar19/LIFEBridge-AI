import 'package:flutter/material.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/features/report/presentation/widgets/sitrep_action_view.dart';
import 'package:lifebridge_ai/features/report/services/sitrep_exporter.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Embedded Situation Report card rendered inside the Dashboard SitRep tab.
class EmbeddedSitRepCard extends StatelessWidget {
  /// Creates an embedded Situation Report card for the side-panel tab view.
  const EmbeddedSitRepCard({
    super.key,
    required this.result,
    required this.strings,
    required this.localeCode,
    this.exporter = const PdfSitRepExporter(),
  });

  /// Triaged incident data formatted into the SitRep.
  final TriageResult result;

  /// Active localized UI strings.
  final AppStrings strings;

  /// Locale code (`en` or `hi`) used to format the SitRep body.
  final String localeCode;

  /// PDF exporter implementation.
  final SitRepExporter exporter;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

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
          SitRepActionView(
            result: result,
            strings: strings,
            localeCode: localeCode,
            exporter: exporter,
            previewBackground: colors.glassFillElevated,
          ),
        ],
      ),
    );
  }
}
