import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lifebridge_ai/core/l10n/app_strings.dart';
import 'package:lifebridge_ai/core/theme/app_colors.dart';
import 'package:lifebridge_ai/core/widgets/glass_card.dart';
import 'package:lifebridge_ai/features/history/cubit/history_cubit.dart';
import 'package:lifebridge_ai/features/triage/domain/models/triage_result.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Frosted glass side drawer showing locally persisted past triage SitReps.
class HistoryDrawer extends StatelessWidget {
  const HistoryDrawer({
    super.key,
    required this.strings,
    required this.onSelectIncident,
  });

  final AppStrings strings;
  final void Function(TriageResult result) onSelectIncident;

  Color _urgencyColor(AppColors colors, UrgencyLevel level) {
    return switch (level) {
      UrgencyLevel.critical => colors.critical,
      UrgencyLevel.high => colors.highUrgency,
      UrgencyLevel.moderate => colors.moderate,
      UrgencyLevel.low => colors.verified,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Drawer(
      backgroundColor: colors.canvas,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(LucideIcons.history, color: colors.primaryAccent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        strings.historyTitle,
                        style: textTheme.titleLarge,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.read<HistoryCubit>().clearAll(),
                    child: Text(strings.clearHistory),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: BlocBuilder<HistoryCubit, HistoryState>(
                  builder: (BuildContext context, HistoryState state) {
                    if (state.items.isEmpty) {
                      return Center(
                        child: Text(
                          strings.historyEmpty,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.textMuted,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                    return ListView.separated(
                      itemCount: state.items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (BuildContext context, int index) {
                        final TriageResult item = state.items[index];
                        final String dateStr = DateFormat(
                          'dd MMM, HH:mm',
                        ).format(item.createdAt);
                        final Color dotColor = _urgencyColor(
                          colors,
                          item.urgencyLevel,
                        );
                        final String urgencyText = strings.urgencyLabel(
                          item.urgencyLevel.key,
                        );

                        return GlassCard(
                          padding: EdgeInsets.zero,
                          borderRadius: 14,
                          enableBlur: false,
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Semantics(
                                  button: true,
                                  label:
                                      '${item.title}, $urgencyText, ${item.id}',
                                  child: InkWell(
                                    borderRadius: const BorderRadius.horizontal(
                                      left: Radius.circular(14),
                                    ),
                                    onTap: () {
                                      Navigator.of(context).pop();
                                      onSelectIncident(item);
                                    },
                                    child: ExcludeSemantics(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          minHeight: 56,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            12,
                                            10,
                                            4,
                                            10,
                                          ),
                                          child: Row(
                                            children: <Widget>[
                                              Container(
                                                width: 10,
                                                height: 10,
                                                decoration: BoxDecoration(
                                                  color: dotColor,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: <Widget>[
                                                    Text(
                                                      item.title,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style:
                                                          textTheme.labelLarge,
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      '$urgencyText • $dateStr',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style:
                                                          textTheme.bodySmall,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => context
                                    .read<HistoryCubit>()
                                    .deleteIncident(item.id),
                                tooltip: strings.deleteIncidentLabel(
                                  item.title,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                icon: Icon(
                                  LucideIcons.trash2,
                                  size: 17,
                                  color: colors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
