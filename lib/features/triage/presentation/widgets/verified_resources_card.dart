import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/features/triage/domain/models/verified_resource.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

/// Displays audited Indian official emergency helplines & Google Maps search links.
class VerifiedResourcesCard extends StatelessWidget {
  const VerifiedResourcesCard({
    super.key,
    required this.resources,
    required this.mapsQueries,
    required this.strings,
    required this.localeCode,
  });

  final List<VerifiedResource> resources;
  final List<String> mapsQueries;
  final AppStrings strings;
  final String localeCode;

  Future<void> _callOrCopy(BuildContext context, String number) async {
    final Uri uri = Uri(scheme: 'tel', path: number);
    final bool launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      await Clipboard.setData(ClipboardData(text: number));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$number — ${strings.copiedToast}')),
      );
    }
  }

  Future<void> _openMapsSearch(String query) async {
    final Uri uri = Uri.https(
      'www.google.com',
      '/maps/search/',
      <String, String>{'api': '1', 'query': query},
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return GlassCard(
      enableBlur: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(LucideIcons.shieldCheck, size: 19, color: colors.verified),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.verifiedResourcesTitle,
                  style: textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final VerifiedResource res in resources)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.glassFillElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.glassBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Text(
                                res.serviceName(localeCode),
                                style: textTheme.labelLarge,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.verifiedTint,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  strings.verifiedBadge,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colors.verified,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            res.description(localeCode),
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          SelectableText(
                            res.secondaryNumber != null
                                ? '${res.phoneNumber} / ${res.secondaryNumber}'
                                : res.phoneNumber,
                            style: textTheme.titleLarge?.copyWith(
                              color: res.isPrimarySos
                                  ? colors.critical
                                  : colors.primaryAccent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Semantics(
                      button: true,
                      label: '${strings.callNow} ${res.phoneNumber}',
                      child: ElevatedButton.icon(
                        onPressed: () => _callOrCopy(context, res.phoneNumber),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: res.isPrimarySos
                              ? colors.critical
                              : colors.verified,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(88, 48),
                        ),
                        icon: const Icon(LucideIcons.phoneCall, size: 16),
                        label: Text(strings.callNow),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (mapsQueries.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              strings.nearbyMapsTitle,
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: mapsQueries
                  .map(
                    (String query) => Semantics(
                      button: true,
                      label: 'Find $query on Google Maps',
                      child: OutlinedButton.icon(
                        onPressed: () => _openMapsSearch(query),
                        icon: Icon(
                          LucideIcons.mapPinned,
                          size: 16,
                          color: colors.primaryAccent,
                        ),
                        label: Text(query),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
